import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Launcher tab for Practice Quizzes & Timed PRC Mock Examinations.
class QuizHubScreen extends StatelessWidget {
  const QuizHubScreen({
    super.key,
    required this.appState,
    required this.onStartDrill,
  });

  final BloomAppState appState;
  final void Function({
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    LptSubject? subject,
    bool isTimedExam,
  }) onStartDrill;

  @override
  Widget build(BuildContext context) {
    final dailyPool = appState.allQuestions.take(15).toList();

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
            Text('Practice & Mock Exams', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Choose a focused topic drill or simulate the timed PRC LET exam.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.xl),

            BloomCard(
              radius: BloomRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily ${dailyPool.length}-Item Drill',
                              style: BloomTypography.titleLg(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appState.level.weightSummary,
                              style: BloomTypography.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: BloomColors.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: const Icon(
                          Icons.bolt,
                          color: BloomColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Text(
                    appState.streakDays == 0
                        ? 'Complete your first drill today to start your study streak!'
                        : 'Keep your ${appState.streakDays}-day study streak blooming with a quick focused session.',
                    style: BloomTypography.bodyMd(),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: 'Start Daily Drill',
                    icon: Icons.play_arrow,
                    onPressed: () => onStartDrill(
                      title: 'Daily ${dailyPool.length}-Item Drill',
                      subtitle: appState.level.label,
                      questions: dailyPool,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text('Practice by Subject', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            ...appState.activeSubjects.map((subject) {
              final qs = appState.questionsForSubject(subject);
              final mastery = appState.masteryFor(subject);
              final weightPct =
                  (appState.level.weightFor(subject) * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                child: BloomCard(
                  onTap: () => onStartDrill(
                    title: '${subject.shortLabel} Practice Quiz',
                    subtitle: subject.shortLabel,
                    questions: qs,
                    subject: subject,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: BloomColors.primary,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: const Icon(
                          Icons.quiz_outlined,
                          color: BloomColors.onPrimary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.fullLabel,
                              style: BloomTypography.titleMd(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${qs.length} items • Weight $weightPct% • ${mastery == null ? 'Not started' : 'Mastery $mastery%'}',
                              style: BloomTypography.bodyMd()
                                  .copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: BloomColors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: BloomSpacing.lg),
            Text('Full Simulation', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            BloomCard(
              onTap: () => onStartDrill(
                title: 'Mock Examination',
                subtitle: 'Timed PRC LET Simulation',
                questions: appState.allQuestions,
                isTimedExam: true,
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: BloomColors.secondary,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: BloomColors.onSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Timed LPT Mock Examination',
                          style: BloomTypography.titleMd(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${appState.allQuestions.length} items • 75% benchmark • Max 2 retakes',
                          style: BloomTypography.bodyMd().copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: BloomColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
