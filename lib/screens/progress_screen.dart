import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 6 from Google Stitch: My Progress (PRC Weighted Rating + 50% Floor Rule)
class MyProgressScreen extends StatelessWidget {
  const MyProgressScreen({
    super.key,
    required this.appState,
    required this.onDrillWeakestTopic,
  });

  final BloomAppState appState;
  final ValueChanged<LptSubject> onDrillWeakestTopic;

  @override
  Widget build(BuildContext context) {
    final readiness = appState.overallReadiness;
    final avgMock = appState.avgMockScore;
    final weakest = appState.weakestSubject;
    final hasHistory = appState.drillsCompleted > 0;
    final belowFloor = appState.hasSubjectBelowFloor;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.pageMargin,
          BloomSpacing.lg,
          BloomSpacing.pageMargin,
          BloomSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloomTopHeader(
              streakDays: appState.streakDays,
              bestStreakDays: appState.bestStreakDays,
              studiedToday: appState.studiedToday,
              last7Days: appState.last7DaysActivity,
            ),
            const SizedBox(height: BloomSpacing.xl),
            Text('My Progress', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'PRC weighted readiness (${appState.level.weightSummary}).',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.xl),

            // Overall Readiness Card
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
                              'Overall Readiness',
                              style: BloomTypography.titleLg(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'PRC passing: ≥75% avg • ≥50% floor per area',
                              style: BloomTypography.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        hasHistory ? '$readiness%' : '--',
                        style: BloomTypography.metricLg(
                          color: hasHistory && readiness >= 75 && !belowFloor
                              ? BloomColors.success
                              : BloomColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(
                    value: hasHistory ? readiness / 100 : 0,
                    fillColor: hasHistory && readiness >= 75 && !belowFloor
                        ? BloomColors.success
                        : BloomColors.primary,
                  ),
                  if (belowFloor) ...[
                    const SizedBox(height: BloomSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(BloomSpacing.sm),
                      decoration: BoxDecoration(
                        color: BloomColors.errorContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.sm),
                      ),
                      child: Text(
                        '50% Floor Alert: One or more subjects are below 50%. Boost them to qualify under PRC rules.',
                        style: BloomTypography.labelMd(
                          color: BloomColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: BloomSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Drills completed',
                          value: '${appState.drillsCompleted}',
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: _StatTile(
                          label: 'Avg. drill score',
                          value: avgMock == null ? '--' : '$avgMock%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: hasHistory
                        ? 'Drill Weakest Topic (${weakest.shortLabel})'
                        : 'Start ${weakest.shortLabel} Diagnostic Drill',
                    icon: Icons.bolt,
                    onPressed: () => onDrillWeakestTopic(weakest),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text('Subject Mastery', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            BloomCard(
              child: Column(
                children: appState.activeSubjects.map((subject) {
                  final score = appState.masteryFor(subject);
                  final weightPct =
                      (appState.level.weightFor(subject) * 100).round();
                  final isLast = subject == appState.activeSubjects.last;

                  final Color barColor;
                  if (score == null) {
                    barColor = BloomColors.primary;
                  } else if (score < 50) {
                    barColor = BloomColors.error;
                  } else if (score >= 75) {
                    barColor = BloomColors.success;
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
                                '${subject.fullLabel} ($weightPct%)',
                                style: BloomTypography.titleMd(),
                              ),
                            ),
                            Text(
                              score == null ? '--' : '$score%',
                              style: BloomTypography.metricMd(
                                color: score != null && score < 50
                                    ? BloomColors.error
                                    : (score != null && score >= 75
                                        ? BloomColors.success
                                        : BloomColors.secondary),
                              ),
                            ),
                          ],
                        ),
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
            Text('Recent Sessions', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            if (appState.recentSessions.isEmpty)
              BloomCard(
                backgroundColor: BloomColors.surfaceContainerLow,
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: BloomColors.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: const Icon(
                        Icons.local_florist,
                        color: BloomColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Text(
                        'No drills completed yet. Finish your first drill to see your real score history here.',
                        style: BloomTypography.bodyMd(),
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
                                : (session.scorePercent < 50
                                    ? BloomColors.errorContainer
                                    : BloomColors.primaryContainer),
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                          ),
                          child: Icon(
                            session.scorePercent >= 75
                                ? Icons.check_circle_outline
                                : Icons.quiz_outlined,
                            size: 20,
                            color: session.scorePercent >= 75
                                ? BloomColors.onSuccessContainer
                                : (session.scorePercent < 50
                                    ? BloomColors.onErrorContainer
                                    : BloomColors.onPrimaryContainer),
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                style: BloomTypography.titleMd(),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                session.dateLabel,
                                style: BloomTypography.bodyMd()
                                    .copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${session.scorePercent}%',
                          style: BloomTypography.metricMd(
                            color: session.scorePercent >= 75
                                ? BloomColors.success
                                : (session.scorePercent < 50
                                    ? BloomColors.error
                                    : BloomColors.secondary),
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
    return Container(
      padding: const EdgeInsets.all(BloomSpacing.md),
      decoration: BoxDecoration(
        color: BloomColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: BloomTypography.labelSm()),
          const SizedBox(height: 4),
          Text(value, style: BloomTypography.metricMd()),
        ],
      ),
    );
  }
}
