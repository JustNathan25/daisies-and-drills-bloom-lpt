import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/bloom_ai_quiz_service.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import 'bloom_ai_chat_screen.dart';
import 'guided_lesson_screen.dart';
import 'learn_study_tools_screens.dart';
import 'match_rush_screen.dart';
import 'study_match_screen.dart';

/// Guard to prevent stacking duplicate guided lessons on rapid taps.
bool _isModuleReaderOpen = false;

/// Opens the full-screen 4-Step Guided Active-Learning Lesson used across
/// Home Dashboard, Learn Tab, Profile, and Quiz Result.
Future<void> showStudyModuleReader({
  required BuildContext context,
  required BloomAppState appState,
  required StudyModule module,
  void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz,
}) async {
  if (_isModuleReaderOpen) return;
  _isModuleReaderOpen = true;

  appState.markModuleOpened(module.id);
  final topicQs = appState.questionsForSubCategory(module.subCategory);

  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => GuidedLessonScreen(
          appState: appState,
          moduleId: module.id,
          fallbackModule: module,
          topicQs: topicQs,
          onStartQuiz: onStartQuiz,
        ),
      ),
    );
  } finally {
    _isModuleReaderOpen = false;
  }
}

/// Minimalist Learn Tab â€” matches the Stitch "Learn Tab (Minimalist)" design:
/// Clean header, pill search & subject filters, Up Next focal card,
/// 3-tile Study Tools strip (Bloom AI, Flashcards, Match Rush),
/// "Learn with other Learners" Study Match banner, and clean divided lesson list.
class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({
    super.key,
    required this.appState,
    required this.onOpenProfile,
    this.onStartQuiz,
  });

  final BloomAppState appState;
  final VoidCallback onOpenProfile;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz;

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  LptSubject? _selectedSubject;
  bool _savedOnly = false;
  int _remainingAiToday = BloomAiQuizService.dailyFreeAiLimit;

  @override
  void initState() {
    super.initState();
    if (widget.appState.isSignedIn && !widget.appState.isPreviewMode) {
      BloomAiQuizService.fetchRemainingAiQuota().then((rem) {
        if (mounted) setState(() => _remainingAiToday = rem);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBloomAiChat() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BloomAiChatScreen(
          appState: widget.appState,
          initialRemainingDrills: _remainingAiToday,
          onRemainingChanged: (rem) {
            if (mounted) setState(() => _remainingAiToday = rem);
          },
          onStartQuiz: widget.onStartQuiz,
        ),
      ),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'child_care':
        return Icons.psychology_outlined;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'devices':
        return Icons.devices_outlined;
      case 'article':
        return Icons.menu_book_outlined;
      case 'translate':
        return Icons.translate_rounded;
      case 'science':
        return Icons.science_outlined;
      case 'history_edu':
        return Icons.account_balance_outlined;
      case 'gavel':
        return Icons.gavel_outlined;
      case 'school':
        return Icons.school_rounded;
      case 'calculate':
        return Icons.calculate_outlined;
      case 'favorite_outline':
        return Icons.favorite_outline;
      case 'music_note':
        return Icons.music_note_outlined;
      case 'build':
        return Icons.build_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  String _chapterTitleFor(LptSubject subject) {
    switch (subject) {
      case LptSubject.profEd:
        return 'Professional Education';
      case LptSubject.genEd:
        return 'General Education';
      case LptSubject.specialization:
        return 'Major â€¢ ${widget.appState.major}';
    }
  }

  void _openModuleReader(StudyModule module) {
    showStudyModuleReader(
      context: context,
      appState: widget.appState,
      module: module,
      onStartQuiz: widget.onStartQuiz,
    );
  }

  Widget _buildMinimalistHeader(
    BuildContext context,
    ColorScheme cs,
    int totalLessons,
    int masteredCount,
  ) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.pageMargin,
          BloomSpacing.md,
          BloomSpacing.pageMargin,
          BloomSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.appState.tr('Learn', 'Mag-aral'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.headlineLg(color: cs.secondary)
                        .copyWith(fontSize: 28, height: 1.15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$totalLessons lessons â€¢ $masteredCount mastered',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            // Streak pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_florist_rounded,
                    size: 16,
                    color: cs.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.appState.streakDays}d',
                    style: BloomTypography.labelMd(
                      color: cs.onPrimaryContainer,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.xs),
            // Circular profile button
            InkWell(
              borderRadius: BorderRadius.circular(BloomRadius.full),
              onTap: widget.onOpenProfile,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 19,
                  color: cs.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpNextCard(
    BuildContext context,
    ColorScheme cs,
    StudyModule module,
  ) {
    final hasStarted = module.progress > 0;
    final visibleProgress = module.isCompleted
        ? 1.0
        : math.max(0.08, module.progress.clamp(0.0, 1.0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Up Next',
              style: BloomTypography.titleLg(color: cs.secondary),
            ),
            Flexible(
              child: Text(
                '${module.subject.shortLabel} â€¢ ${module.moduleLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.xs),
        Container(
          padding: const EdgeInsets.all(BloomSpacing.md),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(BloomRadius.xl),
            border: Border.all(color: cs.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: BloomColors.secondary.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BloomTypography.titleLg(color: cs.secondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${module.lessonMetaLabel} â€¢ ${module.subCategory}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BloomTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ).copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                    child: Icon(
                      _iconFor(module.iconName),
                      size: 20,
                      color: cs.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      child: SizedBox(
                        height: 6,
                        child: LinearProgressIndicator(
                          value: visibleProgress,
                          backgroundColor: cs.surfaceContainer,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            BloomColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Material(
                    color: BloomColors.primary,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: () => _openModuleReader(module),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                              color: BloomColors.onPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              hasStarted ? 'Continue' : 'Start Lesson',
                              style: BloomTypography.labelMd(
                                color: BloomColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudyToolsStrip(
    BuildContext context,
    ColorScheme cs,
    int totalFlashcards,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StudyToolTile(
              icon: Icons.auto_awesome_rounded,
              title: 'Bloom AI',
              subtitle: '$_remainingAiToday left',
              highlighted: true,
              onTap: _openBloomAiChat,
            ),
          ),
          const SizedBox(width: BloomSpacing.xs),
          Expanded(
            child: _StudyToolTile(
              icon: Icons.style_outlined,
              title: 'Flashcards',
              subtitle: '$totalFlashcards cards',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FlashcardDeckScreen(
                      appState: widget.appState,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: BloomSpacing.xs),
          Expanded(
            child: _StudyToolTile(
              icon: Icons.extension_outlined,
              title: 'Match Rush',
              subtitle: '60s game',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MatchRushScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearnWithOthersCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF2B1B12) : BloomColors.secondary;
    final borderColor =
        isDark ? BloomColors.primary.withValues(alpha: 0.35) : Colors.transparent;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(BloomRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StudyMatchScreen(appState: widget.appState),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(BloomSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.xl),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: BloomColors.secondary.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 68,
                    height: 28,
                    child: Stack(
                      children: [
                        _MiniAvatarCircle(
                          initials: 'MC',
                          bg: BloomColors.primary,
                          fg: BloomColors.onPrimary,
                          ringColor: cardBg,
                          left: 0,
                        ),
                        _MiniAvatarCircle(
                          initials: 'JR',
                          bg: BloomColors.primaryContainer,
                          fg: BloomColors.secondary,
                          ringColor: cardBg,
                          left: 19,
                        ),
                        _MiniAvatarCircle(
                          initials: 'AL',
                          bg: Colors.white,
                          fg: BloomColors.secondary,
                          ringColor: cardBg,
                          left: 38,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Study Match â€¢ Live Quiz',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.labelSm(
                        color: BloomColors.primary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                    color: BloomColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              Text(
                'Learn with other Learners',
                style: BloomTypography.titleLg(color: Colors.white),
              ),
              const SizedBox(height: 3),
              Text(
                'Join live 5-player LET quiz matches, test your speed, and cheer each other on.',
                style: BloomTypography.bodyMd(
                  color: Colors.white.withValues(alpha: 0.82),
                ).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonListCard(
    BuildContext context,
    ColorScheme cs,
    List<StudyModule> modules,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < modules.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: cs.outlineVariant,
              ),
            _LessonRow(
              module: modules[i],
              icon: _iconFor(modules[i].iconName),
              onTap: () => _openModuleReader(modules[i]),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allModules = widget.appState.modules;
    final activeSubjects = widget.appState.activeSubjects;
    if (_selectedSubject != null &&
        !activeSubjects.contains(_selectedSubject)) {
      _selectedSubject = null;
    }

    final continueModule = widget.appState.continueReadingModule;
    final savedCount = allModules.where((m) => m.isSaved).length;
    final completedTotal = allModules.where((m) => m.isCompleted).length;
    final totalFlashcards = allModules.fold<int>(
      0,
      (sum, m) => sum + m.flashcards.length,
    );

    final filtered = allModules.where((m) {
      final matchesSaved = !_savedOnly || m.isSaved;
      final matchesSubject =
          _selectedSubject == null || m.subject == _selectedSubject;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          m.title.toLowerCase().contains(q) ||
          m.summary.toLowerCase().contains(q) ||
          m.subCategory.toLowerCase().contains(q);
      return matchesSaved && matchesSubject && matchesQuery;
    }).toList();

    final showGroupedChapters =
        _selectedSubject == null && !_savedOnly && _searchQuery.trim().isEmpty;

    return RefreshIndicator(
      color: BloomColors.secondary,
      backgroundColor: BloomColors.primary,
      onRefresh: widget.appState.pullToRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: BloomSpacing.section),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Minimalist Top Header
                _buildMinimalistHeader(
                  context,
                  cs,
                  allModules.length,
                  completedTotal,
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BloomSpacing.pageMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: BloomSpacing.xs),

                      // 2. Clean Search + Minimal Category Pills
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search lessons, laws, or theories...',
                          filled: true,
                          fillColor: cs.surfaceContainerLowest,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: cs.onSurfaceVariant,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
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
                            borderSide:
                                BorderSide(color: cs.secondary, width: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _CategoryTabPill(
                              label: 'All',
                              selected:
                                  _selectedSubject == null && !_savedOnly,
                              onTap: () => setState(() {
                                _selectedSubject = null;
                                _savedOnly = false;
                              }),
                            ),
                            for (final subj in activeSubjects) ...[
                              const SizedBox(width: BloomSpacing.xs),
                              _CategoryTabPill(
                                label: subj == LptSubject.specialization
                                    ? 'Major'
                                    : subj.shortLabel,
                                selected:
                                    _selectedSubject == subj && !_savedOnly,
                                onTap: () => setState(() {
                                  _selectedSubject = subj;
                                  _savedOnly = false;
                                }),
                              ),
                            ],
                            if (savedCount > 0) ...[
                              const SizedBox(width: BloomSpacing.xs),
                              _CategoryTabPill(
                                label: 'Saved ($savedCount)',
                                selected: _savedOnly,
                                onTap: () => setState(() {
                                  _savedOnly = !_savedOnly;
                                  if (_savedOnly) _selectedSubject = null;
                                }),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: BloomSpacing.lg),

                      // 3. Up Next Focal Card
                      _buildUpNextCard(context, cs, continueModule),

                      const SizedBox(height: BloomSpacing.lg),

                      // 4. Minimalist Study Tools Strip (3 Clean Tiles)
                      _buildStudyToolsStrip(context, cs, totalFlashcards),

                      const SizedBox(height: BloomSpacing.lg),

                      // 5. Highlight Feature: Learn with other Learners
                      _buildLearnWithOthersCard(context),

                      const SizedBox(height: BloomSpacing.lg),

                      // 6. Clean Lesson List
                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(BloomSpacing.xl),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(BloomRadius.xl),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 32,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(height: BloomSpacing.xs),
                              Text(
                                'No matching lessons',
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try another keyword or clear your subject filter.',
                                textAlign: TextAlign.center,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (showGroupedChapters)
                        for (final subj in activeSubjects) ...[
                          Builder(
                            builder: (ctx) {
                              final group = filtered
                                  .where((m) => m.subject == subj)
                                  .toList(growable: false);
                              if (group.isEmpty) return const SizedBox.shrink();
                              final done =
                                  group.where((m) => m.isCompleted).length;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: BloomSpacing.lg,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _chapterTitleFor(subj),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: BloomTypography.titleLg(
                                              color: cs.secondary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: BloomSpacing.sm),
                                        Text(
                                          '$done / ${group.length}',
                                          style: BloomTypography.labelMd(
                                            color: cs.onSurfaceVariant,
                                          ).copyWith(
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: BloomSpacing.xs),
                                    _buildLessonListCard(ctx, cs, group),
                                  ],
                                ),
                              );
                            },
                          ),
                        ]
                      else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _savedOnly
                                  ? 'Saved Lessons'
                                  : (_selectedSubject != null
                                      ? _chapterTitleFor(_selectedSubject!)
                                      : 'Search Results'),
                              style:
                                  BloomTypography.titleLg(color: cs.secondary),
                            ),
                            Text(
                              '${filtered.length} found',
                              style: BloomTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.xs),
                        _buildLessonListCard(context, cs, filtered),
                        const SizedBox(height: BloomSpacing.lg),
                      ],

                      // 7. Quick Secondary Study Reference Pills (Laws & My Notes)
                      Wrap(
                        spacing: BloomSpacing.xs,
                        runSpacing: BloomSpacing.xs,
                        children: [
                          _SecondaryLinkChip(
                            icon: Icons.gavel_rounded,
                            label: 'Laws & Theorists (24)',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const LawsAndTheoristsScreen(),
                                ),
                              );
                            },
                          ),
                          _SecondaryLinkChip(
                            icon: Icons.edit_note_rounded,
                            label:
                                'My Notes (${widget.appState.savedNotesCount})',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MyStudyNotesScreen(
                                    appState: widget.appState,
                                    onOpenLesson: _openModuleReader,
                                  ),
                                ),
                              );
                            },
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
    );
  }
}

class _CategoryTabPill extends StatelessWidget {
  const _CategoryTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? cs.secondary : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.full),
            border: Border.all(
              color: selected ? cs.secondary : cs.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: BloomTypography.labelMd(
              color: selected ? cs.onSecondary : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyToolTile extends StatelessWidget {
  const _StudyToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tileBg = highlighted
        ? cs.primaryContainer.withValues(alpha: 0.65)
        : cs.surfaceContainerLowest;
    final tileBorder = highlighted
        ? BloomColors.primary.withValues(alpha: 0.55)
        : cs.outlineVariant;
    final iconBg = highlighted ? BloomColors.primary : cs.surfaceContainerLow;
    final iconFg = highlighted ? BloomColors.onPrimary : cs.secondary;

    return Material(
      color: tileBg,
      borderRadius: BorderRadius.circular(BloomRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.xl),
            border: Border.all(color: tileBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(BloomRadius.sm),
                ),
                child: Icon(icon, size: 17, color: iconFg),
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.labelLg(color: cs.secondary)
                        .copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.labelSm(
                      color: highlighted
                          ? cs.onPrimaryContainer
                          : cs.onSurfaceVariant,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAvatarCircle extends StatelessWidget {
  const _MiniAvatarCircle({
    required this.initials,
    required this.bg,
    required this.fg,
    required this.ringColor,
    required this.left,
  });

  final String initials;
  final Color bg;
  final Color fg;
  final Color ringColor;
  final double left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: ringColor, width: 2),
        ),
        child: Text(
          initials,
          style: BloomTypography.labelSm(color: fg).copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.module,
    required this.icon,
    required this.onTap,
  });

  final StudyModule module;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isGenEd = module.subject == LptSubject.genEd;
    final iconBg = module.isCompleted
        ? BloomColors.successContainer
        : (isGenEd ? cs.primaryContainer : cs.surfaceContainerLow);
    final iconFg = module.isCompleted
        ? BloomColors.onSuccessContainer
        : cs.secondary;

    final metaParts = <String>[
      module.subCategory,
      '${module.readMinutes} min',
      if (module.isCompleted)
        'Mastered'
      else if (module.progress > 0)
        '${(module.progress * 100).round()}%',
    ];

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BloomSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(BloomRadius.sm),
              ),
              child: Icon(
                module.isCompleted ? Icons.check_rounded : icon,
                size: 18,
                color: iconFg,
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.titleMd(color: cs.secondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    metaParts.join(' â€¢ '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.bodyMd(
                      color: cs.onSurfaceVariant,
                    ).copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryLinkChip extends StatelessWidget {
  const _SecondaryLinkChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.full),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: cs.secondary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.labelMd(color: cs.secondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
