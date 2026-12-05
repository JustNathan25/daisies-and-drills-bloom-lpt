import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/community_service.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Live text-only Bloom Community Feed matching Google Stitch "Bloom Community Feed":
/// - Zero static/fake posts — 100% live Supabase threads
/// - Cursor-based infinite scroll (loads 10 posts per page; fetches next batch
///   only when scrolling near the end to keep mobile loads fast & free-tier friendly)
/// - Lazy-loaded Reddit-style nested comment threads (fetched only when expanded)
/// - Custom 8-petal Daisy flower reaction buttons on posts & comments
class BloomCommunityScreen extends StatefulWidget {
  const BloomCommunityScreen({
    super.key,
    required this.appState,
    this.onOpenProfile,
  });

  final BloomAppState appState;
  final VoidCallback? onOpenProfile;

  @override
  State<BloomCommunityScreen> createState() => _BloomCommunityScreenState();
}

class _BloomCommunityScreenState extends State<BloomCommunityScreen> {
  static const List<String> _composerTopics = ['ProfEd', 'GenEd', 'Major'];
  static const List<String> _filterTopics = [
    'All',
    'ProfEd',
    'GenEd',
    'Major',
    'Drill Win',
  ];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _composerController = TextEditingController();

  String _selectedComposerTopic = 'ProfEd';
  String _activeFilter = 'All';

  final List<CommunityPost> _posts = [];
  DateTime? _nextCursor;
  bool _hasMore = true;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _isPublishing = false;
  String? _errorMessage;

  // Lazy-loaded comment threads keyed by postId
  final Set<String> _expandedPostIds = {};
  final Set<String> _loadingCommentPostIds = {};
  final Map<String, List<CommunityComment>> _commentsByPost = {};

  BloomAppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialPosts();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _composerController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    // Trigger next page fetch when within 320px of the bottom of the feed
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      _loadMorePosts();
    }
  }

  String _friendlyError(Object e) {
    if (e is PostgrestException) {
      if (e.code == '42P01' || e.code == 'PGRST205') {
        return 'Community tables are not set up in Supabase yet. Run the 20261206_bloom_community.sql migration in Supabase SQL Editor.';
      }
      return e.message;
    }
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return 'You appear to be offline. Connect to the internet to load Bloom Community.';
    }
    return msg.replaceFirst('Bad state: ', '');
  }

  Future<void> _loadInitialPosts() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
      _nextCursor = null;
      _hasMore = true;
    });

    try {
      final page = await CommunityService.fetchPostsPage(
        topicFilter: _activeFilter,
        pageSize: CommunityService.defaultPageSize,
      );
      if (!mounted) return;
      setState(() {
        _posts
          ..clear()
          ..addAll(page.posts);
        _nextCursor = page.nextCursor;
        _hasMore = page.hasMore;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _errorMessage = _friendlyError(e);
      });
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isInitialLoading || _isLoadingMore || !_hasMore || _nextCursor == null) {
      return;
    }
    setState(() => _isLoadingMore = true);

    try {
      final page = await CommunityService.fetchPostsPage(
        topicFilter: _activeFilter,
        beforeCreatedAt: _nextCursor,
        pageSize: CommunityService.defaultPageSize,
      );
      if (!mounted) return;

      final existingIds = _posts.map((p) => p.id).toSet();
      final fresh =
          page.posts.where((p) => !existingIds.contains(p.id)).toList();

      setState(() {
        _posts.addAll(fresh);
        _nextCursor = page.nextCursor;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      _showSnack(_friendlyError(e));
    }
  }

  Future<void> _publishPost() async {
    final text = _composerController.text.trim();
    if (text.isEmpty || _isPublishing) return;

    if (CommunityService.currentUserId == null) {
      _showSnack(
        appState.tr(
          'Sign in with a verified account to post in Bloom Community.',
          'Mag-sign in muna para makapag-post sa Bloom Community.',
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);
    try {
      final created = await CommunityService.createPost(
        authorName: appState.learnerName,
        authorTrack: appState.trackSummary,
        topic: _selectedComposerTopic,
        body: text,
      );
      if (!mounted) return;
      _composerController.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        if (_activeFilter == 'All' || _activeFilter == created.topic) {
          _posts.insert(0, created);
        }
        _isPublishing = false;
      });
      _showSnack(
        appState.tr('Posted to Bloom Community!', 'Na-post na sa Bloom Community!'),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPublishing = false);
      _showSnack(_friendlyError(e));
    }
  }

  Future<void> _togglePostLike(CommunityPost post) async {
    if (CommunityService.currentUserId == null) {
      _showSnack(
        appState.tr(
          'Sign in to give a Daisy reaction.',
          'Mag-sign in para mag-react sa post.',
        ),
      );
      return;
    }

    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx == -1) return;

    final nextLiked = !post.likedByMe;
    final nextCount = math.max(0, post.likesCount + (nextLiked ? 1 : -1));
    setState(() {
      _posts[idx] = post.copyWith(likedByMe: nextLiked, likesCount: nextCount);
    });

    try {
      await CommunityService.togglePostLike(
        post.id,
        currentlyLiked: post.likedByMe,
      );
    } catch (e) {
      if (!mounted) return;
      // Roll back optimistic update on failure
      final rollbackIdx = _posts.indexWhere((p) => p.id == post.id);
      if (rollbackIdx != -1) {
        setState(() => _posts[rollbackIdx] = post);
      }
      _showSnack(_friendlyError(e));
    }
  }

  Future<void> _toggleThread(CommunityPost post) async {
    if (_expandedPostIds.contains(post.id)) {
      setState(() => _expandedPostIds.remove(post.id));
      return;
    }

    setState(() => _expandedPostIds.add(post.id));

    if (!_commentsByPost.containsKey(post.id)) {
      setState(() => _loadingCommentPostIds.add(post.id));
      try {
        final comments = await CommunityService.fetchComments(post.id);
        if (!mounted) return;
        setState(() {
          _commentsByPost[post.id] = comments;
          _loadingCommentPostIds.remove(post.id);
        });
      } catch (e) {
        if (!mounted) return;
        setState(() => _loadingCommentPostIds.remove(post.id));
        _showSnack(_friendlyError(e));
      }
    }
  }

  Future<void> _submitComment({
    required CommunityPost post,
    required String body,
    String? parentCommentId,
  }) async {
    if (CommunityService.currentUserId == null) {
      _showSnack(
        appState.tr(
          'Sign in to join the thread.',
          'Mag-sign in para makapag-comment.',
        ),
      );
      return;
    }

    final inserted = await CommunityService.addComment(
      postId: post.id,
      parentCommentId: parentCommentId,
      authorName: appState.learnerName,
      body: body,
    );
    if (!mounted) return;

    setState(() {
      final list = List<CommunityComment>.from(_commentsByPost[post.id] ?? []);
      list.add(inserted);
      _commentsByPost[post.id] = list;

      final idx = _posts.indexWhere((p) => p.id == post.id);
      if (idx != -1) {
        _posts[idx] = _posts[idx].copyWith(
          commentsCount: _posts[idx].commentsCount + 1,
        );
      }
    });
  }

  Future<void> _toggleCommentLike(
    String postId,
    CommunityComment comment,
  ) async {
    if (CommunityService.currentUserId == null) {
      _showSnack(
        appState.tr(
          'Sign in to react to comments.',
          'Mag-sign in para mag-react sa comment.',
        ),
      );
      return;
    }

    final list = _commentsByPost[postId];
    if (list == null) return;
    final idx = list.indexWhere((c) => c.id == comment.id);
    if (idx == -1) return;

    final nextLiked = !comment.likedByMe;
    final nextCount = math.max(0, comment.likesCount + (nextLiked ? 1 : -1));
    final updated = List<CommunityComment>.from(list);
    updated[idx] =
        comment.copyWith(likedByMe: nextLiked, likesCount: nextCount);
    setState(() => _commentsByPost[postId] = updated);

    try {
      await CommunityService.toggleCommentLike(
        comment.id,
        currentlyLiked: comment.likedByMe,
      );
    } catch (e) {
      if (!mounted) return;
      final rollback = List<CommunityComment>.from(_commentsByPost[postId] ?? []);
      final rIdx = rollback.indexWhere((c) => c.id == comment.id);
      if (rIdx != -1) {
        rollback[rIdx] = comment;
        setState(() => _commentsByPost[postId] = rollback);
      }
      _showSnack(_friendlyError(e));
    }
  }

  Future<void> _deletePost(CommunityPost post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Post?'),
        content: const Text(
          'This will permanently remove your thread and its replies.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.error,
              foregroundColor: BloomColors.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await CommunityService.deletePost(post.id);
      if (!mounted) return;
      setState(() {
        _posts.removeWhere((p) => p.id == post.id);
        _expandedPostIds.remove(post.id);
        _commentsByPost.remove(post.id);
      });
      _showSnack('Post deleted.');
    } catch (e) {
      _showSnack(_friendlyError(e));
    }
  }

  Future<void> _reportPost(CommunityPost post) async {
    if (CommunityService.currentUserId == null) {
      _showSnack('Sign in to report a post.');
      return;
    }

    const reasons = [
      'Spam or off-topic',
      'Incorrect or misleading LPT info',
      'Inappropriate or disrespectful language',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.lg,
            0,
            BloomSpacing.lg,
            BloomSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report Thread',
                style: BloomTypography.headlineMd(
                  color: Theme.of(ctx).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: BloomSpacing.sm),
              for (final reason in reasons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined, size: 20),
                  title: Text(reason),
                  onTap: () => Navigator.pop(ctx, reason),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected == null) return;
    try {
      await CommunityService.reportContent(postId: post.id, reason: selected);
      if (!mounted) return;
      _showSnack('Thanks for helping keep Bloom Community helpful & safe.');
    } catch (e) {
      _showSnack(_friendlyError(e));
    }
  }

  void _sharePost(CommunityPost post) {
    final buffer = StringBuffer()
      ..writeln('${post.authorName} (${post.topic}) on Bloom LPT:')
      ..writeln(post.body);
    if (post.quizTitle != null && post.quizScoreLabel != null) {
      buffer.writeln('${post.quizTitle} — ${post.quizScoreLabel}');
    }
    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    _showSnack('Thread copied to clipboard!');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'FT';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.month}/${dt.day}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);
    final userInitials = _initialsFor(appState.learnerName);

    return RefreshIndicator(
      color: BloomColors.secondary,
      backgroundColor: BloomColors.primary,
      onRefresh: _loadInitialPosts,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Lively Sunflower Hero Header + Overlapping Quick Post Composer
          SliverToBoxAdapter(
            child: Stack(
              children: [
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 72,
                  child: _CommunityHeaderBackdrop(),
                ),
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          BloomSpacing.pageMargin,
                          BloomSpacing.md,
                          BloomSpacing.pageMargin,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BloomTopHeader(
                              streakDays: appState.streakDays,
                              bestStreakDays: appState.bestStreakDays,
                              studiedToday: appState.studiedToday,
                              last7Days: appState.last7DaysActivity,
                              hasPendingSync: appState.hasPendingSync,
                              isPreviewMode: appState.isPreviewMode,
                              onOpenProfile: widget.onOpenProfile,
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            Text(
                              appState.tr(
                                'Bloom Community',
                                'Bloom Community',
                              ),
                              style: BloomTypography.displayLgMobile(
                                color: headerFg,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              appState.tr(
                                'Share LPT notes, mnemonics, and drill wins with fellow reviewers.',
                                'Magbahagi ng LPT notes, mnemonics, at mga drill wins.',
                              ),
                              style: BloomTypography.bodyMd(color: headerSubFg),
                            ),
                            const SizedBox(height: BloomSpacing.lg),

                            // Text-Only Quick Post Composer
                            Container(
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.xl),
                                border: Border.all(color: cs.outlineVariant),
                                boxShadow: isDark
                                    ? const []
                                    : [
                                        BoxShadow(
                                          color: BloomColors.secondary
                                              .withValues(alpha: 0.06),
                                          blurRadius: 24,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                              ),
                              padding: const EdgeInsets.all(BloomSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: BloomColors.primary,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          userInitials,
                                          style: BloomTypography.labelLg(
                                            color: BloomColors.onPrimary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: BloomSpacing.md),
                                      Expanded(
                                        child: TextField(
                                          controller: _composerController,
                                          maxLines: 3,
                                          minLines: 2,
                                          maxLength: 600,
                                          textCapitalization:
                                              TextCapitalization.sentences,
                                          style: BloomTypography.bodyMd(
                                            color: cs.onSurface,
                                          ),
                                          decoration: InputDecoration(
                                            counterText: '',
                                            hintText: appState.tr(
                                              'Share an LPT mnemonic, question, or drill win...',
                                              'Magbahagi ng LPT mnemonic, tanong, o drill win...',
                                            ),
                                            hintStyle: BloomTypography.bodyMd(
                                              color: cs.onSurfaceVariant,
                                            ),
                                            filled: true,
                                            fillColor: cs.surfaceContainerLow,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.lg,
                                              ),
                                              borderSide: BorderSide(
                                                color: cs.outlineVariant,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.lg,
                                              ),
                                              borderSide: BorderSide(
                                                color: cs.outlineVariant,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.lg,
                                              ),
                                              borderSide: BorderSide(
                                                color: cs.secondary,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: BloomSpacing.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: _composerTopics.map((topic) {
                                            final active =
                                                _selectedComposerTopic == topic;
                                            return InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.full,
                                              ),
                                              onTap: () => setState(
                                                () => _selectedComposerTopic =
                                                    topic,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: active
                                                      ? cs.primaryContainer
                                                      : cs.surfaceContainerLow,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    BloomRadius.full,
                                                  ),
                                                ),
                                                child: Text(
                                                  topic,
                                                  style:
                                                      BloomTypography.labelSm(
                                                    color: active
                                                        ? cs.onPrimaryContainer
                                                        : cs.onSurfaceVariant,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                      const SizedBox(width: BloomSpacing.sm),
                                      ElevatedButton.icon(
                                        onPressed:
                                            _isPublishing ? null : _publishPost,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: BloomColors.primary,
                                          foregroundColor:
                                              BloomColors.onPrimary,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.md,
                                            ),
                                          ),
                                        ),
                                        icon: _isPublishing
                                            ? const SizedBox(
                                                width: 14,
                                                height: 14,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: BloomColors.onPrimary,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.send_rounded,
                                                size: 16,
                                              ),
                                        label: Text(
                                          appState.tr('Post', 'I-post'),
                                          style: BloomTypography.labelMd(
                                            color: BloomColors.onPrimary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Feed Header & Topic Filter Chips
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BloomSpacing.pageMargin,
                    BloomSpacing.lg,
                    BloomSpacing.pageMargin,
                    BloomSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            appState.tr('Latest Threads', 'Mga Bagong Thread'),
                            style: BloomTypography.headlineMd(
                              color: cs.secondary,
                            ),
                          ),
                          Text(
                            appState.tr('Text-only • Live', 'Text-only • Live'),
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filterTopics.map((topic) {
                            final active = _activeFilter == topic;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(topic),
                                selected: active,
                                showCheckmark: false,
                                selectedColor: BloomColors.primary,
                                backgroundColor: cs.surfaceContainerLowest,
                                side: BorderSide(
                                  color: active
                                      ? BloomColors.primary
                                      : cs.outlineVariant,
                                ),
                                labelStyle: BloomTypography.labelMd(
                                  color: active
                                      ? BloomColors.onPrimary
                                      : cs.onSurfaceVariant,
                                ),
                                onSelected: (_) {
                                  if (_activeFilter == topic) return;
                                  setState(() => _activeFilter = topic);
                                  _loadInitialPosts();
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Live Paginated Feed Stream (or Loading / Error / Empty State)
          if (_isInitialLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: BloomColors.primary),
                ),
              ),
            )
          else if (_errorMessage != null)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BloomSpacing.pageMargin,
                      vertical: BloomSpacing.lg,
                    ),
                    child: BloomCard(
                      child: Column(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 32,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.md),
                          OutlinedButton.icon(
                            onPressed: _loadInitialPosts,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else if (_posts.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BloomSpacing.pageMargin,
                      vertical: BloomSpacing.lg,
                    ),
                    child: BloomCard(
                      padding: const EdgeInsets.all(BloomSpacing.xl),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cs.primaryContainer,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.local_florist_rounded,
                              size: 26,
                              color: cs.secondary,
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.md),
                          Text(
                            _activeFilter == 'All'
                                ? appState.tr(
                                    'No threads yet — start the conversation!',
                                    'Wala pang thread — ikaw ang mauna!',
                                  )
                                : 'No $_activeFilter threads yet.',
                            textAlign: TextAlign.center,
                            style: BloomTypography.titleMd(color: cs.secondary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            appState.tr(
                              'Share your favorite LPT mnemonic, a tricky question, or a study tip above.',
                              'Magbahagi ng LPT mnemonic, mahirap na tanong, o study tip sa itaas.',
                            ),
                            textAlign: TextAlign.center,
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: BloomSpacing.pageMargin,
              ),
              sliver: SliverList.separated(
                itemCount: _posts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: BloomSpacing.md),
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  final isExpanded = _expandedPostIds.contains(post.id);
                  final isLoadingComments =
                      _loadingCommentPostIds.contains(post.id);
                  final comments = _commentsByPost[post.id] ?? const [];
                  final isOwnPost =
                      CommunityService.currentUserId == post.userId;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: _CommunityPostCard(
                        post: post,
                        initials: _initialsFor(post.authorName),
                        relativeTime: _relativeTime(post.createdAt),
                        isOwnPost: isOwnPost,
                        isExpanded: isExpanded,
                        isLoadingComments: isLoadingComments,
                        comments: comments,
                        formatTime: _relativeTime,
                        initialsFor: _initialsFor,
                        onToggleLike: () => _togglePostLike(post),
                        onToggleThread: () => _toggleThread(post),
                        onShare: () => _sharePost(post),
                        onDelete: isOwnPost ? () => _deletePost(post) : null,
                        onReport: !isOwnPost ? () => _reportPost(post) : null,
                        onSubmitComment: (body, parentId) => _submitComment(
                          post: post,
                          body: body,
                          parentCommentId: parentId,
                        ),
                        onToggleCommentLike: (c) =>
                            _toggleCommentLike(post.id, c),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 4. Infinite Scroll Footer (Loading More / End of Feed)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.pageMargin,
                  BloomSpacing.lg,
                  BloomSpacing.pageMargin,
                  BloomSpacing.section,
                ),
                child: Center(
                  child: _isLoadingMore
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: BloomColors.primary,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('Loading more threads...'),
                          ],
                        )
                      : !_hasMore
                          ? Text(
                              appState.tr(
                                'You\'re all caught up!',
                                'Nabasa mo na lahat ng thread!',
                              ),
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            )
                          : TextButton(
                              onPressed: _loadMorePosts,
                              child: Text(
                                'Load older threads',
                                style: BloomTypography.labelMd(
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CommunityHeaderBackdrop extends StatelessWidget {
  const _CommunityHeaderBackdrop();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? BloomColors.darkSurfaceLow : BloomColors.primary;
    final orbPrimary = isDark
        ? BloomColors.primary.withValues(alpha: 0.12)
        : BloomColors.primaryContainer.withValues(alpha: 0.45);
    final orbSecondary = isDark
        ? BloomColors.primary.withValues(alpha: 0.08)
        : BloomColors.primaryContainer.withValues(alpha: 0.35);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(BloomRadius.xl),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: isDark
              ? const Border(
                  bottom: BorderSide(color: BloomColors.darkOutlineVariant),
                )
              : null,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -32,
              right: -32,
              child: IgnorePointer(
                child: Container(
                  width: 144,
                  height: 144,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: orbPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 56,
              left: -40,
              child: IgnorePointer(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: orbSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityPostCard extends StatefulWidget {
  const _CommunityPostCard({
    required this.post,
    required this.initials,
    required this.relativeTime,
    required this.isOwnPost,
    required this.isExpanded,
    required this.isLoadingComments,
    required this.comments,
    required this.formatTime,
    required this.initialsFor,
    required this.onToggleLike,
    required this.onToggleThread,
    required this.onShare,
    required this.onSubmitComment,
    required this.onToggleCommentLike,
    this.onDelete,
    this.onReport,
  });

  final CommunityPost post;
  final String initials;
  final String relativeTime;
  final bool isOwnPost;
  final bool isExpanded;
  final bool isLoadingComments;
  final List<CommunityComment> comments;
  final String Function(DateTime) formatTime;
  final String Function(String) initialsFor;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleThread;
  final VoidCallback onShare;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;
  final Future<void> Function(String body, String? parentCommentId)
      onSubmitComment;
  final ValueChanged<CommunityComment> onToggleCommentLike;

  @override
  State<_CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<_CommunityPostCard> {
  final TextEditingController _commentController = TextEditingController();
  CommunityComment? _replyingTo;
  bool _sendingComment = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sendingComment) return;
    setState(() => _sendingComment = true);
    try {
      await widget.onSubmitComment(text, _replyingTo?.id);
      if (!mounted) return;
      _commentController.clear();
      setState(() {
        _replyingTo = null;
        _sendingComment = false;
      });
    } catch (_) {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final post = widget.post;
    final isDrillWin = post.topic == 'Drill Win';

    // Split comments into top-level and nested replies keyed by parentId
    final topLevel = widget.comments
        .where((c) => c.parentCommentId == null)
        .toList(growable: false);
    final repliesByParent = <String, List<CommunityComment>>{};
    for (final c in widget.comments) {
      final pid = c.parentCommentId;
      if (pid != null) {
        repliesByParent.putIfAbsent(pid, () => []).add(c);
      }
    }

    return BloomCard(
      radius: BloomRadius.xl,
      padding: const EdgeInsets.all(BloomSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author row + Topic badge + menu
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isOwnPost
                      ? BloomColors.primary
                      : cs.secondary,
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.initials,
                  style: BloomTypography.labelLg(
                    color: widget.isOwnPost
                        ? BloomColors.onPrimary
                        : cs.onSecondary,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.titleMd(color: cs.secondary),
                    ),
                    Text(
                      '${post.authorTrack} • ${widget.relativeTime}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.labelSm(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDrillWin
                      ? BloomColors.successContainer
                      : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                ),
                child: Text(
                  post.topic,
                  style: BloomTypography.labelSm(
                    color: isDrillWin
                        ? BloomColors.success
                        : cs.onPrimaryContainer,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_horiz_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onSelected: (value) {
                  if (value == 'delete') widget.onDelete?.call();
                  if (value == 'report') widget.onReport?.call();
                },
                itemBuilder: (_) => [
                  if (widget.onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete post'),
                    ),
                  if (widget.onReport != null)
                    const PopupMenuItem(
                      value: 'report',
                      child: Text('Report post'),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: BloomSpacing.md),

          // Post Body (text-only)
          Text(
            post.body,
            style: BloomTypography.bodyMd(color: cs.onSurface),
          ),

          // Optional Drill Win Score Card
          if (post.quizTitle != null && post.quizScoreLabel != null) ...[
            const SizedBox(height: BloomSpacing.md),
            Container(
              padding: const EdgeInsets.all(BloomSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(BloomRadius.lg),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.quiz_rounded, size: 18, color: cs.secondary),
                  const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: Text(
                      post.quizTitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.labelMd(color: cs.secondary),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Text(
                    post.quizScoreLabel!,
                    style: BloomTypography.metricMd(color: BloomColors.success),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: BloomSpacing.md),

          // Action Bar (Daisy Like + Comment Thread Toggle + Share)
          Container(
            padding: const EdgeInsets.only(top: BloomSpacing.sm),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // Daisy Flower Like Button
                    InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: widget.onToggleLike,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _DaisyReactionIcon(
                              liked: post.likedByMe,
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${post.likesCount}',
                              style: BloomTypography.metricMd(
                                color: post.likedByMe
                                    ? cs.secondary
                                    : cs.onSurfaceVariant,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    // Comment Thread Toggle
                    InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: widget.onToggleThread,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.forum_outlined,
                              size: 18,
                              color: widget.isExpanded
                                  ? cs.secondary
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${post.commentsCount}',
                              style: BloomTypography.metricMd(
                                color: widget.isExpanded
                                    ? cs.secondary
                                    : cs.onSurfaceVariant,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                  onTap: widget.onShare,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.ios_share_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Reddit-Style Nested Comment Thread (lazy-loaded on expand)
          if (widget.isExpanded) ...[
            const SizedBox(height: BloomSpacing.md),
            if (widget.isLoadingComments)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: BloomColors.primary,
                    ),
                  ),
                ),
              )
            else ...[
              if (topLevel.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
                  child: Text(
                    'No replies yet — add a helpful note below.',
                    style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
                  ),
                )
              else
                for (final comment in topLevel) ...[
                  _CommentThreadBlock(
                    comment: comment,
                    replies: repliesByParent[comment.id] ?? const [],
                    postAuthorId: post.userId,
                    initialsFor: widget.initialsFor,
                    formatTime: widget.formatTime,
                    onToggleLike: widget.onToggleCommentLike,
                    onReply: () => setState(() => _replyingTo = comment),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                ],

              // Replying-to indicator chip
              if (_replyingTo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Text(
                        'Replying to ${_replyingTo!.authorName}',
                        style: BloomTypography.labelSm(color: cs.secondary),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => setState(() => _replyingTo = null),
                        child: Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

              // Inline Comment Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      maxLength: 400,
                      textCapitalization: TextCapitalization.sentences,
                      style: BloomTypography.bodyMd(color: cs.onSurface),
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        counterText: '',
                        isDense: true,
                        hintText: _replyingTo != null
                            ? 'Write a reply...'
                            : 'Add a comment to this thread...',
                        hintStyle: BloomTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ).copyWith(fontSize: 13),
                        filled: true,
                        fillColor: cs.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                          borderSide: BorderSide(color: cs.secondary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  InkWell(
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                    onTap: _sendingComment ? null : _send,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: BloomColors.primary,
                      ),
                      alignment: Alignment.center,
                      child: _sendingComment
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: BloomColors.onPrimary,
                              ),
                            )
                          : const Icon(
                              Icons.arrow_upward_rounded,
                              size: 18,
                              color: BloomColors.onPrimary,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _CommentThreadBlock extends StatelessWidget {
  const _CommentThreadBlock({
    required this.comment,
    required this.replies,
    required this.postAuthorId,
    required this.initialsFor,
    required this.formatTime,
    required this.onToggleLike,
    required this.onReply,
  });

  final CommunityComment comment;
  final List<CommunityComment> replies;
  final String postAuthorId;
  final String Function(String) initialsFor;
  final String Function(DateTime) formatTime;
  final ValueChanged<CommunityComment> onToggleLike;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOp = comment.userId == postAuthorId;

    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: cs.outlineVariant, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: BloomColors.primary,
                ),
                alignment: Alignment.center,
                child: Text(
                  initialsFor(comment.authorName),
                  style: BloomTypography.labelSm(color: BloomColors.onPrimary)
                      .copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  comment.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.labelMd(color: cs.secondary)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (isOp) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                  child: Text(
                    'OP',
                    style: BloomTypography.labelSm(
                      color: cs.onPrimaryContainer,
                    ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(width: 5),
              Text(
                '• ${formatTime(comment.createdAt)}',
                style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(BloomRadius.full),
                onTap: () => onToggleLike(comment),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DaisyReactionIcon(liked: comment.likedByMe, size: 16),
                      const SizedBox(width: 3),
                      Text(
                        '${comment.likesCount}',
                        style: BloomTypography.labelSm(
                          color: comment.likedByMe
                              ? cs.secondary
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            comment.body,
            style: BloomTypography.bodyMd(color: cs.onSurface)
                .copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: onReply,
            child: Text(
              'Reply',
              style: BloomTypography.labelSm(color: cs.onSurfaceVariant)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          // Nested Replies with Sunflower Yellow vertical thread line
          for (final reply in replies) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: BloomColors.primary, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cs.secondary,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initialsFor(reply.authorName),
                          style: BloomTypography.labelSm(
                            color: cs.onSecondary,
                          ).copyWith(fontSize: 9, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          reply.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BloomTypography.labelMd(color: cs.secondary)
                              .copyWith(fontSize: 12),
                        ),
                      ),
                      if (reply.userId == postAuthorId) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            'OP',
                            style: BloomTypography.labelSm(
                              color: cs.onPrimaryContainer,
                            ).copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      Text(
                        '• ${formatTime(reply.createdAt)}',
                        style: BloomTypography.labelSm(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    reply.body,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Custom 8-petal Daisy flower reaction icon:
/// - Untapped: crisp outline matching `onSurfaceVariant`
/// - Tapped: filled Sunflower Yellow (`#FFC815`) petals with `#3A1D0C` espresso outline & center
class _DaisyReactionIcon extends StatelessWidget {
  const _DaisyReactionIcon({
    required this.liked,
    this.size = 20,
  });

  final bool liked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DaisyReactionPainter(
          liked: liked,
          mutedColor: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DaisyReactionPainter extends CustomPainter {
  const _DaisyReactionPainter({
    required this.liked,
    required this.mutedColor,
  });

  final bool liked;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 24.0;

    final petalStroke = Paint()
      ..color = liked ? BloomColors.secondary : mutedColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (liked ? 1.4 : 1.6) * scale;

    final petalFill = Paint()
      ..color = BloomColors.primary
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * (math.pi / 4));
      final rect = Rect.fromCenter(
        center: Offset(0, -6.8 * scale),
        width: 4.2 * scale,
        height: 6.8 * scale,
      );
      if (liked) {
        canvas.drawOval(rect, petalFill);
      }
      canvas.drawOval(rect, petalStroke);
      canvas.restore();
    }

    final centerFill = Paint()
      ..color = liked ? BloomColors.secondary : mutedColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), 3.2 * scale, centerFill);
  }

  @override
  bool shouldRepaint(covariant _DaisyReactionPainter oldDelegate) =>
      oldDelegate.liked != liked || oldDelegate.mutedColor != mutedColor;
}
