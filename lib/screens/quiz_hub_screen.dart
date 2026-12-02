import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Launcher tab for Practice Quizzes & Timed PRC Mock Examinations.
class QuizHubScreen extends StatefulWidget {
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
  State<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends State<QuizHubScreen> {
  int _selectedItemCount = 10; // 5, 10, 15, or 0 (All)

  List<LptQuestion> _pickQuestions(List<LptQuestion> source, {bool shuffle = true}) {
    final copy = List<LptQuestion>.from(source);
    if (shuffle && copy.length > 1) {
      copy.shuffle(Random());
    }
    if (_selectedItemCount == 0 || copy.length <= _selectedItemCount) {
      return copy;
    }
    return copy.take(_selectedItemCount).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final dailyPool = _pickQuestions(appState.allQuestions, shuffle: false);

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
            Text('Practice & Mock Exams', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Pick your drill length, practice with instant rationales, or take a timed mock exam.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.lg),

            // Drill length selector chips
            Row(
              children: [
                Text('Drill length:', style: BloomTypography.labelMd()),
                const SizedBox(width: BloomSpacing.sm),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final count in [5, 10, 15, 0])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                              onTap: () =>
                                  setState(() => _selectedItemCount = count),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedItemCount == count
                                      ? BloomColors.secondary
                                      : BloomColors.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                  border: Border.all(
                                    color: _selectedItemCount == count
                                        ? BloomColors.secondary
                                        : BloomColors.outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  count == 0 ? 'All' : '$count items',
                                  style: BloomTypography.labelMd(
                                    color: _selectedItemCount == count
                                        ? BloomColors.onSecondary
                                        : BloomColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: BloomSpacing.lg),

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
                    onPressed: () {
                      final picked = _pickQuestions(appState.allQuestions);
                      widget.onStartDrill(
                        title: 'Daily ${picked.length}-Item Drill',
                        subtitle: appState.level.label,
                        questions: picked,
                      );
                    },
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
              final displayTitle = subject == LptSubject.specialization
                  ? 'Major: ${appState.major}'
                  : subject.fullLabel;
              return Padding(
                padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                child: BloomCard(
                  onTap: () => widget.onStartDrill(
                    title: '$displayTitle Quiz',
                    subtitle: subject.shortLabel,
                    questions: _pickQuestions(qs, shuffle: false),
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
                              displayTitle,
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
            Text(
              'Drill by PRC Subject Area (TOS)',
              style: BloomTypography.headlineMd(),
            ),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Focus on specific ProfEd clusters, GenEd subjects, or your Secondary major.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.md),

            Wrap(
              spacing: BloomSpacing.sm,
              runSpacing: BloomSpacing.sm,
              children: appState.subCategoriesFor(null).map((subCat) {
                final topicQs = appState.questionsForSubCategory(subCat);
                return InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  onTap: () => widget.onStartDrill(
                    title: '$subCat Drill',
                    subtitle: 'PRC TOS Competency Focus',
                    questions: topicQs,
                    subject: topicQs.first.subject,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: BloomColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                      border: Border.all(color: BloomColors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          subCat,
                          style: BloomTypography.labelMd(
                            color: BloomColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BloomColors.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            '${topicQs.length}',
                            style: BloomTypography.metricMd(
                              color: BloomColors.onPrimaryContainer,
                            ).copyWith(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: BloomSpacing.lg),
            Text('Full Simulation', style: BloomTypography.headlineMd()),
            const SizedBox(height: BloomSpacing.md),

            BloomCard(
              onTap: () => widget.onStartDrill(
                title: 'Mock Examination',
                subtitle: 'Timed PRC LET Simulation',
                questions: _pickQuestions(appState.allQuestions),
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
                          'Countdown timer • 75% benchmark • Max 2 retakes',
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
