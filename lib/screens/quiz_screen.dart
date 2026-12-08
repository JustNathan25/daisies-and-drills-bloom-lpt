import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import '../widgets/report_question_sheet.dart';
import 'quiz_result_screen.dart';

/// Unified Quiz & Examination Screen supporting:
/// - Practice Mode (untimed, immediate feedback & PRC rationale)
/// - Timed Drill (configurable timer, no immediate reveal by default)
/// - Mock Examination (configurable exam timer, navigator, submit confirmation)
/// Also supports saving/resuming unfinished sessions offline!
class PracticeQuizScreen extends StatefulWidget {
  const PracticeQuizScreen({
    super.key,
    required this.appState,
    required this.quizKey,
    required this.title,
    required this.subtitle,
    required this.questions,
    this.mode = QuizMode.practice,
    this.subject,
    this.customDurationSeconds,
    this.initialDraft,
    this.showBackButton = true,
    this.isStarterWarmup = false,
  });

  final BloomAppState appState;
  final String quizKey;
  final String title;
  final String subtitle;
  final List<LptQuestion> questions;
  final QuizMode mode;
  final LptSubject? subject;
  final int? customDurationSeconds;
  final InProgressQuizDraft? initialDraft;
  final bool showBackButton;
  final bool isStarterWarmup;

  @override
  State<PracticeQuizScreen> createState() => _PracticeQuizScreenState();
}

class _PracticeQuizScreenState extends State<PracticeQuizScreen>
    with WidgetsBindingObserver {
  late int _currentIndex;
  late final Map<String, int> _selectedAnswers;
  final Set<String> _checkedQuestionIds = {};
  late bool _instantFeedback;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  late final ValueNotifier<int> _remainingSecondsNotifier;
  DateTime? _backgroundedAt;
  bool _isPausedForDialog = false;
  bool _hasSubmitted = false;

  bool get _isTimed => widget.mode.isTimed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final draft = widget.initialDraft;
    _currentIndex = (draft != null && widget.questions.isNotEmpty)
        ? draft.currentIndex.clamp(0, widget.questions.length - 1)
        : 0;
    _selectedAnswers = draft != null
        ? Map<String, int>.from(draft.selectedAnswers)
        : <String, int>{};
    _instantFeedback = widget.mode == QuizMode.practice &&
        widget.appState.defaultInstantFeedback;
    if (_instantFeedback) {
      _checkedQuestionIds.addAll(_selectedAnswers.keys);
    }

    final initialSeconds = draft != null && draft.remainingSeconds > 0
        ? draft.remainingSeconds
        : (widget.customDurationSeconds ?? widget.questions.length * 60);
    _remainingSecondsNotifier = ValueNotifier<int>(initialSeconds);

    _stopwatch.start();
    if (_isTimed && widget.questions.isNotEmpty) {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _hasSubmitted || _isPausedForDialog) return;
      final current = _remainingSecondsNotifier.value;
      if (current <= 1) {
        _remainingSecondsNotifier.value = 0;
        _finishQuiz(autoSubmitted: true);
      } else {
        _remainingSecondsNotifier.value = current - 1;
      }
    });
  }

  void _persistLiveDraft({int? remainingSecondsOverride}) {
    if (_hasSubmitted ||
        _selectedAnswers.isEmpty ||
        widget.questions.isEmpty) {
      return;
    }
    widget.appState.saveQuizDraft(
      InProgressQuizDraft(
        quizKey: widget.quizKey,
        title: widget.title,
        subtitle: widget.subtitle,
        mode: widget.mode,
        questionIds: widget.questions.map((q) => q.id).toList(),
        selectedAnswers: Map<String, int>.from(_selectedAnswers),
        currentIndex: _currentIndex,
        remainingSeconds:
            remainingSecondsOverride ?? _remainingSecondsNotifier.value,
        subjectName: widget.subject?.name,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_hasSubmitted) return;
    // Auto-save live quiz/exam state whenever the app is backgrounded or closed
    // so accidental swipes or OS kills never lose learner progress.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _persistLiveDraft();
      widget.appState.flushPendingSave();
    }
    if (!_isTimed || _isPausedForDialog) return;
    if (state == AppLifecycleState.paused) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed && _backgroundedAt != null) {
      final elapsed = DateTime.now().difference(_backgroundedAt!).inSeconds;
      _backgroundedAt = null;
      if (elapsed > 0) {
        final next = _remainingSecondsNotifier.value - elapsed;
        if (next <= 0) {
          _remainingSecondsNotifier.value = 0;
          _finishQuiz(autoSubmitted: true);
        } else {
          _remainingSecondsNotifier.value = next;
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _remainingSecondsNotifier.dispose();
    _stopwatch.stop();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final mins = ((safe % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (safe % 60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mins:$secs';
    return '$mins:$secs';
  }

  Future<void> _handleExit() async {
    if (_selectedAnswers.isEmpty) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    _isPausedForDialog = true;
    _stopwatch.stop();
    final pausedRemaining = _remainingSecondsNotifier.value;
    final cs = Theme.of(context).colorScheme;
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(
          'Pause or Leave?',
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: Text(
          'You answered ${_selectedAnswers.length} of ${widget.questions.length} items. You can save and resume later from Home.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'stay'),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'discard'),
            child: Text(
              'Discard',
              style: BloomTypography.labelLg(color: cs.error),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'save'),
            child: const Text('Save & Exit'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (action == 'save') {
      _persistLiveDraft(remainingSecondsOverride: pausedRemaining);
      Navigator.of(context).pop();
    } else if (action == 'discard') {
      widget.appState.clearQuizDraft();
      Navigator.of(context).pop();
    } else {
      // User stayed: resume countdown from exact paused second
      _isPausedForDialog = false;
      _stopwatch.start();
      if (_isTimed && !_hasSubmitted) {
        _startCountdown();
      }
    }
  }

  Future<void> _confirmAndFinish() async {
    final cs = Theme.of(context).colorScheme;
    final unanswered = widget.questions.length - _selectedAnswers.length;
    if (unanswered > 0 || widget.mode == QuizMode.mockExam) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: cs.surface,
          title: Text(
            widget.mode == QuizMode.mockExam
                ? 'Submit Mock Examination?'
                : 'Submit Session?',
            style: BloomTypography.titleLg(color: cs.onSurface),
          ),
          content: Text(
            unanswered > 0
                ? 'You have $unanswered unanswered ${unanswered == 1 ? 'question' : 'questions'}. Ready to see your results and explanations?'
                : 'All ${widget.questions.length} questions answered. Ready to submit?',
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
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

    final baseResult = QuizAttemptResult(
      quizKey: widget.quizKey,
      title: widget.title,
      subtitle:
          autoSubmitted ? '${widget.subtitle} • Time Up' : widget.subtitle,
      mode: widget.mode,
      questions: widget.questions,
      selectedAnswers: Map<String, int>.from(_selectedAnswers),
      duration: _stopwatch.elapsed,
      subject: widget.subject,
    );

    final stats = widget.appState.recordQuizResult(baseResult);
    final resultWithStats = QuizAttemptResult(
      quizKey: baseResult.quizKey,
      title: baseResult.title,
      subtitle: baseResult.subtitle,
      mode: baseResult.mode,
      questions: baseResult.questions,
      selectedAnswers: baseResult.selectedAnswers,
      duration: baseResult.duration,
      subject: baseResult.subject,
      attemptStats: stats,
    );

    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (autoSubmitted && ModalRoute.of(context)?.isCurrent == false) {
      navigator.popUntil((route) => route == ModalRoute.of(context));
    }
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          appState: widget.appState,
          result: resultWithStats,
          customDurationSeconds: widget.customDurationSeconds,
        ),
      ),
    );
  }

  void _openQuestionNavigator() {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surface,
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
                  Text(
                    'Question Navigator',
                    style: BloomTypography.headlineMd(color: cs.onSurface),
                  ),
                  Text(
                    '${_selectedAnswers.length}/${widget.questions.length} answered',
                    style: BloomTypography.metricMd(color: cs.onSurfaceVariant)
                        .copyWith(fontSize: 13),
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
                      bg = cs.secondary;
                      fg = cs.onSecondary;
                    } else if (isAnswered) {
                      bg = BloomColors.primary;
                      fg = BloomColors.onPrimary;
                    } else {
                      bg = cs.surfaceContainer;
                      fg = cs.onSurfaceVariant;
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
                label: 'Submit',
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
    if (_checkedQuestionIds.contains(question.id)) return;
    setState(() {
      _selectedAnswers[question.id] = optionIndex;
      if (_instantFeedback && !_isTimed) {
        _checkedQuestionIds.add(question.id);
      }
    });
    _persistLiveDraft();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (widget.questions.isEmpty) {
      return Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(BloomSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.quiz_outlined, size: 44, color: cs.outline),
                const SizedBox(height: BloomSpacing.md),
                Text(
                  'No practice items available for this filter yet.',
                  textAlign: TextAlign.center,
                  style: BloomTypography.titleMd(color: cs.onSurface),
                ),
                const SizedBox(height: BloomSpacing.lg),
                BloomPrimaryButton(
                  label: 'Go Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[_currentIndex];
    final selected = _selectedAnswers[question.id];
    final isChecked = _checkedQuestionIds.contains(question.id);
    final isLast = _currentIndex == widget.questions.length - 1;
    final progress = (_currentIndex + 1) / widget.questions.length;
    final bookmarked = widget.appState.isBookmarked(question.id);
    const optionLetters = ['A', 'B', 'C', 'D'];

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleExit();
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Lively Sunflower Quiz Header
            BloomLivelyHeader(
              topPadding: BloomSpacing.sm,
              bottomPadding: BloomSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (widget.showBackButton)
                        IconButton(
                          onPressed: _handleExit,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: Icon(Icons.arrow_back, color: headerFg),
                        ),
                      if (widget.showBackButton) const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: BloomTypography.titleLg(color: headerFg),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${question.subCategory} • ${question.difficulty.label}',
                              style: BloomTypography.bodyMd(
                                color: headerSubFg,
                              ).copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                  if (_isTimed) ...[
                    ValueListenableBuilder<int>(
                      valueListenable: _remainingSecondsNotifier,
                      builder: (context, remainingSeconds, _) {
                        final lowTime = remainingSeconds <= 60;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: lowTime
                                ? cs.errorContainer
                                : cs.surfaceContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 14,
                                color: lowTime ? cs.error : cs.secondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatTimer(remainingSeconds),
                                style: BloomTypography.metricMd(
                                  color: lowTime ? cs.error : cs.secondary,
                                ).copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: BloomSpacing.xs),
                  ],
                  IconButton(
                    tooltip: 'Question navigator',
                    onPressed: _openQuestionNavigator,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLowest,
                      side: BorderSide(color: cs.outlineVariant),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      Icons.grid_view_rounded,
                      color: cs.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Bookmark question',
                    onPressed: () {
                      setState(() {
                        widget.appState.toggleBookmark(question.id);
                      });
                    },
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLowest,
                      side: BorderSide(color: cs.outlineVariant),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: cs.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Report question',
                    onPressed: () => showReportQuestionSheet(
                      context: context,
                      appState: widget.appState,
                      question: question,
                    ),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLowest,
                      side: BorderSide(color: cs.outlineVariant),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      Icons.flag_outlined,
                      color: cs.onSurfaceVariant,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),

              // Question progress + Bloom cognitive level
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      'Question ${_currentIndex + 1} of ${widget.questions.length}',
                      style: BloomTypography.metricMd(
                        color: headerFg,
                      ).copyWith(fontSize: 13),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!_isTimed)
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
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
                                    : cs.surfaceContainer,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.full),
                              ),
                              child: Text(
                                _instantFeedback
                                    ? 'Instant: ON'
                                    : 'Instant: OFF',
                                style: BloomTypography.labelSm(
                                  color: _instantFeedback
                                      ? BloomColors.onSuccessContainer
                                      : cs.onSurfaceVariant,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        Container(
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
                            'Bloom • ${question.bloomLevel.label}',
                            style: BloomTypography.labelSm(
                              color: cs.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BloomSpacing.sm),
              BloomProgressBar(
                value: progress,
                height: 8,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? BloomColors.primary
                    : BloomColors.secondary,
              ),
                ],
              ),
            ),

            // Prompt + choices + rationale + footer
            Expanded(
              child: SafeArea(
                top: false,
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
                      // Prompt + choices + rationale (subtle 180ms fade between questions)
                      Expanded(
                        child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: SingleChildScrollView(
                    key: ValueKey(question.id),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.isStarterWarmup &&
                          _currentIndex == 0 &&
                          selected == null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.md),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 17,
                                color: cs.onPrimaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tap an answer below to see the PRC explanation right away.',
                                  style: BloomTypography.labelMd(
                                    color: cs.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.md),
                      ],
                      BloomCard(
                        radius: BloomRadius.xl,
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          question.prompt,
                          style: BloomTypography.titleLg(color: cs.onSurface)
                              .copyWith(height: 1.4),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      ...List.generate(question.choices.length, (i) {
                        final isSelected = selected == i;
                        final isCorrectChoice = i == question.correctIndex;

                        Color bgColor = cs.surfaceContainerLowest;
                        Color borderColor = cs.outlineVariant;
                        Color badgeBg = cs.surfaceContainer;
                        Color badgeFg = cs.secondary;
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
                            bgColor = cs.errorContainer;
                            borderColor = cs.error;
                            badgeBg = cs.error;
                            badgeFg = cs.onError;
                            borderWidth = 2;
                            trailingIcon = Icons.cancel;
                            trailingColor = cs.error;
                          }
                        } else if (isSelected) {
                          bgColor = cs.primaryContainer;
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
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 150),
                              curve: Curves.easeOut,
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
                                  AnimatedContainer(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                            ? Duration.zero
                                            : const Duration(milliseconds: 150),
                                    curve: Curves.easeOut,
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
                                        color: isChecked && isCorrectChoice
                                            ? BloomColors.onSuccessContainer
                                            : cs.onSurface,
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
                          backgroundColor: cs.surfaceContainerLow,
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
                                        : cs.error,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    selected == question.correctIndex
                                        ? 'Correct! Rationale'
                                        : 'Explanation',
                                    style: BloomTypography.titleMd(
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: BloomSpacing.xs),
                              Text(
                                question.rationale,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: BloomSpacing.xs),
                              Text(
                                question.tosCompetency,
                                style: BloomTypography.labelSm(
                                  color: cs.onSurfaceVariant,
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
                      onPressed: selected == null && !_isTimed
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
            ),
          ],
        ),
      ),
    );
  }
}
