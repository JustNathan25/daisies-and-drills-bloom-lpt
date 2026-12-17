import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/bloom_ai_quiz_service.dart';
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
  final TextEditingController _aiPromptController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  LptSubject? _selectedSubject;
  bool _savedOnly = false;
  int _aiCount = 5;
  String _aiDifficulty = 'adaptive';
  bool _isGeneratingAi = false;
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
    _aiPromptController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _starterAiPrompts {
    final major = widget.appState.cmsMajorTag;
    return [
      'Piaget vs. Vygotsky',
      'RA 7836 & Magna Carta',
      'Assessment of Learning',
      'GenEd Math Word Problems',
      if (major != null && major.isNotEmpty) '$major LET Scenarios',
    ];
  }

  Future<void> _generateAiDrill([String? presetPrompt]) async {
    if (_isGeneratingAi) return;
    final prompt = (presetPrompt ?? _aiPromptController.text).trim();
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(
              widget.appState.tr(
                'Type a LET topic first — or tap any quick prompt chip.',
                'Mag-type muna ng LET topic — o pumili sa quick prompts.',
              ),
            ),
          ),
        );
      return;
    }
    if (presetPrompt != null) {
      _aiPromptController.text = presetPrompt;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isGeneratingAi = true);

    try {
      final result = await BloomAiQuizService.generateDrill(
        appState: widget.appState,
        rawPrompt: prompt,
        count: _aiCount,
        difficultyPref: _aiDifficulty,
      );
      if (!mounted) return;
      if (result.remainingAiToday != null) {
        setState(() => _remainingAiToday = result.remainingAiToday!);
      }
      if (result.questions.isEmpty || widget.onStartQuiz == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              duration: Duration(seconds: 3),
              content: Text('No matching questions found. Try another LET topic.'),
            ),
          );
        return;
      }
      if (result.statusNote != null && result.statusNote!.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 3),
              content: Text(result.statusNote!),
            ),
          );
      }
      widget.onStartQuiz!(
        quizKey: 'ai_${prompt.toLowerCase().hashCode}',
        title: result.title,
        subtitle: result.subtitle,
        questions: result.questions,
        mode: QuizMode.practice,
      );
    } finally {
      if (mounted) setState(() => _isGeneratingAi = false);
    }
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
                    widget.appState.tr(
                      'Prompt Bloom AI for custom LET drills, or study manually below.',
                      'Mag-prompt kay Bloom AI para sa custom drill, o mag-aral nang manual sa ibaba.',
                    ),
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
                      // 1. Minimalist AI-First Study Studio (Hybrid Verified Bank + Bloom AI)
                      BloomCard(
                        radius: BloomRadius.xl,
                        borderColor: BloomColors.primary.withValues(alpha: 0.7),
                        padding: const EdgeInsets.all(BloomSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: BloomColors.primary,
                                    borderRadius:
                                        BorderRadius.circular(BloomRadius.md),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 18,
                                    color: BloomColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: BloomSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.appState.tr(
                                          'Bloom AI Study Studio',
                                          'Bloom AI Study Studio',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.titleMd(
                                          color: cs.secondary,
                                        ),
                                      ),
                                      Text(
                                        'Hybrid • Verified PRC Bank + AI',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius:
                                        BorderRadius.circular(BloomRadius.full),
                                  ),
                                  child: Text(
                                    '$_remainingAiToday/${BloomAiQuizService.dailyFreeAiLimit} AI left',
                                    style: BloomTypography.labelSm(
                                      color: cs.onPrimaryContainer,
                                    ).copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            TextField(
                              controller: _aiPromptController,
                              enabled: !_isGeneratingAi,
                              maxLines: 2,
                              minLines: 1,
                              textInputAction: TextInputAction.send,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(180),
                              ],
                              onSubmitted: (_) => _generateAiDrill(),
                              decoration: InputDecoration(
                                hintText: widget.appState.tr(
                                  'What do you want to master? e.g. Piaget vs. Vygotsky, RA 7836...',
                                  'Ano ang gusto mong pag-aralan? hal. Piaget vs. Vygotsky, RA 7836...',
                                ),
                                prefixIcon: Icon(
                                  Icons.psychology_alt_outlined,
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.sm),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _starterAiPrompts
                                    .map(
                                      (p) => Padding(
                                        padding:
                                            const EdgeInsets.only(right: 6),
                                        child: ActionChip(
                                          label: Text(
                                            p,
                                            style: BloomTypography.labelSm(
                                              color: cs.secondary,
                                            ),
                                          ),
                                          backgroundColor: cs.surfaceContainerLow,
                                          side: BorderSide(
                                            color: cs.outlineVariant,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          onPressed: _isGeneratingAi
                                              ? null
                                              : () => _generateAiDrill(p),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.sm),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final n in const [5, 10, 15])
                                  _CompactOptionPill(
                                    label: '$n items',
                                    selected: _aiCount == n,
                                    onTap: () => setState(() => _aiCount = n),
                                  ),
                                const SizedBox(width: 4),
                                for (final entry in const [
                                  ('adaptive', 'Adaptive'),
                                  ('easy', 'Easy'),
                                  ('difficult', 'Board-Level'),
                                ])
                                  _CompactOptionPill(
                                    label: entry.$2,
                                    selected: _aiDifficulty == entry.$1,
                                    onTap: () => setState(
                                      () => _aiDifficulty = entry.$1,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            BloomPrimaryButton(
                              label: _isGeneratingAi
                                  ? widget.appState.tr(
                                      'Building Your Study Drill...',
                                      'Inihahanda ang Drill...',
                                    )
                                  : widget.appState.tr(
                                      'Generate Study Drill',
                                      'Gumawa ng Study Drill',
                                    ),
                              icon: _isGeneratingAi
                                  ? Icons.hourglass_top_rounded
                                  : Icons.bolt_rounded,
                              onPressed:
                                  _isGeneratingAi ? null : _generateAiDrill,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: BloomSpacing.xl),

                      // 2. Minimalist Manual Study Options Below
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.appState.tr(
                                'Or study manually',
                                'O mag-aral nang manual',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.titleMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _openModuleReader(continueModule),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                            icon: Icon(
                              Icons.play_arrow_rounded,
                              size: 16,
                              color: cs.secondary,
                            ),
                            label: Text(
                              widget.appState.tr('Continue', 'Ipagpatuloy'),
                              style: BloomTypography.labelMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _ManualToolPill(
                              icon: Icons.style_rounded,
                              label: 'Flashcards ($totalFlashcards)',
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
                            const SizedBox(width: BloomSpacing.sm),
                            _ManualToolPill(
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
                            const SizedBox(width: BloomSpacing.sm),
                            _ManualToolPill(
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
                      ),
                      const SizedBox(height: BloomSpacing.md),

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

class _CompactOptionPill extends StatelessWidget {
  const _CompactOptionPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? cs.secondary : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelSm(
            color: selected ? cs.onSecondary : cs.onSurfaceVariant,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _ManualToolPill extends StatelessWidget {
  const _ManualToolPill({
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
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: cs.secondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: BloomTypography.labelMd(color: cs.secondary),
            ),
          ],
        ),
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
