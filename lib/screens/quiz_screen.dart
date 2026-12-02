import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'quiz_result_screen.dart';

/// Screen 4 from Google Stitch: Fully functional Practice Quiz & Timed Mock Exam
/// Features:
/// - Practice Mode: optional Instant Feedback with Green/Red states & PRC Rationale
/// - Timed Exam Mode: real countdown timer (60s/item) with auto-submit at 00:00
/// - Previous / Next navigation + interactive Question Navigator Grid (jump to any item)
/// - Live Bookmark toggling + Exit Confirmation Dialog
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
  final Set<String> _checkedQuestionIds = {};
  late bool _instantFeedback = !widget.isTimedExam;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  late int _remainingSeconds;
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.questions.length * 60;
    _stopwatch.start();
    if (widget.isTimedExam) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _hasSubmitted) return;
        if (_remainingSeconds <= 1) {
          setState(() => _remainingSeconds = 0);
          _finishQuiz(autoSubmitted: true);
        } else {
          setState(() => _remainingSeconds--);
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

  Future<void> _confirmExit() async {
    if (_selectedAnswers.isEmpty) {
      if (mounted) Navigator.of(context).maybePop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BloomColors.surface,
        title: Text('Leave this drill?', style: BloomTypography.titleLg()),
        content: Text(
          'You have answered ${_selectedAnswers.length} of ${widget.questions.length} items. Your current attempt will not be saved.',
          style: BloomTypography.bodyMd(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Leave',
              style: BloomTypography.labelLg(color: BloomColors.error),
            ),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmAndFinish() async {
    final unanswered = widget.questions.length - _selectedAnswers.length;
    if (unanswered > 0) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: BloomColors.surface,
          title: Text('Submit Drill?', style: BloomTypography.titleLg()),
          content: Text(
            'You still have $unanswered unanswered ${unanswered == 1 ? 'question' : 'questions'}. Unanswered items will be marked incorrect.',
            style: BloomTypography.bodyMd(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Review Items'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Submit Now'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    _finishQuiz();
  }

  void _finishQuiz({bool autoSubmitted = false}) {
    if (_hasSubmitted) return;
    _hasSubmitted = true;
    _stopwatch.stop();
    _timer?.cancel();

    final result = QuizAttemptResult(
      title: widget.title,
      subtitle: autoSubmitted
          ? '${widget.subtitle} • Time Up'
          : widget.subtitle,
      questions: widget.questions,
      selectedAnswers: Map<String, int>.from(_selectedAnswers),
      duration: _stopwatch.elapsed,
      retakesRemaining: widget.retakesRemaining,
      isReviewLocked: false,
      isTimedExam: widget.isTimedExam,
      subject: widget.subject,
    );

    widget.appState.recordQuizResult(result);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          appState: widget.appState,
          initialResult: result,
        ),
      ),
    );
  }

  void _openQuestionNavigator() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: BloomColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(BloomSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Question Navigator', style: BloomTypography.headlineMd()),
                  Text(
                    '${_selectedAnswers.length}/${widget.questions.length} answered',
                    style: BloomTypography.metricMd(
                      color: BloomColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.lg),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: widget.questions.length,
                  itemBuilder: (_, index) {
                    final q = widget.questions[index];
                    final isCurrent = index == _currentIndex;
                    final isAnswered = _selectedAnswers.containsKey(q.id);
                    final isMarked = widget.appState.isBookmarked(q.id);

                    final Color bg;
                    final Color fg;
                    if (isCurrent) {
                      bg = BloomColors.secondary;
                      fg = BloomColors.onSecondary;
                    } else if (isAnswered) {
                      bg = BloomColors.primary;
                      fg = BloomColors.onPrimary;
                    } else {
                      bg = BloomColors.surfaceContainer;
                      fg = BloomColors.onSurfaceVariant;
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.sm),
                      onTap: () {
                        setState(() => _currentIndex = index);
                        Navigator.pop(sheetContext);
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.sm),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: BloomTypography.metricMd(color: fg)
                                  .copyWith(fontSize: 13),
                            ),
                          ),
                          if (isMarked)
                            const Positioned(
                              top: 3,
                              right: 3,
                              child: Icon(
                                Icons.bookmark,
                                size: 10,
                                color: BloomColors.error,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              BloomPrimaryButton(
                label: 'Submit Drill',
                icon: Icons.check,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _confirmAndFinish();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _selectOption(LptQuestion question, int optionIndex) {
    final alreadyChecked = _checkedQuestionIds.contains(question.id);
    if (alreadyChecked) return; // Locked once instant feedback is revealed

    setState(() {
      _selectedAnswers[question.id] = optionIndex;
      if (_instantFeedback && !widget.isTimedExam) {
        _checkedQuestionIds.add(question.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final selected = _selectedAnswers[question.id];
    final isChecked = _checkedQuestionIds.contains(question.id);
    final isLast = _currentIndex == widget.questions.length - 1;
    final progress = (_currentIndex + 1) / widget.questions.length;
    final bookmarked = widget.appState.isBookmarked(question.id);
    final lowTime = widget.isTimedExam && _remainingSeconds <= 60;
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
                      onPressed: _confirmExit,
                      icon: const Icon(
                        Icons.arrow_back,
                        color: BloomColors.secondary,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: BloomTypography.titleLg(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${question.subject.shortLabel} • ${question.topic}',
                          style:
                              BloomTypography.bodyMd().copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                        color: lowTime
                            ? BloomColors.errorContainer
                            : BloomColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: lowTime
                                ? BloomColors.error
                                : BloomColors.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTimer(_remainingSeconds),
                            style: BloomTypography.metricMd(
                              color: lowTime
                                  ? BloomColors.error
                                  : BloomColors.secondary,
                            ).copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.xs),
                  ],
                  IconButton(
                    tooltip: 'Question navigator',
                    onPressed: _openQuestionNavigator,
                    style: IconButton.styleFrom(
                      backgroundColor: BloomColors.surfaceContainerLowest,
                      side: const BorderSide(color: BloomColors.outlineVariant),
                    ),
                    icon: const Icon(
                      Icons.grid_view_rounded,
                      color: BloomColors.secondary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.xs),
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

              // Question progress + Bloom level + Instant feedback toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${widget.questions.length}',
                    style: BloomTypography.metricMd(
                      color: BloomColors.onSurfaceVariant,
                    ).copyWith(fontSize: 13),
                  ),
                  Row(
                    children: [
                      if (!widget.isTimedExam) ...[
                        InkWell(
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                          onTap: () => setState(
                            () => _instantFeedback = !_instantFeedback,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _instantFeedback
                                  ? BloomColors.successContainer
                                  : BloomColors.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              _instantFeedback ? 'Instant: ON' : 'Instant: OFF',
                              style: BloomTypography.labelSm(
                                color: _instantFeedback
                                    ? BloomColors.onSuccessContainer
                                    : BloomColors.onSurfaceVariant,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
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
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              BloomProgressBar(value: progress, height: 8),
              const SizedBox(height: BloomSpacing.lg),

              // Question prompt + choices + instant rationale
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
                        final isCorrectChoice = i == question.correctIndex;

                        Color bgColor = BloomColors.surfaceContainerLowest;
                        Color borderColor = BloomColors.outlineVariant;
                        Color badgeBg = BloomColors.surfaceContainer;
                        Color badgeFg = BloomColors.secondary;
                        double borderWidth = 1;
                        IconData? trailingIcon;
                        Color? trailingColor;

                        if (isChecked) {
                          if (isCorrectChoice) {
                            bgColor = BloomColors.successContainer;
                            borderColor = BloomColors.success;
                            badgeBg = BloomColors.success;
                            badgeFg = Colors.white;
                            borderWidth = 2;
                            trailingIcon = Icons.check_circle;
                            trailingColor = BloomColors.success;
                          } else if (isSelected) {
                            bgColor = BloomColors.errorContainer;
                            borderColor = BloomColors.error;
                            badgeBg = BloomColors.error;
                            badgeFg = Colors.white;
                            borderWidth = 2;
                            trailingIcon = Icons.cancel;
                            trailingColor = BloomColors.error;
                          }
                        } else if (isSelected) {
                          bgColor = BloomColors.primaryContainer;
                          borderColor = BloomColors.primary;
                          badgeBg = BloomColors.primary;
                          badgeFg = BloomColors.onPrimary;
                          borderWidth = 2;
                        }

                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: BloomSpacing.md),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                            onTap: () => _selectOption(question, i),
                            child: AnimatedContainer(
                              duration: BloomMotion.stateChange,
                              padding: const EdgeInsets.all(BloomSpacing.md),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                                border: Border.all(
                                  color: borderColor,
                                  width: borderWidth,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius:
                                          BorderRadius.circular(BloomRadius.sm),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      optionLetters[i],
                                      style: BloomTypography.labelLg(
                                        color: badgeFg,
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
                                  if (trailingIcon != null) ...[
                                    const SizedBox(width: BloomSpacing.sm),
                                    Icon(
                                      trailingIcon,
                                      color: trailingColor,
                                      size: 20,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // Instant Rationale card in Practice Mode
                      if (isChecked) ...[
                        const SizedBox(height: BloomSpacing.sm),
                        BloomCard(
                          backgroundColor: selected == question.correctIndex
                              ? BloomColors.successContainer
                                  .withValues(alpha: 0.45)
                              : BloomColors.errorContainer
                                  .withValues(alpha: 0.45),
                          borderColor: selected == question.correctIndex
                              ? BloomColors.success.withValues(alpha: 0.35)
                              : BloomColors.error.withValues(alpha: 0.35),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    selected == question.correctIndex
                                        ? Icons.check_circle_outline
                                        : Icons.lightbulb_outline,
                                    size: 18,
                                    color: selected == question.correctIndex
                                        ? BloomColors.success
                                        : BloomColors.error,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    selected == question.correctIndex
                                        ? 'Correct! Rationale'
                                        : 'Not quite — Rationale',
                                    style: BloomTypography.titleMd(
                                      color: selected == question.correctIndex
                                          ? BloomColors.onSuccessContainer
                                          : BloomColors.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: BloomSpacing.xs),
                              Text(
                                question.rationale,
                                style: BloomTypography.bodyMd(
                                  color: BloomColors.onSurface,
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

              const SizedBox(height: BloomSpacing.md),

              // Bottom Previous / Next / Finish controls
              Row(
                children: [
                  if (_currentIndex > 0) ...[
                    Expanded(
                      flex: 2,
                      child: BloomSecondaryButton(
                        label: 'Previous',
                        icon: Icons.arrow_back,
                        onPressed: () => setState(() => _currentIndex--),
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                  ],
                  Expanded(
                    flex: 3,
                    child: BloomPrimaryButton(
                      label: isLast ? 'Finish Drill' : 'Next Question',
                      icon: isLast ? Icons.check : Icons.arrow_forward,
                      onPressed: selected == null && !widget.isTimedExam
                          ? null
                          : () {
                              if (isLast) {
                                _confirmAndFinish();
                              } else {
                                setState(() => _currentIndex++);
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
