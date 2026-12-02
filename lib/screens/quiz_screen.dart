import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'quiz_result_screen.dart';

/// Screen 4 from Google Stitch: Practice Quiz (also powers Timed Mock Exam)
class PracticeQuizScreen extends StatefulWidget {
  const PracticeQuizScreen({
    super.key,
    required this.appState,
    required this.title,
    required this.subtitle,
    required this.questions,
    this.subject,
    this.isTimedExam = false,
    this.retakesRemaining = 2,
    this.showBackButton = true,
  });

  final BloomAppState appState;
  final String title;
  final String subtitle;
  final List<LptQuestion> questions;
  final LptSubject? subject;
  final bool isTimedExam;
  final int retakesRemaining;
  final bool showBackButton;

  @override
  State<PracticeQuizScreen> createState() => _PracticeQuizScreenState();
}

class _PracticeQuizScreenState extends State<PracticeQuizScreen> {
  int _currentIndex = 0;
  final Map<String, int> _selectedAnswers = {};
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    if (widget.isTimedExam) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _elapsedSeconds = _stopwatch.elapsed.inSeconds);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _finishQuiz() {
    _stopwatch.stop();
    _timer?.cancel();

    final result = QuizAttemptResult(
      title: widget.title,
      subtitle: widget.subtitle,
      questions: widget.questions,
      selectedAnswers: Map<String, int>.from(_selectedAnswers),
      duration: _stopwatch.elapsed,
      retakesRemaining: widget.retakesRemaining,
      isReviewLocked: false,
      isTimedExam: widget.isTimedExam,
      subject: widget.subject,
    );

    widget.appState.recordQuizResult(result);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          appState: widget.appState,
          initialResult: result,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final selected = _selectedAnswers[question.id];
    final isLast = _currentIndex == widget.questions.length - 1;
    final progress = (_currentIndex + 1) / widget.questions.length;
    final bookmarked = widget.appState.isBookmarked(question.id);
    const optionLetters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.md,
            BloomSpacing.pageMargin,
            BloomSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                children: [
                  if (widget.showBackButton)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: BloomColors.secondary,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: BloomTypography.titleLg()),
                        Text(
                          '${question.subject.shortLabel} • ${question.topic}',
                          style: BloomTypography.bodyMd()
                              .copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isTimedExam) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: BloomColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Text(
                        _formatTimer(_elapsedSeconds),
                        style: BloomTypography.metricMd().copyWith(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.sm),
                  ],
                  IconButton(
                    tooltip: 'Bookmark question',
                    onPressed: () {
                      setState(() {
                        widget.appState.toggleBookmark(question.id);
                      });
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: BloomColors.surfaceContainerLowest,
                      side: const BorderSide(color: BloomColors.outlineVariant),
                    ),
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: BloomColors.secondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.md),

              // Question progress row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${widget.questions.length}',
                    style: BloomTypography.metricMd(
                      color: BloomColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: BloomColors.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_florist,
                          size: 13,
                          color: BloomColors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Bloom • ${question.bloomLevel.label}',
                          style: BloomTypography.labelSm(
                            color: BloomColors.onPrimaryContainer,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              BloomProgressBar(value: progress, height: 8),
              const SizedBox(height: BloomSpacing.xl),

              // Question prompt + options
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BloomCard(
                        radius: BloomRadius.xl,
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          question.prompt,
                          style: BloomTypography.titleLg().copyWith(
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      ...List.generate(question.choices.length, (i) {
                        final isSelected = selected == i;
                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: BloomSpacing.md),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                            onTap: () {
                              setState(() {
                                _selectedAnswers[question.id] = i;
                              });
                            },
                            child: AnimatedContainer(
                              duration: BloomMotion.stateChange,
                              padding: const EdgeInsets.all(BloomSpacing.md),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? BloomColors.primaryContainer
                                    : BloomColors.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                                border: Border.all(
                                  color: isSelected
                                      ? BloomColors.primary
                                      : BloomColors.outlineVariant,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? BloomColors.primary
                                          : BloomColors.surfaceContainer,
                                      borderRadius:
                                          BorderRadius.circular(BloomRadius.sm),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      optionLetters[i],
                                      style: BloomTypography.labelLg(
                                        color: isSelected
                                            ? BloomColors.onPrimary
                                            : BloomColors.secondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: BloomSpacing.md),
                                  Expanded(
                                    child: Text(
                                      question.choices[i],
                                      style: BloomTypography.bodyLg(
                                        color: BloomColors.onSurface,
                                      ).copyWith(fontSize: 15),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: BloomSpacing.md),
              BloomPrimaryButton(
                label: isLast ? 'Finish Drill' : 'Next Question',
                icon: isLast ? Icons.check : Icons.arrow_forward,
                onPressed: selected == null
                    ? null
                    : () {
                        if (isLast) {
                          _finishQuiz();
                        } else {
                          setState(() => _currentIndex++);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
