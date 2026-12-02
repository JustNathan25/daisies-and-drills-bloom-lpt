import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 6 from Google Stitch: My Progress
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
    final weakest = appState.weakestSubject;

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
            BloomTopHeader(streakDays: appState.streakDays),
            const SizedBox(height: BloomSpacing.xl),
            Text('My Progress', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Track your LPT readiness across subjects and recent drills.',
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Overall Readiness',
                            style: BloomTypography.titleLg(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Target passing score: 75%',
                            style: BloomTypography.bodyMd(),
                          ),
                        ],
                      ),
                      Text(
                        '$readiness%',
                        style: BloomTypography.metricLg(
                          color: readiness >= 75
                              ? BloomColors.success
                              : BloomColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(
                    value: readiness / 100,
                    fillColor: readiness >= 75
                        ? BloomColors.success
                        : BloomColors.primary,
                  ),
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
                          label: 'Avg. mock score',
                          value: '${appState.avgMockScore}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: 'Drill Weakest Topic (${weakest.shortLabel})',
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
                children: LptSubject.values.map((subject) {
                  final score = appState.masteryFor(subject);
                  final isLast = subject == LptSubject.values.last;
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
                                subject.fullLabel,
                                style: BloomTypography.titleMd(),
                              ),
                            ),
                            Text(
                              '$score%',
                              style: BloomTypography.metricMd(
                                color: score >= 75
                                    ? BloomColors.success
                                    : BloomColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        BloomProgressBar(
                          value: score / 100,
                          height: 8,
                          fillColor: score >= 75
                              ? BloomColors.success
                              : BloomColors.primary,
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
                              : BloomColors.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: Icon(
                          session.scorePercent >= 75
                              ? Icons.check_circle_outline
                              : Icons.quiz_outlined,
                          size: 20,
                          color: session.scorePercent >= 75
                              ? BloomColors.onSuccessContainer
                              : BloomColors.onPrimaryContainer,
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
                              : BloomColors.secondary,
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
