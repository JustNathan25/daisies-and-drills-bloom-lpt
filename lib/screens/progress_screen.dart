import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Progress Tab — transparent, honest study performance analytics.
/// Uses clear labels (Practice Accuracy, Subject Performance, Questions Answered,
/// Review Coverage, Mock Exam Performance) and flags small samples (< 5 items).
class MyProgressScreen extends StatelessWidget {
  const MyProgressScreen({
    super.key,
    required this.appState,
    required this.onOpenProfile,
    required this.onDrillWeakestTopic,
  });

  final BloomAppState appState;
  final VoidCallback onOpenProfile;
  final ValueChanged<LptSubject> onDrillWeakestTopic;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successBarColor =
        isDark ? const Color(0xFF8BE24F) : BloomColors.success;
    final weightedPractice = appState.overallPracticePerformance;
    final mockPerf = appState.mockExamPerformance;
    final weakest = appState.weakestSubject;
    final hasHistory =
        appState.activeSubjects.any((s) => appState.attemptsFor(s) > 0);
    final belowFifty = appState.hasSubjectBelowFifty;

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
                  appState.tr('Progress', 'Progreso'),
                  style: BloomTypography.headlineLg(color: headerFg),
                ),
                const SizedBox(height: BloomSpacing.xs),
                Text(
                  'PRC-weighted practice performance (${appState.level.weightSummary}). Practice scores guide your review and are not an official PRC exam guarantee.',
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

            // Practice Accuracy Summary Card
            BloomCard(
              radius: BloomRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Practice Accuracy',
                              style: BloomTypography.titleLg(
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Weighted across your active subjects',
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        hasHistory ? '$weightedPractice%' : '--',
                        style: BloomTypography.metricLg(color: cs.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(
                    value: hasHistory ? weightedPractice / 100 : 0,
                    fillColor: hasHistory && weightedPractice >= 75 && !belowFifty
                        ? successBarColor
                        : BloomColors.primary,
                  ),
                  if (belowFifty) ...[
                    const SizedBox(height: BloomSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(BloomSpacing.sm),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.sm),
                      ),
                      child: Text(
                        'Needs Focus: At least one subject is below 50% practice accuracy. Strengthening weak areas keeps your review balanced.',
                        style: BloomTypography.labelMd(
                          color: cs.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: BloomSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Questions Answered',
                          value: '${appState.drillsCompleted}',
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Expanded(
                        child: _StatTile(
                          label: 'Review Coverage',
                          value: '${appState.reviewCoveragePercent}%',
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Expanded(
                        child: _StatTile(
                          label: 'Mock Exam Perf.',
                          value: mockPerf == null ? '--' : '$mockPerf%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: hasHistory
                        ? 'Practice ${weakest.shortLabel} (Needs Improvement)'
                        : 'Start ${weakest.shortLabel} Practice',
                    icon: Icons.bolt,
                    onPressed: () => onDrillWeakestTopic(weakest),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text(
              'Subject Performance',
              style: BloomTypography.headlineMd(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),

            BloomCard(
              child: Column(
                children: appState.activeSubjects.map((subject) {
                  final score = appState.masteryFor(subject);
                  final attempts = appState.attemptsFor(subject);
                  final reliable = appState.hasReliableSample(subject);
                  final weightPct =
                      (appState.level.weightFor(subject) * 100).round();
                  final isLast = subject == appState.activeSubjects.last;

                  final label = subject == LptSubject.specialization
                      ? 'Major: ${appState.major} ($weightPct%)'
                      : '${subject.fullLabel} ($weightPct%)';

                  final Color barColor;
                  if (score == null || !reliable) {
                    barColor = BloomColors.primary;
                  } else if (score < 50) {
                    barColor = cs.error;
                  } else if (score >= 75) {
                    barColor = successBarColor;
                  } else {
                    barColor = BloomColors.primary;
                  }

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: isLast ? 0 : BloomSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: BloomTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              score == null
                                  ? '--'
                                  : (reliable
                                      ? '$score%'
                                      : '$score% ($attempts/5 items)'),
                              style: BloomTypography.metricMd(
                                color: !reliable
                                    ? cs.onSurfaceVariant
                                    : (score != null && score < 50
                                        ? cs.error
                                        : cs.secondary),
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                        if (score != null && !reliable) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Answer at least 5 items for a reliable mastery estimate.',
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: BloomSpacing.sm),
                        BloomProgressBar(
                          value: score == null ? 0 : score / 100,
                          height: 8,
                          fillColor: barColor,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text(
              'Recent Sessions',
              style: BloomTypography.headlineMd(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),

            if (appState.recentSessions.isEmpty)
              BloomCard(
                backgroundColor: cs.surfaceContainerLow,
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
                        Icons.local_florist,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Text(
                        'No sessions completed yet. Finish your first practice drill to see your real score history here.',
                        style: BloomTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...appState.recentSessions.map(
                (session) => Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                  child: BloomCard(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: session.scorePercent >= 75
                                ? BloomColors.successContainer
                                : cs.primaryContainer,
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                          ),
                          child: Icon(
                            session.mode == QuizMode.mockExam
                                ? Icons.assignment_outlined
                                : Icons.quiz_outlined,
                            size: 20,
                            color: session.scorePercent >= 75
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
                                session.title,
                                style: BloomTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session.mode.label} • ${session.dateLabel}',
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ).copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${session.scorePercent}%',
                          style: BloomTypography.metricMd(color: cs.secondary),
                        ),
                      ],
                    ),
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
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(BloomSpacing.sm),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
