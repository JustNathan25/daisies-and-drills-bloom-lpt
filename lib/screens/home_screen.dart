import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/lpt_study_algorithm.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Calm, action-first Home Dashboard answering:
/// 1. Where am I in my review?
/// 2. What should I study next?
/// 3. How can I start immediately?
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onOpenProfile,
    required this.onOpenModule,
    required this.onStartQuiz,
    required this.onResumeDraft,
    required this.onCreateAccountFromPreview,
  });

  final BloomAppState appState;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenProfile;
  final ValueChanged<StudyModule> onOpenModule;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  }) onStartQuiz;
  final VoidCallback onResumeDraft;
  final VoidCallback onCreateAccountFromPreview;

  void _runRecommendation(
    BuildContext context,
    StudyRecommendation rec,
  ) {
    switch (rec.type) {
      case RecommendationType.reviewMistakes:
        onStartQuiz(
          quizKey: 'review_mistakes',
          title: 'Review Missed Questions',
          subtitle: 'Targeted Mistake Practice',
          questions: appState.incorrectQuestions,
          mode: QuizMode.practice,
        );
      case RecommendationType.spacedRepetition:
        onStartQuiz(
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
        onStartQuiz(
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
        onStartQuiz(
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
    final days = appState.daysUntilExam;
    final accuracy = appState.averagePracticeAccuracy;

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: BloomSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lively Sunflower Hero Header
          BloomLivelyHeader(
            topPadding: BloomSpacing.md,
            bottomPadding: BloomSpacing.lg,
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
                const SizedBox(height: BloomSpacing.lg),
                Text(
                  appState.drillsCompleted == 0
                      ? appState.tr(
                          'Welcome, ${appState.learnerName}!',
                          'Maligayang pagdating, ${appState.learnerName}!',
                        )
                      : appState.tr(
                          'Welcome back, ${appState.learnerName}!',
                          'Magandang balik, ${appState.learnerName}!',
                        ),
                  style: BloomTypography.displayLgMobile(color: headerFg),
                ),
                const SizedBox(height: 4),
                Text(
                  days != null
                      ? '$days days to exam • ${appState.trackSummary}'
                      : appState.trackSummary,
                  style: BloomTypography.bodyMd(color: headerSubFg),
                ),
              ],
            ),
          ),

          // Main Dashboard Content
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
                  // Slim Messenger-style Offline Mode indicator (Home Dashboard only)
                  AnimatedSize(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: (appState.isOffline && !appState.isPreviewMode)
                        ? Padding(
                            padding:
                                const EdgeInsets.only(bottom: BloomSpacing.sm),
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
                                        'Offline mode • Naka-save sa device ang progreso',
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
                                        appState.tr('Retry', 'Subukan'),
                                        style: BloomTypography.labelSm(
                                          color: cs.secondary,
                                        ).copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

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
                              style:
                                  BloomTypography.labelLg(color: cs.secondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                  ],

                  // 1b. Daily Study Goal Progress Card (floating over hero edge)
                  _DailyGoalProgressCard(appState: appState),
                  const SizedBox(height: BloomSpacing.lg),

            // 2. "What should I study today?" Recommended Session Card
            Text(
              appState.tr(
                'What should I study today?',
                'Ano ang magandang aralin ngayon?',
              ),
              style: BloomTypography.labelLg(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: BloomSpacing.sm),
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
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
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
                        size: 18,
                        color: cs.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Text(
                    rec.title,
                    style: BloomTypography.headlineMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rec.reason,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: rec.actionLabel,
                    icon: Icons.play_arrow,
                    onPressed: () => _runRecommendation(context, rec),
                  ),
                ],
              ),
            ),

            // 3. Continue Reviewing (Progressive Disclosure — only when unfinished exists)
            if (draft != null) ...[
              const SizedBox(height: BloomSpacing.lg),
              BloomCard(
                onTap: onResumeDraft,
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: Icon(
                        Icons.play_circle_outline,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Continue Unfinished Quiz',
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          Text(
                            '${draft.title} • ${draft.answeredCount}/${draft.totalItems} answered',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ] else if (unfinishedMod != null) ...[
              const SizedBox(height: BloomSpacing.lg),
              BloomCard(
                onTap: () => onOpenModule(unfinishedMod),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: Icon(
                        Icons.menu_book_outlined,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Continue Reviewing',
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          Text(
                            '${unfinishedMod.title} • ${(unfinishedMod.progress * 100).round()}% read',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ],

            const SizedBox(height: BloomSpacing.xl),

            // 4. Simple Practice Performance Summary
            Row(
              children: [
                Expanded(
                  child: _CompactMetricCard(
                    label: 'Questions',
                    value: '${appState.drillsCompleted}',
                  ),
                ),
                const SizedBox(width: BloomSpacing.sm),
                Expanded(
                  child: _CompactMetricCard(
                    label: 'Accuracy',
                    value: accuracy == null ? '--' : '$accuracy%',
                  ),
                ),
                const SizedBox(width: BloomSpacing.sm),
                Expanded(
                  child: _CompactMetricCard(
                    label: 'Coverage',
                    value: '${appState.reviewCoveragePercent}%',
                  ),
                ),
              ],
            ),

            const SizedBox(height: BloomSpacing.xl),

            // 5. Small Quick Access Section
            Text(
              appState.tr('Quick Access', 'Mabilisang Access'),
              style: BloomTypography.titleLg(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),
            Row(
              children: [
                Expanded(
                  child: BloomCard(
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    onTap: () {
                      final missed = appState.incorrectQuestions;
                      if (missed.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'No missed questions yet — great start!',
                            ),
                          ),
                        );
                        return;
                      }
                      onStartQuiz(
                        quizKey: 'review_mistakes',
                        title: 'Review Missed Questions',
                        subtitle: 'Incorrect Answers',
                        questions: missed,
                        mode: QuizMode.practice,
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.history_edu,
                              size: 20,
                              color: cs.secondary,
                            ),
                            BloomNumericBadge(count: appState.incorrectCount),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Text(
                          'Missed Items',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: BloomSpacing.md),
                Expanded(
                  child: BloomCard(
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    onTap: () {
                      final saved = appState.bookmarkedQuestions;
                      if (saved.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Tap the bookmark icon during any quiz to save hard questions.',
                            ),
                          ),
                        );
                        return;
                      }
                      onStartQuiz(
                        quizKey: 'bookmarked_items',
                        title: 'Bookmarked Questions',
                        subtitle: 'Saved for Review',
                        questions: saved,
                        mode: QuizMode.practice,
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.bookmark_outline,
                              size: 20,
                              color: cs.secondary,
                            ),
                            BloomNumericBadge(count: appState.bookmarkedCount),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Text(
                          'Bookmarked',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: BloomSpacing.lg),

            // 6. Secondary Link to Detailed Progress
            Center(
              child: TextButton.icon(
                onPressed: () => onNavigateTab(3),
                icon: Icon(Icons.bar_chart, size: 18, color: cs.secondary),
                label: Text(
                  appState.tr(
                    'View Detailed Progress',
                    'Tingnan ang Detalyadong Progreso',
                  ),
                  style: BloomTypography.labelLg(color: cs.secondary),
                ),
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

class _CompactMetricCard extends StatelessWidget {
  const _CompactMetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BloomCard(
      padding: const EdgeInsets.symmetric(
        horizontal: BloomSpacing.md,
        vertical: BloomSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: BloomTypography.metricMd(color: cs.secondary),
          ),
        ],
      ),
    );
  }
}

class _DailyGoalProgressCard extends StatelessWidget {
  const _DailyGoalProgressCard({required this.appState});

  final BloomAppState appState;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final answered = appState.questionsAnsweredToday;
    final goal = appState.dailyQuestionGoal;
    final remaining = (goal - answered).clamp(0, goal);
    final goalMet = appState.isDailyGoalMet;

    return BloomCard(
      padding: const EdgeInsets.all(BloomSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                goalMet
                    ? Icons.check_circle_rounded
                    : Icons.track_changes_rounded,
                size: 18,
                color: goalMet ? BloomColors.success : cs.secondary,
              ),
              const SizedBox(width: BloomSpacing.xs),
              Expanded(
                child: Text(
                  appState.tr(
                    'Daily Study Goal',
                    'Target na Aral Ngayon',
                  ),
                  style: BloomTypography.titleMd(color: cs.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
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
          const SizedBox(height: BloomSpacing.sm),
          BloomProgressBar(
            value: appState.dailyGoalProgress,
            height: 8,
            fillColor: goalMet ? BloomColors.success : BloomColors.primary,
          ),
          const SizedBox(height: 6),
          Text(
            goalMet
                ? appState.tr(
                    'Daily goal reached — keep the momentum going!',
                    'Naabot na ang target ngayong araw — tuloy lang!',
                  )
                : appState.tr(
                    '$remaining more ${remaining == 1 ? 'question' : 'questions'} to hit your daily target.',
                    '$remaining pang tanong para maabot ang iyong target ngayon.',
                  ),
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                .copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
