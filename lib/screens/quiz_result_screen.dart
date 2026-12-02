import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'quiz_screen.dart';

/// Screen 5 from Google Stitch: Quiz & Exam Result
/// Enforces the 75% LPT benchmark and the 2-retake / review-locks-retakes rule.
class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({
    super.key,
    required this.appState,
    required this.initialResult,
  });

  final BloomAppState appState;
  final QuizAttemptResult initialResult;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  late QuizAttemptResult _result;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  void _retakeQuiz() {
    if (_result.isReviewLocked || _result.retakesRemaining <= 0) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PracticeQuizScreen(
          appState: widget.appState,
          title: _result.title,
          subtitle: _result.subtitle,
          questions: _result.questions,
          subject: _result.subject,
          isTimedExam: _result.isTimedExam,
          retakesRemaining: _result.retakesRemaining - 1,
        ),
      ),
    );
  }

  void _unlockAnswerReview() {
    setState(() {
      _result = _result.copyWith(isReviewLocked: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final passed = _result.passedBenchmark;
    final canRetake = !_result.isReviewLocked && _result.retakesRemaining > 0;

    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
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
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quiz Result', style: BloomTypography.headlineLg()),
                      Text(
                        '${_result.subtitle} • ${_result.totalItems}-Item Drill',
                        style: BloomTypography.bodyMd(),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BloomSpacing.md,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _result.isReviewLocked
                          ? BloomColors.surfaceContainer
                          : BloomColors.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _result.isReviewLocked
                              ? Icons.lock_outline
                              : Icons.local_florist,
                          size: 14,
                          color: _result.isReviewLocked
                              ? BloomColors.onSurfaceVariant
                              : BloomColors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _result.isReviewLocked
                              ? 'Retakes locked'
                              : '${_result.retakesRemaining} ${_result.retakesRemaining == 1 ? 'retake' : 'retakes'} left',
                          style: BloomTypography.labelMd(
                            color: _result.isReviewLocked
                                ? BloomColors.onSurfaceVariant
                                : BloomColors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xl),

              // Pass / Keep Growing benchmark banner
              BloomCard(
                radius: BloomRadius.xl,
                backgroundColor: passed
                    ? BloomColors.successContainer
                    : BloomColors.primaryContainer,
                borderColor: passed
                    ? BloomColors.success.withValues(alpha: 0.25)
                    : BloomColors.primary,
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: passed
                            ? BloomColors.success
                            : BloomColors.secondary,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: Icon(
                        passed ? Icons.verified : Icons.local_florist,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            passed
                                ? 'Great Job, Future Teacher!'
                                : 'Keep Blooming, Future Teacher!',
                            style: BloomTypography.titleLg(
                              color: passed
                                  ? BloomColors.onSuccessContainer
                                  : BloomColors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            passed
                                ? 'You passed the 75% LPT readiness benchmark.'
                                : _result.belowFloor
                                    ? 'Below the 50% PRC floor! Under LET rules, any subject under 50% fails the exam.'
                                    : 'Target is 75% LPT readiness. Try a retake or review your answers.',
                            style: BloomTypography.bodyMd(
                              color: passed
                                  ? BloomColors.onSuccessContainer
                                  : BloomColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),

              // Final Score breakdown card
              BloomCard(
                radius: BloomRadius.xl,
                child: Column(
                  children: [
                    Text('Final Score', style: BloomTypography.labelMd()),
                    const SizedBox(height: BloomSpacing.xs),
                    Text(
                      '${_result.scorePercent}%',
                      style: BloomTypography.metricLg(
                        color: BloomColors.secondary,
                      ).copyWith(fontSize: 40, height: 1.15),
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    Text(
                      '${_result.correctCount} / ${_result.totalItems} Items • ${_result.formattedDuration}',
                      style: BloomTypography.metricMd(
                        color: BloomColors.onSurfaceVariant,
                      ).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _ScorePill(
                            label: 'Correct',
                            value: '${_result.correctCount}',
                            bg: BloomColors.successContainer,
                            fg: BloomColors.onSuccessContainer,
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: _ScorePill(
                            label: 'Incorrect',
                            value: '${_result.incorrectCount}',
                            bg: BloomColors.errorContainer,
                            fg: BloomColors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BloomSpacing.md),

              // Retake policy notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(BloomSpacing.md),
                decoration: BoxDecoration(
                  color: BloomColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  border: Border.all(color: BloomColors.outlineVariant),
                ),
                child: Text(
                  'Up to 2 retakes allowed. Reviewing quiz results locks retakes.',
                  style: BloomTypography.bodyMd(),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),

              // Actions
              BloomPrimaryButton(
                label: canRetake
                    ? 'Retake Quiz (${_result.retakesRemaining} left)'
                    : 'Retakes Locked',
                icon: Icons.refresh,
                onPressed: canRetake ? _retakeQuiz : null,
              ),
              const SizedBox(height: BloomSpacing.md),
              if (!_result.isReviewLocked) ...[
                BloomSecondaryButton(
                  label: 'Review Quiz Result',
                  icon: Icons.fact_check_outlined,
                  onPressed: _unlockAnswerReview,
                ),
                const SizedBox(height: BloomSpacing.md),
              ],
              BloomSecondaryButton(
                label: 'Go to Dashboard',
                icon: Icons.home_outlined,
                onPressed: () => Navigator.of(context).pop(),
              ),

              // Answer Review Section (visible once user unlocks review)
              if (_result.isReviewLocked) ...[
                const SizedBox(height: BloomSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Answer Review', style: BloomTypography.headlineMd()),
                    Text(
                      'Retakes locked',
                      style: BloomTypography.labelMd(
                        color: BloomColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BloomSpacing.md),
                ...List.generate(_result.questions.length, (index) {
                  final q = _result.questions[index];
                  final userIdx = _result.selectedAnswers[q.id];
                  final isCorrect = userIdx == q.correctIndex;
                  final userAnswerText = userIdx != null
                      ? q.choices[userIdx]
                      : 'No answer selected';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                    child: BloomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Question ${index + 1}',
                                style: BloomTypography.labelLg(),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isCorrect
                                      ? BloomColors.successContainer
                                      : BloomColors.errorContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                ),
                                child: Text(
                                  isCorrect ? 'Correct' : 'Incorrect',
                                  style: BloomTypography.labelSm(
                                    color: isCorrect
                                        ? BloomColors.onSuccessContainer
                                        : BloomColors.onErrorContainer,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          Text(
                            q.prompt,
                            style: BloomTypography.titleMd(),
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          Text(
                            'Your answer: $userAnswerText',
                            style: BloomTypography.bodyMd(
                              color: isCorrect
                                  ? BloomColors.success
                                  : BloomColors.error,
                            ),
                          ),
                          if (!isCorrect) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Correct answer: ${q.correctChoiceText}',
                              style: BloomTypography.bodyMd(
                                color: BloomColors.success,
                              ),
                            ),
                          ],
                          const SizedBox(height: BloomSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(BloomSpacing.sm),
                            decoration: BoxDecoration(
                              color: BloomColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.sm),
                            ),
                            child: Text(
                              q.rationale,
                              style: BloomTypography.bodyMd()
                                  .copyWith(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  final String label;
  final String value;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: BloomSpacing.md,
        horizontal: BloomSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        children: [
          Text(label, style: BloomTypography.labelMd(color: fg)),
          const SizedBox(height: 4),
          Text(value, style: BloomTypography.metricLg(color: fg)),
        ],
      ),
    );
  }
}
