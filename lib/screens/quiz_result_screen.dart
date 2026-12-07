import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/device_performance_service.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import '../widgets/report_question_sheet.dart';
import 'materials_screen.dart';
import 'quiz_screen.dart';

/// Quiz & Exam Result Screen — Phase 7 upgrade:
/// - No arbitrary retake limits or review lockouts!
/// - Always allows viewing full explanations AND retaking anytime.
/// - Displays First, Latest, and Best attempt scores separately.
class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({
    super.key,
    required this.appState,
    required this.result,
    this.customDurationSeconds,
  });

  final BloomAppState appState;
  final QuizAttemptResult result;
  final int? customDurationSeconds;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  bool _showAnswerReview = true;
  bool _sharedToProfile = false;

  Future<void> _openShareToProfileSheet() async {
    final cs = Theme.of(context).colorScheme;
    final res = widget.result;
    final captionController = TextEditingController();

    final posted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              BloomSpacing.xl,
              BloomSpacing.md,
              BloomSpacing.xl,
              BloomSpacing.xl + bottomInset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: cs.outlineVariant,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  Text(
                    widget.appState.tr(
                      'Share Result to Profile',
                      'I-share ang Resulta sa Profile',
                    ),
                    style: BloomTypography.headlineMd(color: cs.secondary),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  // Preview chip of the score card being posted
                  Container(
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          res.mode.isTimed
                              ? Icons.timer_outlined
                              : Icons.quiz_outlined,
                          size: 20,
                          color: cs.secondary,
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                res.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BloomTypography.titleMd(
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                '${res.correctCount} / ${res.totalItems} • ${res.scorePercent}%',
                                style: BloomTypography.labelMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: res.meetsPracticeTarget
                                ? BloomColors.successContainer
                                : cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            res.meetsPracticeTarget
                                ? '${res.scorePercent}% Passed'
                                : '${res.scorePercent}%',
                            style: BloomTypography.labelSm(
                              color: res.meetsPracticeTarget
                                  ? BloomColors.onSuccessContainer
                                  : cs.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  TextField(
                    controller: captionController,
                    maxLines: 3,
                    minLines: 2,
                    inputFormatters: [LengthLimitingTextInputFormatter(140)],
                    decoration: InputDecoration(
                      hintText: widget.appState.tr(
                        'Add a quick study note (optional)...',
                        'Magdagdag ng maikling mensahe (opsyonal)...',
                      ),
                      filled: true,
                      fillColor: cs.surfaceContainerLowest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                        borderSide: BorderSide(color: cs.outlineVariant),
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: widget.appState.tr(
                      'Post to Profile Feed',
                      'I-post sa Profile',
                    ),
                    icon: Icons.post_add_rounded,
                    onPressed: () async {
                      await widget.appState.shareQuizResultToProfile(
                        res,
                        caption: captionController.text,
                      );
                      if (!sheetCtx.mounted) return;
                      Navigator.pop(sheetCtx, true);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    captionController.dispose();
    if (posted == true && mounted) {
      setState(() => _sharedToProfile = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.appState.tr(
                'Posted to your Profile Activity feed!',
                'Na-post na sa iyong Profile Activity!',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _retakeQuiz() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PracticeQuizScreen(
          appState: widget.appState,
          quizKey: widget.result.quizKey,
          title: widget.result.title,
          subtitle: widget.result.subtitle,
          questions: widget.result.questions,
          mode: widget.result.mode,
          subject: widget.result.subject,
          customDurationSeconds: widget.customDurationSeconds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final res = widget.result;
    final stats = res.attemptStats ?? widget.appState.attemptStatsFor(res.quizKey);
    final strong = res.meetsPracticeTarget;

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return Scaffold(
      backgroundColor: cs.surface,
      body: CustomScrollView(
        scrollCacheExtent: ScrollCacheExtent.pixels(
          DevicePerformanceService.profile.listCacheExtent,
        ),
        slivers: [
          SliverToBoxAdapter(
            child: BloomLivelyHeader(
              topPadding: BloomSpacing.md,
              bottomPadding: BloomSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session Result',
                    style: BloomTypography.headlineLg(color: headerFg),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${res.mode.label} • ${res.subtitle}',
                    style: BloomTypography.bodyMd(color: headerSubFg),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              _showAnswerReview ? BloomSpacing.sm : BloomSpacing.section,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Feedback Banner (honest practice framing)
              BloomCard(
                radius: BloomRadius.xl,
                backgroundColor: strong
                    ? BloomColors.successContainer
                    : cs.primaryContainer,
                borderColor: strong
                    ? BloomColors.success.withValues(alpha: 0.3)
                    : BloomColors.primary,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: strong ? BloomColors.success : cs.secondary,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: Icon(
                        strong ? Icons.verified : Icons.local_florist,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strong
                                ? 'Strong Practice Session!'
                                : 'Keep Growing, Future Teacher!',
                            style: BloomTypography.titleLg(
                              color: strong
                                  ? BloomColors.onSuccessContainer
                                  : cs.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strong
                                ? 'You reached 75%+ practice accuracy on this set.'
                                : res.belowFiftyPercent
                                    ? 'Below 50% on this set — review the explanations below and try again anytime.'
                                    : 'Review the explanations below to strengthen these concepts.',
                            style: BloomTypography.bodyMd(
                              color: strong
                                  ? BloomColors.onSuccessContainer
                                  : cs.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),

              // Score Breakdown Card
              BloomCard(
                radius: BloomRadius.xl,
                child: Column(
                  children: [
                    Text(
                      'Practice Accuracy',
                      style: BloomTypography.labelMd(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${res.scorePercent}%',
                      style: BloomTypography.metricLg(color: cs.secondary)
                          .copyWith(fontSize: 40, height: 1.15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${res.correctCount} / ${res.totalItems} Correct • ${res.formattedDuration}',
                      style: BloomTypography.metricMd(
                        color: cs.onSurfaceVariant,
                      ).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _ScorePill(
                            label: 'Correct',
                            value: '${res.correctCount}',
                            bg: BloomColors.successContainer,
                            fg: BloomColors.onSuccessContainer,
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: _ScorePill(
                            label: 'Incorrect',
                            value: '${res.incorrectCount}',
                            bg: cs.errorContainer,
                            fg: cs.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // First / Latest / Best Attempt Tracking
              if (stats != null) ...[
                const SizedBox(height: BloomSpacing.md),
                BloomCard(
                  padding: const EdgeInsets.all(BloomSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: _AttemptMetric(
                          label: 'First',
                          value: '${stats.firstScore}%',
                        ),
                      ),
                      Expanded(
                        child: _AttemptMetric(
                          label: 'Latest',
                          value: '${stats.latestScore}%',
                        ),
                      ),
                      Expanded(
                        child: _AttemptMetric(
                          label: 'Best',
                          value: '${stats.bestScore}%',
                        ),
                      ),
                      Expanded(
                        child: _AttemptMetric(
                          label: 'Attempts',
                          value: '${stats.attemptCount}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: BloomSpacing.lg),

              // Actions — Unlimited retakes, Share to Profile & Go to Home
              BloomPrimaryButton(
                label: 'Retake Quiz',
                icon: Icons.refresh,
                onPressed: _retakeQuiz,
              ),
              const SizedBox(height: BloomSpacing.md),
              BloomSecondaryButton(
                label: _sharedToProfile
                    ? 'Shared to Profile ✓'
                    : 'Share to Profile',
                icon: _sharedToProfile
                    ? Icons.check_circle_outline
                    : Icons.post_add_rounded,
                onPressed: _sharedToProfile ? null : _openShareToProfileSheet,
              ),
              const SizedBox(height: BloomSpacing.sm),
              BloomSecondaryButton(
                label: 'Go to Home',
                icon: Icons.home_outlined,
                onPressed: () => Navigator.of(context).pop(),
              ),

              const SizedBox(height: BloomSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Answer Explanations',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.headlineMd(color: cs.onSurface),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _showAnswerReview = !_showAnswerReview),
                    child: Text(
                      _showAnswerReview ? 'Hide' : 'Show',
                      style: BloomTypography.labelLg(color: cs.secondary),
                    ),
                  ),
                ],
              ),

              ],
            ),
          ),
        ),
        if (_showAnswerReview)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              0,
              BloomSpacing.pageMargin,
              BloomSpacing.section,
            ),
            sliver: SliverList.builder(
              itemCount: res.questions.length,
              itemBuilder: (context, index) {
                final q = res.questions[index];
                final userIdx = res.selectedAnswers[q.id];
                final isCorrect = userIdx == q.correctIndex;
                final userAnswerText = userIdx != null
                    ? q.choices[userIdx]
                    : 'No answer selected';
                final matchingModule = !isCorrect
                    ? widget.appState.findMatchingModule(q)
                    : null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                  child: BloomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Question ${index + 1}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BloomTypography.labelLg(
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCorrect
                                        ? BloomColors.successContainer
                                        : cs.errorContainer,
                                    borderRadius:
                                        BorderRadius.circular(BloomRadius.full),
                                  ),
                                  child: Text(
                                    isCorrect ? 'Correct' : 'Incorrect',
                                    style: BloomTypography.labelSm(
                                      color: isCorrect
                                          ? BloomColors.onSuccessContainer
                                          : cs.onErrorContainer,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  tooltip: 'Report question',
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () => showReportQuestionSheet(
                                    context: context,
                                    appState: widget.appState,
                                    question: q,
                                  ),
                                  icon: Icon(
                                    Icons.flag_outlined,
                                    size: 16,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Text(
                          q.prompt,
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Text(
                          'Your answer: $userAnswerText',
                          style: BloomTypography.bodyMd(
                            color: isCorrect
                                ? BloomColors.success
                                : cs.error,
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
                            color: cs.surfaceContainerLow,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.sm),
                          ),
                          child: Text(
                            q.rationale,
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 13),
                          ),
                        ),
                        if (matchingModule != null) ...[
                          const SizedBox(height: BloomSpacing.sm),
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(BloomRadius.md),
                            onTap: () => showStudyModuleReader(
                              context: context,
                              appState: widget.appState,
                              module: matchingModule,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.menu_book_outlined,
                                    size: 16,
                                    color: cs.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      widget.appState.tr(
                                        'Read Reviewer: ${matchingModule.title}',
                                        'Basahin ang Reviewer: ${matchingModule.title}',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: BloomTypography.labelMd(
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: cs.onPrimaryContainer,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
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

class _AttemptMetric extends StatelessWidget {
  const _AttemptMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: BloomTypography.metricMd(color: cs.secondary),
        ),
      ],
    );
  }
}
