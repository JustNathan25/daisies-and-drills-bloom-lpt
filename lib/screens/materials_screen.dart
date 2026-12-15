import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'guided_lesson_screen.dart';
import 'learn_study_tools_screens.dart';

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

/// Learn Tab (Study Path Library) — Grouped Mastery Chapters + 4-Step Guided
/// Active-Learning Lessons (Understand -> Distinguish -> Recall -> Apply).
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'child_care':
        return Icons.child_care_outlined;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'devices':
        return Icons.devices_outlined;
      case 'article':
        return Icons.article_outlined;
      case 'translate':
        return Icons.translate;
      case 'science':
        return Icons.science_outlined;
      case 'history_edu':
        return Icons.history_edu;
      case 'gavel':
        return Icons.gavel_outlined;
      case 'school':
        return Icons.school_outlined;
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
        return 'Professional Education (ProfEd)';
      case LptSubject.genEd:
        return 'General Education (GenEd)';
      case LptSubject.specialization:
        return 'Specialization (${widget.appState.major})';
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

  Widget _buildLessonCard(BuildContext context, ColorScheme cs, StudyModule module) {
    return Padding(
      padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
      child: BloomCard(
        onTap: () => _openModuleReader(module),
        padding: const EdgeInsets.all(BloomSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: module.isCompleted
                        ? BloomColors.successContainer
                        : cs.primaryContainer,
                    borderRadius: BorderRadius.circular(BloomRadius.md),
                  ),
                  child: Icon(
                    module.isCompleted
                        ? Icons.check_circle_rounded
                        : _iconFor(module.iconName),
                    size: 20,
                    color: module.isCompleted
                        ? BloomColors.onSuccessContainer
                        : cs.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: BloomSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        style: BloomTypography.titleMd(color: cs.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${module.moduleLabel} • ${module.lessonMetaLabel}',
                        style: BloomTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ).copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _MiniTag(
                  label: module.isCompleted
                      ? 'Mastered ✓'
                      : (module.progress > 0
                          ? '${(module.progress * 100).round()}% done'
                          : '4-Step Lesson'),
                  bg: module.isCompleted
                      ? BloomColors.successContainer
                      : cs.surfaceContainerLow,
                  fg: module.isCompleted
                      ? BloomColors.onSuccessContainer
                      : cs.secondary,
                ),
                if (module.flashcards.isNotEmpty)
                  _MiniTag(
                    label: '${module.flashcards.length} Flashcards',
                    bg: cs.primaryContainer.withValues(alpha: 0.7),
                    fg: cs.onPrimaryContainer,
                  ),
                if (module.quickChecks.isNotEmpty)
                  _MiniTag(
                    label: '${module.quickChecks.length} Checks',
                    bg: cs.surfaceContainerLow,
                    fg: cs.onSurfaceVariant,
                  ),
              ],
            ),
            if (module.progress > 0 && !module.isCompleted) ...[
              const SizedBox(height: 8),
              BloomProgressBar(value: module.progress),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allModules = widget.appState.modules;
    final activeSubjects = widget.appState.activeSubjects;
    if (_selectedSubject != null && !activeSubjects.contains(_selectedSubject)) {
      _selectedSubject = null;
    }

    final continueModule = widget.appState.continueReadingModule;
    final hasStartedReading = continueModule.progress > 0;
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

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return RefreshIndicator(
      color: BloomColors.secondary,
      backgroundColor: BloomColors.primary,
      onRefresh: widget.appState.pullToRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: BloomSpacing.section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloomLivelyHeader(
              topPadding: BloomSpacing.md,
              bottomPadding: BloomSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BloomTopHeader(
                    streakDays: widget.appState.streakDays,
                    bestStreakDays: widget.appState.bestStreakDays,
                    studiedToday: widget.appState.studiedToday,
                    last7Days: widget.appState.last7DaysActivity,
                    hasPendingSync: widget.appState.hasPendingSync,
                    isPreviewMode: widget.appState.isPreviewMode,
                    onOpenProfile: widget.onOpenProfile,
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.appState.tr('Learn', 'Mag-aral'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BloomTypography.headlineLg(color: headerFg),
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          '$completedTotal / ${allModules.length} Mastered',
                          style: BloomTypography.labelSm(color: cs.secondary)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.xs),
                  Text(
                    '4-step guided PRC lessons: Understand → Distinguish → Recall → Apply.',
                    style: BloomTypography.bodyMd(color: headerSubFg),
                  ),
                ],
              ),
            ),
            Center(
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
                      // Visual 2x2 "Choose How You Want to Study" Card Picker
                      Text(
                        widget.appState.tr(
                          'Choose How to Study',
                          'Pumili ng Paraan ng Pag-aaral',
                        ),
                        style: BloomTypography.titleLg(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StudyModeCard(
                                icon: Icons.style_rounded,
                                title: 'Flashcards',
                                subtitle: 'Flip, shuffle & self-rate',
                                badgeText: '$totalFlashcards cards',
                                accentBg: BloomColors.primary,
                                accentFg: BloomColors.onPrimary,
                                highlightCard: true,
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
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: _StudyModeCard(
                                icon: Icons.auto_stories_rounded,
                                title: 'Guided Lessons',
                                subtitle: '4-step active deep dive',
                                badgeText: '${allModules.length} lessons',
                                accentBg: cs.secondary,
                                accentFg: cs.onSecondary,
                                onTap: () => _openModuleReader(continueModule),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StudyModeCard(
                                icon: Icons.gavel_rounded,
                                title: 'Laws & Theorists',
                                subtitle: 'Instant pocket reference',
                                badgeText: '24 refs',
                                accentBg: BloomColors.successContainer,
                                accentFg: BloomColors.onSuccessContainer,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const LawsAndTheoristsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: _StudyModeCard(
                                icon: Icons.edit_note_rounded,
                                title: 'My Study Notes',
                                subtitle: 'Your own mnemonics',
                                badgeText:
                                    '${widget.appState.savedNotesCount} saved',
                                accentBg: cs.primaryContainer,
                                accentFg: cs.onPrimaryContainer,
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
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),

                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: const InputDecoration(
                          hintText: 'Search lessons, theories, or laws...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All (${allModules.length})',
                              selected: _selectedSubject == null && !_savedOnly,
                              onTap: () => setState(() {
                                _selectedSubject = null;
                                _savedOnly = false;
                              }),
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            _FilterChip(
                              label: 'Saved ($savedCount)',
                              selected: _savedOnly,
                              onTap: () => setState(() {
                                _savedOnly = !_savedOnly;
                                if (_savedOnly) _selectedSubject = null;
                              }),
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            ...activeSubjects.map(
                              (subject) => Padding(
                                padding: const EdgeInsets.only(
                                  right: BloomSpacing.sm,
                                ),
                                child: _FilterChip(
                                  label: subject.shortLabel,
                                  selected: _selectedSubject == subject &&
                                      !_savedOnly,
                                  onTap: () => setState(() {
                                    _savedOnly = false;
                                    _selectedSubject = subject;
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: BloomSpacing.xl),
                      Text(
                        continueModule.isCompleted
                            ? 'All Lessons Mastered'
                            : (hasStartedReading
                                ? 'Continue Guided Lesson'
                                : 'Recommended Next Lesson'),
                        style: BloomTypography.titleLg(color: cs.onSurface),
                      ),
                      const SizedBox(height: BloomSpacing.md),

                      BloomCard(
                        radius: BloomRadius.xl,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.full,
                                      ),
                                    ),
                                    child: Text(
                                      continueModule.moduleLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.labelMd(
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                Text(
                                  '${(continueModule.progress * 100).round()}%',
                                  style: BloomTypography.metricMd(
                                    color: cs.secondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            Text(
                              continueModule.title,
                              style: BloomTypography.titleLg(
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.xs),
                            Text(
                              '${continueModule.lessonMetaLabel} • ${continueModule.summary}',
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            BloomProgressBar(value: continueModule.progress),
                            const SizedBox(height: BloomSpacing.lg),
                            BloomPrimaryButton(
                              label: continueModule.isCompleted
                                  ? 'Review Lesson Again'
                                  : (hasStartedReading
                                      ? 'Resume 4-Step Lesson'
                                      : 'Start 4-Step Lesson'),
                              icon: Icons.play_arrow_rounded,
                              onPressed: () =>
                                  _openModuleReader(continueModule),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: BloomSpacing.xl),

                      // Grouped Mastery Chapters OR Filtered Flat List
                      if (filtered.isEmpty)
                        BloomCard(
                          radius: BloomRadius.xl,
                          child: Column(
                            children: [
                              Icon(
                                _savedOnly
                                    ? Icons.bookmark_border
                                    : Icons.menu_book_outlined,
                                size: 32,
                                color: cs.outline,
                              ),
                              const SizedBox(height: BloomSpacing.sm),
                              Text(
                                _savedOnly
                                    ? 'No saved lessons yet'
                                    : 'No lessons match your filter',
                                style: BloomTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _savedOnly
                                    ? 'Tap the bookmark icon inside any lesson to save it here.'
                                    : 'Try clearing your search or switching subject filters.',
                                textAlign: TextAlign.center,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: BloomSpacing.md),
                              BloomSecondaryButton(
                                label: 'Show All Lessons',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _selectedSubject = null;
                                    _savedOnly = false;
                                    _searchQuery = '';
                                  });
                                },
                              ),
                            ],
                          ),
                        )
                      else if (showGroupedChapters)
                        ...activeSubjects.map((subject) {
                          final chapterMods = filtered
                              .where((m) => m.subject == subject)
                              .toList(growable: false);
                          if (chapterMods.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          final mastered =
                              chapterMods.where((m) => m.isCompleted).length;
                          final chapterRatio = mastered / chapterMods.length;

                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: BloomSpacing.xl,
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
                                        _chapterTitleFor(subject),
                                        style: BloomTypography.titleLg(
                                          color: cs.secondary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: mastered == chapterMods.length
                                            ? BloomColors.successContainer
                                            : cs.primaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.full,
                                        ),
                                      ),
                                      child: Text(
                                        '$mastered / ${chapterMods.length} Mastered',
                                        style: BloomTypography.labelSm(
                                          color: mastered == chapterMods.length
                                              ? BloomColors.onSuccessContainer
                                              : cs.onPrimaryContainer,
                                        ).copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                BloomProgressBar(
                                  value: chapterRatio,
                                  fillColor: mastered == chapterMods.length
                                      ? BloomColors.success
                                      : BloomColors.primary,
                                ),
                                const SizedBox(height: BloomSpacing.md),
                                ...chapterMods.map(
                                  (m) => _buildLessonCard(context, cs, m),
                                ),
                              ],
                            ),
                          );
                        })
                      else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _savedOnly
                                    ? 'Saved Lessons'
                                    : (_selectedSubject != null
                                        ? _chapterTitleFor(_selectedSubject!)
                                        : 'Search Results'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BloomTypography.titleLg(
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.xs),
                            Text(
                              '${filtered.length} shown',
                              style: BloomTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.md),
                        ...filtered.map(
                          (m) => _buildLessonCard(context, cs, m),
                        ),
                      ],
                    ],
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

class _StudyModeCard extends StatelessWidget {
  const _StudyModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.accentBg,
    required this.accentFg,
    required this.onTap,
    this.highlightCard = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color accentBg;
  final Color accentFg;
  final VoidCallback onTap;
  final bool highlightCard;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BloomCard(
      onTap: onTap,
      radius: BloomRadius.xl,
      backgroundColor: highlightCard
          ? cs.primaryContainer.withValues(alpha: 0.72)
          : cs.surfaceContainerLowest,
      borderColor: highlightCard ? BloomColors.primary : cs.outlineVariant,
      padding: const EdgeInsets.all(BloomSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                child: Icon(icon, size: 19, color: accentFg),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Text(
                    badgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        BloomTypography.labelSm(color: cs.secondary).copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BloomSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BloomTypography.titleMd(color: cs.secondary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                    .copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BloomRadius.full),
      ),
      child: Text(
        label,
        style: BloomTypography.labelSm(color: fg).copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? cs.secondary : cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? cs.onSecondary : cs.onSurface,
          ),
        ),
      ),
    );
  }
}
