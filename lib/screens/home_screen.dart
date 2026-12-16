import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/lpt_study_algorithm.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Clean Pro Home Dashboard matching Google Stitch "Home Dashboard (Clean Pro)":
/// 1. Refined Sunflower Header with brand lockup, streak pill, profile avatar & greeting
/// 2. Unified Daily Study Goal & 3-Column Metrics Card (Questions, Accuracy, Coverage)
/// 3. Up Next section (Recommended Action Card + Continue Reviewing compact row)
/// 4. Quick Access 2×2 Grid (Study Library, Practice Quiz, Mock Exam, My Progress)
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onOpenProfile,
    this.onOpenProgress,
    required this.onOpenModule,
    required this.onStartQuiz,
    this.onOpenPracticeMode,
    required this.onResumeDraft,
    required this.onCreateAccountFromPreview,
    this.dailyGoalTourKey,
    this.upNextTourKey,
  });

  final BloomAppState appState;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenProfile;
  final VoidCallback? onOpenProgress;
  final ValueChanged<StudyModule> onOpenModule;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  }) onStartQuiz;
  final ValueChanged<QuizMode>? onOpenPracticeMode;
  final VoidCallback onResumeDraft;
  final VoidCallback onCreateAccountFromPreview;
  final GlobalKey? dailyGoalTourKey;
  final GlobalKey? upNextTourKey;

  void _startGuardedQuiz(
    BuildContext context, {
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  }) {
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              appState.tr(
                'No questions are available for this topic yet. Try another subject in Practice.',
                'Wala pang available na tanong sa paksang ito. Subukan ang ibang paksa sa Practice.',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    onStartQuiz(
      quizKey: quizKey,
      title: title,
      subtitle: subtitle,
      questions: questions,
      mode: mode,
      subject: subject,
    );
  }

  void _runRecommendation(
    BuildContext context,
    StudyRecommendation rec,
  ) {
    switch (rec.type) {
      case RecommendationType.reviewMistakes:
        _startGuardedQuiz(
          context,
          quizKey: 'review_mistakes',
          title: 'Review Missed Questions',
          subtitle: 'Targeted Mistake Practice',
          questions: appState.incorrectQuestions,
          mode: QuizMode.practice,
        );
      case RecommendationType.spacedRepetition:
        _startGuardedQuiz(
          context,
          quizKey: 'spaced_review',
          title: 'Spaced Review',
          subtitle: 'Due Today',
          questions: appState.dueForSpacedReview,
          mode: QuizMode.practice,
        );
      case RecommendationType.unfinishedModule:
        final targetMod =
            appState.moduleById(rec.moduleId) ?? appState.unfinishedModule;
        if (targetMod != null) {
          onOpenModule(targetMod);
        } else {
          onNavigateTab(1);
        }
      case RecommendationType.neglectedSubject:
        final subj = rec.subject ?? LptSubject.profEd;
        final count = appState.recommendedDrillCount;
        final mode = appState.studyStyle == 'timed' ||
                appState.studyPhase == ExamStudyPhase.reinforcement ||
                appState.studyPhase == ExamStudyPhase.finalCrunch
            ? QuizMode.timedDrill
            : QuizMode.practice;
        _startGuardedQuiz(
          context,
          quizKey: 'subject_${subj.name}',
          title: '${subj.shortLabel} Focus Practice',
          subtitle: '${subj.fullLabel} • ${appState.studyPhase.label}',
          questions: appState.buildAdaptiveDrill(subject: subj, count: count),
          mode: mode,
          subject: subj,
        );
      case RecommendationType.quickStarter:
        final count = appState.recommendedDrillCount;
        final subj = rec.subject;
        final mode = appState.studyStyle == 'timed'
            ? QuizMode.timedDrill
            : QuizMode.practice;
        final qs = appState.buildAdaptiveDrill(subject: subj, count: count);
        _startGuardedQuiz(
          context,
          quizKey: 'starter_${subj?.name ?? 'mix'}_$count',
          title: rec.title,
          subtitle: subj?.fullLabel ?? appState.level.label,
          questions: qs,
          mode: mode,
          subject: subj,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rec = appState.dailyRecommendation;
    final draft = appState.inProgressDraft;
    final unfinishedMod = appState.unfinishedModule;
    final fallbackMod =
        appState.modules.isNotEmpty ? appState.modules.first : null;
    final continueMod = unfinishedMod ?? fallbackMod;
    final days = appState.daysUntilExam;
    final accuracy = appState.averagePracticeAccuracy;

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return RefreshIndicator(
      color: BloomColors.secondary,
      backgroundColor: BloomColors.primary,
      onRefresh: appState.pullToRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: BloomSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Refined Sunflower Header + Overlapping Unified Daily Goal & Stats Card
          Stack(
            children: [
              // Curved Sunflower backdrop extending cleanly behind the top half of the card
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 84,
                child: _CleanProHeaderBackdrop(),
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
                            onOpenProfile: onOpenProfile,
                          ),
                          const SizedBox(height: BloomSpacing.md),
                          Text(
                            appState.drillsCompleted == 0
                                ? appState.tr(
                                    'Welcome, ${appState.learnerName}',
                                    'Maligayang pagdating, ${appState.learnerName}',
                                  )
                                : appState.tr(
                                    'Welcome back, ${appState.learnerName}',
                                    'Maligayang pagbabalik, ${appState.learnerName}',
                                  ),
                            style: BloomTypography.headlineLg(color: headerFg),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            days != null
                                ? '$days days to exam • ${appState.trackSummary}'
                                : appState.trackSummary,
                            style: BloomTypography.labelMd(color: headerSubFg),
                          ),
                          const SizedBox(height: BloomSpacing.lg),
                          // Unified Daily Study Goal & 3-Column Metrics Card
                          KeyedSubtree(
                            key: dailyGoalTourKey,
                            child: _UnifiedGoalAndStatsCard(
                              appState: appState,
                              accuracy: accuracy,
                              onTapMetrics: () => onOpenProgress != null
                                  ? onOpenProgress!()
                                  : onNavigateTab(2),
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

          // Main Dashboard Body
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.pageMargin,
                  BloomSpacing.lg,
                  BloomSpacing.pageMargin,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Slim Offline Mode indicator (only visible when offline)
                    AnimatedSize(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: (appState.isOffline && !appState.isPreviewMode)
                          ? Padding(
                              padding: const EdgeInsets.only(
                                bottom: BloomSpacing.md,
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.md),
                                  border: Border.all(
                                    color: cs.outlineVariant
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.cloud_off_rounded,
                                      size: 15,
                                      color: cs.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        appState.tr(
                                          'Offline mode • Progress saves locally',
                                          'Offline mode • Naka-save sa device ang iyong progreso',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.full,
                                      ),
                                      onTap: () => appState.checkConnectivity(),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        child: Text(
                                          appState.tr('Retry', 'Subukan muli'),
                                          style: BloomTypography.labelSm(
                                            color: cs.secondary,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    if (appState.pathwayNeedsClarification) ...[
                      BloomCard(
                        onTap: onOpenProfile,
                        padding: const EdgeInsets.all(BloomSpacing.md),
                        backgroundColor: cs.primaryContainer,
                        borderColor: BloomColors.primary,
                        child: Row(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 19,
                              color: cs.onPrimaryContainer,
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: Text(
                                appState.tr(
                                  'Confirm your LET degree & specialization in Profile → Settings when ready.',
                                  'Kumpirmahin ang iyong kurso at espesyalisasyon sa Profile → Settings kapag handa na.',
                                ),
                                style: BloomTypography.labelMd(
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: cs.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                    ],

                    if (appState.isPreviewMode) ...[
                      BloomCard(
                        padding: const EdgeInsets.all(BloomSpacing.md),
                        backgroundColor: cs.primaryContainer,
                        borderColor: BloomColors.primary,
                        child: Row(
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 18,
                              color: cs.onPrimaryContainer,
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: Text(
                                'Sample Preview — Create an account to unlock all reviewers, mock exams & cloud sync.',
                                style: BloomTypography.labelMd(
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: onCreateAccountFromPreview,
                              child: Text(
                                'Sign Up',
                                style: BloomTypography.labelLg(
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                    ],

                    // 2. GUIDED DAY-1 STARTER CHECKLIST (For new users until done or skipped)
                    if (appState.showStarterChecklist) ...[
                      _DayOneStarterSection(
                        appState: appState,
                        firstModule: continueMod,
                        onOpenFirstLesson: () {
                          if (continueMod != null) {
                            onOpenModule(continueMod);
                          } else {
                            onNavigateTab(1);
                          }
                        },
                        onStartWarmupDrill: () {
                          final qs = appState.buildAdaptiveDrill(count: 5);
                          _startGuardedQuiz(
                            context,
                            quizKey: 'day1_warmup_5',
                            title: appState.tr(
                              'Day 1 Warm-Up Drill',
                              'Day 1 Warm-Up Drill',
                            ),
                            subtitle: appState.trackSummary,
                            questions: qs,
                            mode: QuizMode.practice,
                          );
                        },
                        onSkipChecklist: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          appState.skipStarterChecklist();
                        },
                      ),
                    ] else ...[
                      // 2. Up Next: Today's Single Focused Study Action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              appState.tr('Today’s Focus', 'Pokus Ngayon'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.headlineMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Flexible(
                            child: Text(
                              appState.tr(
                                'Recommended next step',
                                'Inirerekomendang hakbang',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      KeyedSubtree(
                        key: upNextTourKey,
                        child: BloomCard(
                          radius: BloomRadius.xl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                        'Recommended • ~${rec.estimatedMinutes} min',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.labelMd(
                                          color: cs.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: BloomSpacing.xs),
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 19,
                                    color: cs.secondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: BloomSpacing.md),
                              Text(
                                rec.title,
                                style: BloomTypography.headlineMd(
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rec.reason,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: BloomSpacing.lg),
                              BloomPrimaryButton(
                                label: rec.actionLabel,
                                icon: Icons.play_arrow_rounded,
                                onPressed: () =>
                                    _runRecommendation(context, rec),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Continue Reviewing Compact Row
                      if (draft != null) ...[
                        const SizedBox(height: BloomSpacing.md),
                        BloomCard(
                          onTap: onResumeDraft,
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.md),
                                ),
                                child: Icon(
                                  Icons.play_circle_filled_rounded,
                                  color: cs.secondary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appState.tr(
                                        'Continue Unfinished Quiz',
                                        'Ituloy ang Pagsusulit',
                                      ),
                                      style: BloomTypography.titleMd(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${draft.title} • ${draft.answeredCount}/${draft.totalItems} answered',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: cs.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ] else if (continueMod != null) ...[
                        const SizedBox(height: BloomSpacing.md),
                        BloomCard(
                          onTap: () => onOpenModule(continueMod),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.md),
                                ),
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: cs.secondary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      continueMod.progress > 0
                                          ? appState.tr(
                                              'Continue Lesson',
                                              'Ituloy ang Aralin',
                                            )
                                          : appState.tr(
                                              'Start Your Next Lesson',
                                              'Simulan ang Susunod na Aralin',
                                            ),
                                      style: BloomTypography.titleMd(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      continueMod.progress > 0
                                          ? '${continueMod.title} • ${(continueMod.progress * 100).round()}%'
                                          : '${continueMod.title} • ${continueMod.lessonMetaLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: cs.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: BloomSpacing.xl),

                      // 3. Clean 2-Card Study Shortcuts (No duplicate bottom-nav clutter!)
                      Text(
                        appState.tr('Quick Shortcuts', 'Mabilis na Aksyon'),
                        style: BloomTypography.headlineMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _QuickAccessCard(
                                icon: Icons.assignment_outlined,
                                title: appState.tr('Mock Exam', 'Mock Exam'),
                                subtitle: appState.tr(
                                  'PRC timed simulation',
                                  'Timed na pagsusulit',
                                ),
                                highlightIcon: true,
                                onTap: () => onOpenPracticeMode != null
                                    ? onOpenPracticeMode!(QuizMode.mockExam)
                                    : onNavigateTab(3),
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.md),
                            Expanded(
                              child: _QuickAccessCard(
                                icon: Icons.history_edu_outlined,
                                title: appState.tr(
                                  'Review Mistakes',
                                  'Balikan ang Mali',
                                ),
                                subtitle: appState.incorrectQuestions.isNotEmpty
                                    ? '${appState.incorrectQuestions.length} saved items'
                                    : appState.tr(
                                        'Zero mistakes yet',
                                        'Wala pang mali',
                                      ),
                                onTap: () {
                                  if (appState.incorrectQuestions.isNotEmpty) {
                                    _startGuardedQuiz(
                                      context,
                                      quizKey: 'review_mistakes',
                                      title: 'Review Missed Questions',
                                      subtitle: 'Targeted Mistake Practice',
                                      questions: appState.incorrectQuestions,
                                      mode: QuizMode.practice,
                                    );
                                  } else {
                                    onNavigateTab(3);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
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

/// Guided Day-1 Starter Checklist for brand-new users:
/// Keeps Home calm and focused on 2 high-value steps while letting users
/// skip and unlock all features anytime in 1 tap.
class _DayOneStarterSection extends StatelessWidget {
  const _DayOneStarterSection({
    required this.appState,
    required this.firstModule,
    required this.onOpenFirstLesson,
    required this.onStartWarmupDrill,
    required this.onSkipChecklist,
  });

  final BloomAppState appState;
  final StudyModule? firstModule;
  final VoidCallback onOpenFirstLesson;
  final VoidCallback onStartWarmupDrill;
  final VoidCallback onSkipChecklist;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final step1Done = appState.hasOpenedAnyLesson;
    final step2Done = appState.hasCompletedStarterDrill;
    final doneCount = (step1Done ? 1 : 0) + (step2Done ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                appState.tr('Start Here', 'Magsimula Dito'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BloomTypography.headlineMd(color: cs.secondary),
              ),
            ),
            const SizedBox(width: BloomSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Text(
                '$doneCount / 2 ${appState.tr('done', 'tapos')}',
                style: BloomTypography.labelMd(color: cs.onPrimaryContainer),
              ),
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.sm),
        BloomCard(
          radius: BloomRadius.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appState.tr(
                  'Day 1 Starter Checklist',
                  'Day 1 Starter Checklist',
                ),
                style: BloomTypography.titleLg(color: cs.secondary),
              ),
              const SizedBox(height: 4),
              Text(
                appState.tr(
                  'Complete these 2 quick steps to unlock Mock Exams, Bloom Community, and full Progress analytics—or skip anytime.',
                  'Tapusin ang 2 mabilis na hakbang upang ma-unlock ang lahat ng features—o i-skip anumang oras.',
                ),
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: BloomSpacing.md),
              BloomProgressBar(value: doneCount / 2),
              const SizedBox(height: BloomSpacing.md),

              // Step 1: Open 1 Active Lesson
              _StarterChecklistRow(
                stepNumber: 1,
                done: step1Done,
                title: appState.tr(
                  'Read 1 Active Lesson',
                  'Magbasa ng 1 Active Lesson',
                ),
                subtitle: firstModule != null
                    ? '${firstModule!.title} (${firstModule!.lessonMetaLabel})'
                    : appState.tr(
                        'Try flashcards & quick checks',
                        'Subukan ang flashcards at quick checks',
                      ),
                actionLabel: step1Done
                    ? appState.tr('Done', 'Tapos')
                    : appState.tr('Open', 'Buksan'),
                onTap: onOpenFirstLesson,
              ),
              const SizedBox(height: BloomSpacing.sm),

              // Step 2: Finish 5-Item Warm-Up Drill
              _StarterChecklistRow(
                stepNumber: 2,
                done: step2Done,
                title: appState.tr(
                  'Finish a 5-Item Warm-Up Drill',
                  'Tapusin ang 5-Item Warm-Up Drill',
                ),
                subtitle: appState.tr(
                  'Instant rationales • Lights up your Day 1 streak',
                  'May paliwanag agad • Sisimulan ang iyong streak',
                ),
                actionLabel: step2Done
                    ? appState.tr('Done', 'Tapos')
                    : appState.tr('Start', 'Simulan'),
                onTap: onStartWarmupDrill,
              ),

              const SizedBox(height: BloomSpacing.md),
              Center(
                child: TextButton(
                  onPressed: onSkipChecklist,
                  child: Text(
                    appState.tr(
                      'Skip checklist & unlock everything',
                      'I-skip ang checklist at i-unlock lahat',
                    ),
                    style: BloomTypography.labelMd(color: cs.onSurfaceVariant)
                        .copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: BloomSpacing.lg),

        // Soft-Locked Preview Card
        BloomCard(
          backgroundColor: cs.surfaceContainerLow,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: BloomSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.tr(
                        'More Study Tools Locked',
                        'Naka-lock ang Ibang Tools',
                      ),
                      style: BloomTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appState.tr(
                        'Mock Exams, Bloom Community & Analytics unlock right after your 2 steps.',
                        'Ma-uunlock ang Mock Exams, Community at Analytics pagkatapos ng 2 hakbang.',
                      ),
                      style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                          .copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BloomSpacing.xs),
              TextButton(
                onPressed: onSkipChecklist,
                child: Text(
                  appState.tr('Unlock', 'I-unlock'),
                  style: BloomTypography.labelMd(color: cs.secondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StarterChecklistRow extends StatelessWidget {
  const _StarterChecklistRow({
    required this.stepNumber,
    required this.done,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final int stepNumber;
  final bool done;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(BloomRadius.md),
      child: Container(
        padding: const EdgeInsets.all(BloomSpacing.md),
        decoration: BoxDecoration(
          color: done
              ? BloomColors.successContainer.withValues(alpha: 0.55)
              : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(BloomRadius.md),
          border: Border.all(
            color: done
                ? BloomColors.success.withValues(alpha: 0.45)
                : cs.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? BloomColors.success : BloomColors.primary,
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                  : Text(
                      '$stepNumber',
                      style: BloomTypography.labelMd(
                        color: BloomColors.onPrimary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
            ),
            const SizedBox(width: BloomSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BloomTypography.titleMd(
                      color: done ? BloomColors.onSuccessContainer : cs.secondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.bodyMd(
                      color: cs.onSurfaceVariant,
                    ).copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: done ? BloomColors.successContainer : cs.secondary,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Text(
                actionLabel,
                style: BloomTypography.labelSm(
                  color: done ? BloomColors.onSuccessContainer : cs.onSecondary,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Refined curved sunflower header backdrop used behind the Home hero & unified card.
class _CleanProHeaderBackdrop extends StatelessWidget {
  const _CleanProHeaderBackdrop();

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
              top: 48,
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

/// Unified Daily Study Goal & 3-Column Metrics Strip card from Clean Pro Stitch design.
class _UnifiedGoalAndStatsCard extends StatelessWidget {
  const _UnifiedGoalAndStatsCard({
    required this.appState,
    required this.accuracy,
    required this.onTapMetrics,
  });

  final BloomAppState appState;
  final int? accuracy;
  final VoidCallback onTapMetrics;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final answered = appState.questionsAnsweredToday;
    final goal = appState.dailyQuestionGoal;
    final remaining = (goal - answered).clamp(0, goal);
    final goalMet = appState.isDailyGoalMet;
    final progress = appState.dailyGoalProgress;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: BloomColors.secondary.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.all(BloomSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Target icon + Daily Study Goal + X / Y pill
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: goalMet
                      ? BloomColors.successContainer
                      : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                alignment: Alignment.center,
                child: Icon(
                  goalMet
                      ? Icons.check_circle_rounded
                      : Icons.track_changes_rounded,
                  size: 18,
                  color: goalMet
                      ? BloomColors.onSuccessContainer
                      : cs.secondary,
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Expanded(
                child: Text(
                  appState.tr('Daily Study Goal', 'Target sa Pag-aaral Ngayon'),
                  style: BloomTypography.titleMd(color: cs.secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: goalMet
                      ? BloomColors.successContainer
                      : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                ),
                child: Text(
                  '$answered / $goal',
                  style: BloomTypography.metricMd(
                    color: goalMet
                        ? BloomColors.onSuccessContainer
                        : cs.onPrimaryContainer,
                  ).copyWith(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: BloomSpacing.md),
          // Progress bar with subtle minimum pill indicator when 0%
          BloomProgressBar(
            value: progress == 0 ? 0.025 : progress,
            height: 10,
            fillColor: goalMet ? BloomColors.success : BloomColors.primary,
          ),
          const SizedBox(height: 6),
          Text(
            goalMet
                ? appState.tr(
                    'Daily goal reached — keep the momentum going!',
                    'Naabot mo na ang target ngayong araw — ipagpatuloy lang!',
                  )
                : appState.tr(
                    '$remaining more ${remaining == 1 ? 'question' : 'questions'} to hit your daily target.',
                    '$remaining tanong na lang para maabot ang target mo ngayon.',
                  ),
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.md),
          // Integrated 3-Column Metrics Strip (Questions | Accuracy | Coverage)
          InkWell(
            borderRadius: BorderRadius.circular(BloomRadius.md),
            onTap: onTapMetrics,
            child: Container(
              padding: const EdgeInsets.only(top: BloomSpacing.sm),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: cs.outlineVariant),
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _MetricColumn(
                        value: '${appState.drillsCompleted}',
                        label: appState.tr('Questions', 'Mga Tanong'),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: cs.outlineVariant,
                    ),
                    Expanded(
                      child: _MetricColumn(
                        value: accuracy == null ? '--' : '$accuracy%',
                        label: appState.tr('Accuracy', 'Katumpakan'),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: cs.outlineVariant,
                    ),
                    Expanded(
                      child: _MetricColumn(
                        value: '${appState.reviewCoveragePercent}%',
                        label: appState.tr('Coverage', 'Saklaw'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: BloomTypography.metricMd(color: cs.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlightIcon = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlightIcon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BloomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(BloomSpacing.lg),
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
                  color: highlightIcon
                      ? BloomColors.primary
                      : cs.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 19,
                  color: highlightIcon ? BloomColors.onPrimary : cs.secondary,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: BloomSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: BloomTypography.titleMd(color: cs.secondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
