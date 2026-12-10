import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_sync_service.dart';

/// A single text-only thread in Bloom Community (zero image payloads for
/// ultra-fast mobile loads and minimal Supabase egress).
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorTrack,
    required this.topic,
    required this.body,
    required this.likesCount,
    required this.commentsCount,
    required this.createdAt,
    this.quizTitle,
    this.quizScoreLabel,
    this.authorBadges = const [],
    this.likedByMe = false,
  });

  final String id;
  final String userId;
  final String authorName;
  final String authorTrack;
  final String topic; // 'ProfEd', 'GenEd', 'Major', 'Drill Win'
  final String body;
  final String? quizTitle;
  final String? quizScoreLabel;
  final List<String> authorBadges;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;
  final bool likedByMe;

  CommunityPost copyWith({
    int? likesCount,
    int? commentsCount,
    bool? likedByMe,
  }) {
    return CommunityPost(
      id: id,
      userId: userId,
      authorName: authorName,
      authorTrack: authorTrack,
      topic: topic,
      body: body,
      quizTitle: quizTitle,
      quizScoreLabel: quizScoreLabel,
      authorBadges: authorBadges,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }

  factory CommunityPost.fromRow(
    Map<String, dynamic> row, {
    bool likedByMe = false,
  }) {
    return CommunityPost(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      authorName: (row['author_name'] as String?) ?? 'Future Teacher',
      authorTrack: (row['author_track'] as String?) ?? 'Future LPT',
      topic: (row['topic'] as String?) ?? 'ProfEd',
      body: (row['body'] as String?) ?? '',
      quizTitle: row['quiz_title'] as String?,
      quizScoreLabel: row['quiz_score_label'] as String?,
      authorBadges: ((row['author_badges'] as List?) ?? const [])
          .map((e) => e.toString())
          .take(3)
          .toList(growable: false),
      likesCount: (row['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (row['comments_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ??
          DateTime.now(),
      likedByMe: likedByMe,
    );
  }
}

/// A comment or nested reply inside a Bloom Community post thread.
class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.authorName,
    required this.body,
    required this.likesCount,
    required this.createdAt,
    this.parentCommentId,
    this.likedByMe = false,
  });

  final String id;
  final String postId;
  final String? parentCommentId;
  final String userId;
  final String authorName;
  final String body;
  final int likesCount;
  final DateTime createdAt;
  final bool likedByMe;

  CommunityComment copyWith({
    int? likesCount,
    bool? likedByMe,
  }) {
    return CommunityComment(
      id: id,
      postId: postId,
      parentCommentId: parentCommentId,
      userId: userId,
      authorName: authorName,
      body: body,
      likesCount: likesCount ?? this.likesCount,
      createdAt: createdAt,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }

  factory CommunityComment.fromRow(
    Map<String, dynamic> row, {
    bool likedByMe = false,
  }) {
    return CommunityComment(
      id: row['id'] as String,
      postId: row['post_id'] as String,
      parentCommentId: row['parent_comment_id'] as String?,
      userId: row['user_id'] as String,
      authorName: (row['author_name'] as String?) ?? 'Future Teacher',
      body: (row['body'] as String?) ?? '',
      likesCount: (row['likes_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ??
          DateTime.now(),
      likedByMe: likedByMe,
    );
  }
}

class CommunityPageResult {
  const CommunityPageResult({
    required this.posts,
    required this.hasMore,
    this.nextCursor,
  });

  final List<CommunityPost> posts;
  final bool hasMore;
  final DateTime? nextCursor;
}

/// Cursor-paginated Supabase service for Bloom Community.
/// Only loads `pageSize` posts at a time (default 10) and lazy-loads comments
/// only when a user opens a specific thread.
class CommunityService {
  static const int defaultPageSize = 10;

  static SupabaseClient? get _client =>
      SupabaseSyncService.isInitialized ? Supabase.instance.client : null;

  static String? get currentUserId => _client?.auth.currentUser?.id;

  /// True only when the signed-in user has confirmed/verified their email.
  static bool get isEmailVerified =>
      _client?.auth.currentUser?.emailConfirmedAt != null;

  /// Fetches one page of posts older than [beforeCreatedAt].
  static Future<CommunityPageResult> fetchPostsPage({
    String? topicFilter,
    DateTime? beforeCreatedAt,
    int pageSize = defaultPageSize,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Cloud service is not configured yet.');
    }

    var query = client.from('community_posts').select(
          'id,user_id,author_name,author_track,topic,body,'
          'quiz_title,quiz_score_label,author_badges,likes_count,comments_count,created_at',
        );

    if (topicFilter != null && topicFilter.isNotEmpty && topicFilter != 'All') {
      query = query.eq('topic', topicFilter);
    }

    if (beforeCreatedAt != null) {
      query = query.lt('created_at', beforeCreatedAt.toUtc().toIso8601String());
    }

    // Fetch pageSize + 1 so we know whether more rows exist without COUNT(*).
    final raw = await query
        .order('created_at', ascending: false)
        .limit(pageSize + 1);

    final rows = List<Map<String, dynamic>>.from(raw);
    final hasMore = rows.length > pageSize;
    final pageRows = hasMore ? rows.sublist(0, pageSize) : rows;

    // Fetch liked state only for these specific post IDs.
    final uid = currentUserId;
    final likedIds = <String>{};
    if (uid != null && pageRows.isNotEmpty) {
      final postIds = pageRows.map((r) => r['id'] as String).toList();
      try {
        final likeRows = await client
            .from('community_post_likes')
            .select('post_id')
            .eq('user_id', uid)
            .inFilter('post_id', postIds);
        for (final row in List<Map<String, dynamic>>.from(likeRows)) {
          final pid = row['post_id'] as String?;
          if (pid != null) likedIds.add(pid);
        }
      } catch (e) {
        if (!kReleaseMode) {
          debugPrint('[BLOOM_COMMUNITY] Failed to fetch post likes: $e');
        }
      }
    }

    final posts = pageRows
        .map(
          (row) => CommunityPost.fromRow(
            row,
            likedByMe: likedIds.contains(row['id'] as String),
          ),
        )
        .toList(growable: false);

    return CommunityPageResult(
      posts: posts,
      hasMore: hasMore,
      nextCursor: posts.isNotEmpty ? posts.last.createdAt : null,
    );
  }

  /// Publishes a new text-only post and returns the inserted row.
  static Future<CommunityPost> createPost({
    required String authorName,
    required String authorTrack,
    required String topic,
    required String body,
    String? quizTitle,
    String? quizScoreLabel,
    List<String> authorBadges = const [],
  }) async {
    final client = _client;
    final uid = currentUserId;
    if (client == null || uid == null) {
      throw StateError('Please sign in to post in Bloom Community.');
    }
    if (!isEmailVerified) {
      throw StateError(
        'Please verify your email address in Account Center to post in Bloom Community.',
      );
    }

    final trimmedBody = body.trim();
    if (trimmedBody.isEmpty) {
      throw ArgumentError('Post cannot be empty.');
    }

    final inserted = await client
        .from('community_posts')
        .insert({
          'user_id': uid,
          'author_name': authorName.trim().isEmpty
              ? 'Future Teacher'
              : authorName.trim(),
          'author_track': authorTrack.trim().isEmpty
              ? 'Future LPT'
              : authorTrack.trim(),
          'topic': topic,
          'body': trimmedBody,
          'author_badges': authorBadges.take(3).toList(),
          if (quizTitle != null && quizTitle.trim().isNotEmpty)
            'quiz_title': quizTitle.trim(),
          if (quizScoreLabel != null && quizScoreLabel.trim().isNotEmpty)
            'quiz_score_label': quizScoreLabel.trim(),
        })
        .select(
          'id,user_id,author_name,author_track,topic,body,'
          'quiz_title,quiz_score_label,author_badges,likes_count,comments_count,created_at',
        )
        .single();

    return CommunityPost.fromRow(inserted, likedByMe: false);
  }

  static Future<void> deletePost(String postId) async {
    final client = _client;
    if (client == null) return;
    await client.from('community_posts').delete().eq('id', postId);
  }

  static Future<void> togglePostLike(
    String postId, {
    required bool currentlyLiked,
  }) async {
    final client = _client;
    final uid = currentUserId;
    if (client == null || uid == null) {
      throw StateError('Please sign in to react to posts.');
    }
    if (!isEmailVerified) {
      throw StateError(
        'Please verify your email address to react to posts.',
      );
    }

    if (currentlyLiked) {
      await client
          .from('community_post_likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', uid);
    } else {
      await client.from('community_post_likes').upsert({
        'post_id': postId,
        'user_id': uid,
      });
    }
  }

  /// Lazy-loads comments for a single post (capped at 50 per thread load).
  static Future<List<CommunityComment>> fetchComments(String postId) async {
    final client = _client;
    if (client == null) return const [];

    final raw = await client
        .from('community_comments')
        .select(
          'id,post_id,parent_comment_id,user_id,author_name,body,'
          'likes_count,created_at',
        )
        .eq('post_id', postId)
        .order('created_at', ascending: true)
        .limit(50);

    final rows = List<Map<String, dynamic>>.from(raw);
    final uid = currentUserId;
    final likedIds = <String>{};
    if (uid != null && rows.isNotEmpty) {
      final commentIds = rows.map((r) => r['id'] as String).toList();
      try {
        final likeRows = await client
            .from('community_comment_likes')
            .select('comment_id')
            .eq('user_id', uid)
            .inFilter('comment_id', commentIds);
        for (final row in List<Map<String, dynamic>>.from(likeRows)) {
          final cid = row['comment_id'] as String?;
          if (cid != null) likedIds.add(cid);
        }
      } catch (e) {
        if (!kReleaseMode) {
          debugPrint('[BLOOM_COMMUNITY] Failed to fetch comment likes: $e');
        }
      }
    }

    return rows
        .map(
          (row) => CommunityComment.fromRow(
            row,
            likedByMe: likedIds.contains(row['id'] as String),
          ),
        )
        .toList(growable: false);
  }

  static Future<CommunityComment> addComment({
    required String postId,
    String? parentCommentId,
    required String authorName,
    required String body,
  }) async {
    final client = _client;
    final uid = currentUserId;
    if (client == null || uid == null) {
      throw StateError('Please sign in to comment.');
    }
    if (!isEmailVerified) {
      throw StateError(
        'Please verify your email address to comment in Bloom Community.',
      );
    }

    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Comment cannot be empty.');
    }

    final inserted = await client
        .from('community_comments')
        .insert({
          'post_id': postId,
          'parent_comment_id': ?parentCommentId,
          'user_id': uid,
          'author_name': authorName.trim().isEmpty
              ? 'Future Teacher'
              : authorName.trim(),
          'body': trimmed,
        })
        .select(
          'id,post_id,parent_comment_id,user_id,author_name,body,'
          'likes_count,created_at',
        )
        .single();

    return CommunityComment.fromRow(inserted, likedByMe: false);
  }

  static Future<void> deleteComment(String commentId) async {
    final client = _client;
    if (client == null) return;
    await client.from('community_comments').delete().eq('id', commentId);
  }

  static Future<void> toggleCommentLike(
    String commentId, {
    required bool currentlyLiked,
  }) async {
    final client = _client;
    final uid = currentUserId;
    if (client == null || uid == null) {
      throw StateError('Please sign in to react to comments.');
    }
    if (!isEmailVerified) {
      throw StateError(
        'Please verify your email address to react to comments.',
      );
    }

    if (currentlyLiked) {
      await client
          .from('community_comment_likes')
          .delete()
          .eq('comment_id', commentId)
          .eq('user_id', uid);
    } else {
      await client.from('community_comment_likes').upsert({
        'comment_id': commentId,
        'user_id': uid,
      });
    }
  }

  static Future<void> reportContent({
    String? postId,
    String? commentId,
    required String reason,
  }) async {
    final client = _client;
    final uid = currentUserId;
    if (client == null || uid == null) {
      throw StateError('Please sign in to report content.');
    }

    await client.from('community_reports').insert({
      'post_id': ?postId,
      'comment_id': ?commentId,
      'reporter_id': uid,
      'reason': reason.trim(),
    });
  }
}
