import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 2 from Google Stitch: Home Dashboard
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onStartDrill,
  });

  final BloomAppState appState;
  final ValueChanged<int> onNavigateTab;
  final void Function({
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    LptSubject? subject,
    bool isTimedExam,
  }) onStartDrill;

  @override
  Widget build(BuildContext context) {
    final readiness = appState.overallReadiness;
    final drillRatio =
        (appState.drillsCompleted / appState.weeklyDrillGoal).clamp(0.0, 1.0);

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
            Text(
              'Welcome back, future teacher!',
              style: BloomTypography.displayLgMobile(
                color: BloomColors.secondary,
              ),
            ),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              '${appState.daysUntilExam} days until your LPT exam — keep blooming one drill at a time.',
              style: BloomTypography.bodyMd(
                color: BloomColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: BloomSpacing.xl),

            // Study Progress Card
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
                            'Study Progress',
                            style: BloomTypography.titleLg(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ProfEd & GenEd Readiness',
                            style: BloomTypography.bodyMd(),
                          ),
                        ],
                      ),
                      Text(
                        '$readiness%',
                        style: BloomTypography.metricLg(
                          color: BloomColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(value: drillRatio),
                  const SizedBox(height: BloomSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStatBox(
                          label: 'Drills completed',
                          value:
                              '${appState.drillsCompleted} / ${appState.weeklyDrillGoal}',
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: _MiniStatBox(
                          label: 'Avg. mock score',
                          value: '${appState.avgMockScore}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: 'Start Daily 15-Item Drill',
                    icon: Icons.play_arrow,
                    onPressed: () => onStartDrill(
                      title: 'Daily 15-Item Drill',
                      subtitle: 'ProfEd & GenEd Mixed',
                      questions: appState.allQuestions,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text('Study Hub', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            // 2x2 Study Hub Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: BloomSpacing.md,
              mainAxisSpacing: BloomSpacing.md,
              childAspectRatio: 1.18,
              children: [
                _HubTile(
                  icon: Icons.menu_book,
                  title: 'Study Materials',
                  subtitle: '${appState.modules.length} review notes',
                  highlighted: false,
                  onTap: () => onNavigateTab(1),
                ),
                _HubTile(
                  icon: Icons.quiz,
                  title: 'Practice Quiz',
                  subtitle: 'Topic drills',
                  highlighted: true,
                  onTap: () => onNavigateTab(2),
                ),
                _HubTile(
                  icon: Icons.assignment,
                  title: 'Mock Examination',
                  subtitle: 'Timed 150-item',
                  highlighted: false,
                  onTap: () => onStartDrill(
                    title: 'Mock Examination',
                    subtitle: 'Timed 150-Item LPT Simulation',
                    questions: appState.allQuestions,
                    isTimedExam: true,
                  ),
                ),
                _HubTile(
                  icon: Icons.trending_up,
                  title: 'My Progress',
                  subtitle: 'Subject mastery',
                  highlighted: false,
                  onTap: () => onNavigateTab(3),
                ),
              ],
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text('Quick Review', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            // Quick Review Rows
            _QuickReviewRow(
              icon: Icons.history_edu,
              title: 'Review Incorrect Answers',
              subtitle: 'Revisit missed drills',
              count: appState.incorrectCount,
              onTap: () {
                final missed = appState.incorrectQuestions;
                if (missed.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No missed items left! Great mastery, future teacher.',
                      ),
                    ),
                  );
                  return;
                }
                onStartDrill(
                  title: 'Incorrect Answers Drill',
                  subtitle: 'Missed Items Review',
                  questions: missed,
                );
              },
            ),
            const SizedBox(height: BloomSpacing.md),
            _QuickReviewRow(
              icon: Icons.bookmark,
              title: 'Bookmarked Questions',
              subtitle: 'Saved high-yield items',
              count: appState.bookmarkedCount,
              onTap: () {
                final saved = appState.bookmarkedQuestions;
                if (saved.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No bookmarked questions yet. Tap the bookmark icon during any drill.',
                      ),
                    ),
                  );
                  return;
                }
                onStartDrill(
                  title: 'Bookmarked Questions',
                  subtitle: 'Saved High-Yield Items',
                  questions: saved,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatBox extends StatelessWidget {
  const _MiniStatBox({required this.label, required this.value});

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

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.highlighted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BloomCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: highlighted
                      ? BloomColors.primary
                      : BloomColors.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: highlighted
                      ? BloomColors.onPrimary
                      : BloomColors.onPrimaryContainer,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: BloomColors.onSurfaceVariant,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: BloomTypography.titleMd(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: BloomTypography.bodyMd().copyWith(fontSize: 13),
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

class _QuickReviewRow extends StatelessWidget {
  const _QuickReviewRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BloomCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: BloomColors.primaryContainer,
              borderRadius: BorderRadius.circular(BloomRadius.md),
            ),
            child: Icon(
              icon,
              size: 20,
              color: BloomColors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: BloomSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: BloomTypography.titleMd()),
                const SizedBox(height: 2),
                Text(subtitle, style: BloomTypography.bodyMd()),
              ],
            ),
          ),
          BloomNumericBadge(count: count),
          const SizedBox(width: BloomSpacing.sm),
          const Icon(
            Icons.chevron_right,
            size: 20,
            color: BloomColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
