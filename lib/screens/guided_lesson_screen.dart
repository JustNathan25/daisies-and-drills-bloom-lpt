import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'learn_study_tools_screens.dart';

/// Full-Screen 4-Step Guided Active-Learning Lesson:
/// 1. Understand — Classroom Scenario + Core Concepts
/// 2. Distinguish — Side-by-Side Comparisons + Memory Mnemonic + Common LET Trap
/// 3. Recall — Interactive Flashcard Deck with "Got It" vs "Practice Again" loop
/// 4. Apply — Inline Quick Understanding Checks -> Lesson Mastery Stamp
class GuidedLessonScreen extends StatefulWidget {
  const GuidedLessonScreen({
    super.key,
    required this.appState,
    required this.moduleId,
    required this.fallbackModule,
    required this.topicQs,
    this.onStartQuiz,
  });

  final BloomAppState appState;
  final String moduleId;
  final StudyModule fallbackModule;
  final List<LptQuestion> topicQs;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz;

  @override
  State<GuidedLessonScreen> createState() => _GuidedLessonScreenState();
}

class _GuidedLessonScreenState extends State<GuidedLessonScreen> {
  static const List<String> _stepLabels = [
    'Understand',
    'Distinguish',
    'Recall',
    'Apply',
  ];

  final ScrollController _scrollController = ScrollController();
  int _stepIndex = 0; // 0..3

  // Step 3 Flashcard Deck Queue State
  late List<int> _flashcardQueue;
  final Set<int> _masteredFlashcards = <int>{};
  bool _currentCardFlipped = false;

  // Step 4 Quick Check State
  final Map<int, int> _quickCheckAnswers = <int, int>{};

  StudyModule get _module =>
      widget.appState.moduleById(widget.moduleId) ?? widget.fallbackModule;

  @override
  void initState() {
    super.initState();
    _flashcardQueue = List<int>.generate(_module.flashcards.length, (i) => i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncStepProgress(0);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _syncStepProgress(int step) {
    final mod = _module;
    if (mod.isCompleted) return;
    final target = switch (step) {
      0 => 0.25,
      1 => 0.50,
      2 => 0.75,
      _ => 0.90,
    };
    if (target > mod.progress) {
      widget.appState.updateModuleProgress(mod.id, target);
    }
  }

  void _goToStep(int nextStep) {
    final clamped = nextStep.clamp(0, 3);
    setState(() {
      _stepIndex = clamped;
    });
    _syncStepProgress(clamped);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _rateFlashcard({required bool gotIt}) {
    if (_flashcardQueue.isEmpty) return;
    final currentIdx = _flashcardQueue.first;
    setState(() {
      _flashcardQueue.removeAt(0);
      if (gotIt) {
        _masteredFlashcards.add(currentIdx);
      } else {
        // Loop card back to the end so learner practices it again!
        _flashcardQueue.add(currentIdx);
      }
      _currentCardFlipped = false;
    });
  }

  void _resetFlashcardDeck() {
    setState(() {
      _masteredFlashcards.clear();
      _flashcardQueue =
          List<int>.generate(_module.flashcards.length, (i) => i);
      _currentCardFlipped = false;
    });
  }

  void _completeLesson() {
    widget.appState.updateModuleProgress(_module.id, 1.0);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final module = _module;

        return Scaffold(
          backgroundColor: cs.surface,
          body: Column(
            children: [
              // Minimalist Stitch Top Bar + 4-Segment Step Progress
              Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(
                    bottom: BorderSide(color: cs.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          BloomSpacing.pageMargin,
                          BloomSpacing.md,
                          BloomSpacing.pageMargin,
                          BloomSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _ReaderCircleBtn(
                                  icon: Icons.arrow_back_rounded,
                                  tooltip: 'Back to Learn',
                                  onTap: () => Navigator.of(context).pop(),
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'Lesson Reader',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.titleMd(
                                          color: cs.secondary,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Step ${_stepIndex + 1} of 4 • ${_stepLabels[_stepIndex]}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ).copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                _ReaderCircleBtn(
                                  icon: widget.appState
                                          .noteForModule(module.id)
                                          .isNotEmpty
                                      ? Icons.sticky_note_2_rounded
                                      : Icons.sticky_note_2_outlined,
                                  tooltip: 'My study note',
                                  onTap: () => showEditLessonNoteSheet(
                                    context,
                                    appState: widget.appState,
                                    module: module,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _ReaderCircleBtn(
                                  icon: module.isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  tooltip: module.isSaved
                                      ? 'Remove from saved'
                                      : 'Save for later',
                                  highlighted: module.isSaved,
                                  onTap: () => widget.appState
                                      .toggleModuleSaved(module.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            // 4-Segment Interactive Step Bar
                            Row(
                              children: List.generate(4, (i) {
                                final reached = i <= _stepIndex;
                                return Expanded(
                                  child: Padding(
                                    padding:
                                        EdgeInsets.only(right: i < 3 ? 6 : 0),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _goToStep(i),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: reached
                                                ? BloomColors.primary
                                                : cs.surfaceContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Active Step Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    BloomSpacing.pageMargin,
                    BloomSpacing.lg,
                    BloomSpacing.pageMargin,
                    BloomSpacing.section,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Lesson Title Header (matches Stitch Lesson Reader)
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                ),
                                child: Text(
                                  '${module.subject.shortLabel} • ${module.moduleLabel}',
                                  style: BloomTypography.labelSm(
                                    color: cs.onPrimaryContainer,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                '${module.readMinutes} min read',
                                style: BloomTypography.labelSm(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            module.title,
                            style: BloomTypography.headlineLg(
                              color: cs.secondary,
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.lg),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOutCubic,
                            child: KeyedSubtree(
                              key: ValueKey(_stepIndex),
                              child: switch (_stepIndex) {
                                0 => _buildStepUnderstand(cs, module),
                                1 => _buildStepDistinguish(cs, module),
                                2 => _buildStepRecall(cs, module),
                                _ => _buildStepApply(cs, module),
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom Step Controls (Stitch: Circular Prev + Pill Next / Complete)
              Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: cs.outlineVariant)),
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.pageMargin,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Opacity(
                              opacity: _stepIndex > 0 ? 1.0 : 0.4,
                              child: Material(
                                color: cs.surfaceContainerLowest,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _stepIndex > 0
                                      ? () => _goToStep(_stepIndex - 1)
                                      : null,
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: cs.outlineVariant,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.chevron_left_rounded,
                                      size: 24,
                                      color: cs.secondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: _stepIndex < 3
                                    ? BloomPrimaryButton(
                                        label: 'Next Step',
                                        icon: Icons.arrow_forward_rounded,
                                        onPressed: () =>
                                            _goToStep(_stepIndex + 1),
                                      )
                                    : ElevatedButton.icon(
                                        onPressed: _completeLesson,
                                        icon: const Icon(
                                          Icons.check_circle_rounded,
                                          size: 19,
                                        ),
                                        label: Text(
                                          module.isCompleted
                                              ? 'Done Reviewing'
                                              : 'Complete Lesson',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: cs.secondary,
                                          foregroundColor: cs.onSecondary,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // STEP 1: UNDERSTAND (Classroom Scenario + Core Concepts)
  Widget _buildStepUnderstand(ColorScheme cs, StudyModule module) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Classroom Context Mini-Story
        BloomCard(
          backgroundColor: cs.primaryContainer,
          borderColor: BloomColors.primary,
          radius: BloomRadius.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 18,
                    color: cs.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    module.classroomScenario != null
                        ? 'In the Philippine Classroom'
                        : 'Why This Matters on the LET',
                    style: BloomTypography.labelLg(
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                module.classroomScenario ?? module.summary,
                style: BloomTypography.bodyMd(color: cs.onPrimaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: BloomSpacing.xl),
        Text(
          'Core Concepts & High-Yield Facts',
          style: BloomTypography.headlineMd(color: cs.secondary),
        ),
        const SizedBox(height: 4),
        Text(
          'Read each point carefully before moving to comparisons and flashcards.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: BloomSpacing.md),
        ...module.keyPoints.asMap().entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
            child: BloomCard(
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${entry.key + 1}',
                      style: BloomTypography.labelSm(
                        color: cs.onPrimaryContainer,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: BloomTypography.bodyMd(color: cs.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // STEP 2: DISTINGUISH (Comparisons + Memory Mnemonic + Common LET Trap)
  Widget _buildStepDistinguish(ColorScheme cs, StudyModule module) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Don’t Confuse These!',
          style: BloomTypography.headlineMd(color: cs.secondary),
        ),
        const SizedBox(height: 4),
        Text(
          'LET distractors love swapping similar-sounding terms. Lock in the exact differences below.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: BloomSpacing.md),
        if (module.comparisons.isEmpty)
          BloomCard(
            child: Text(
              module.summary,
              style: BloomTypography.bodyMd(color: cs.onSurface),
            ),
          )
        else
          ...module.comparisons.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.md),
              child: BloomCard(
                radius: BloomRadius.xl,
                padding: const EdgeInsets.all(BloomSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.sm),
                            ),
                            child: Text(
                              row.leftLabel,
                              textAlign: TextAlign.center,
                              style: BloomTypography.labelMd(
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'VS',
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: cs.secondary,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.sm),
                            ),
                            child: Text(
                              row.rightLabel,
                              textAlign: TextAlign.center,
                              style: BloomTypography.labelMd(
                                color: cs.onSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      row.keyDifference,
                      style: BloomTypography.bodyMd(color: cs.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ),

        if (module.mnemonicBody != null) ...[
          const SizedBox(height: BloomSpacing.sm),
          BloomCard(
            backgroundColor: cs.primaryContainer,
            borderColor: BloomColors.primary,
            radius: BloomRadius.xl,
            padding: const EdgeInsets.all(BloomSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 24,
                  color: cs.onPrimaryContainer,
                ),
                const SizedBox(width: BloomSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.mnemonicTitle ?? 'Memory Mnemonic',
                        style: BloomTypography.titleMd(
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.mnemonicBody!,
                        style: BloomTypography.bodyMd(
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        if (module.examTrap != null) ...[
          const SizedBox(height: BloomSpacing.md),
          BloomCard(
            backgroundColor: cs.errorContainer.withValues(alpha: 0.7),
            borderColor: cs.error.withValues(alpha: 0.35),
            radius: BloomRadius.xl,
            padding: const EdgeInsets.all(BloomSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 24,
                  color: cs.onErrorContainer,
                ),
                const SizedBox(width: BloomSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Watch Out: Common LET Trap',
                        style: BloomTypography.titleMd(
                          color: cs.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        module.examTrap!,
                        style: BloomTypography.bodyMd(
                          color: cs.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // STEP 3: RECALL (Interactive Self-Rating Flashcard Deck)
  Widget _buildStepRecall(ColorScheme cs, StudyModule module) {
    final total = module.flashcards.length;
    if (total == 0) {
      return BloomCard(
        child: Text(
          'No flashcards in this module yet — continue to Apply!',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
      );
    }

    final allMastered = _flashcardQueue.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Recall Deck',
              style: BloomTypography.headlineMd(color: cs.secondary),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: allMastered
                    ? BloomColors.successContainer
                    : cs.primaryContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Text(
                '${_masteredFlashcards.length} / $total Mastered',
                style: BloomTypography.labelSm(
                  color: allMastered
                      ? BloomColors.onSuccessContainer
                      : cs.onPrimaryContainer,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Try answering in your head first, then tap the card to flip. Cards marked "Practice Again" loop back!',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: BloomSpacing.lg),

        if (allMastered)
          BloomCard(
            radius: BloomRadius.xl,
            backgroundColor: BloomColors.successContainer,
            borderColor: BloomColors.success.withValues(alpha: 0.45),
            padding: const EdgeInsets.all(BloomSpacing.xl),
            child: Column(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 42,
                  color: BloomColors.success,
                ),
                const SizedBox(height: BloomSpacing.sm),
                Text(
                  'All $total Flashcards Mastered!',
                  style: BloomTypography.headlineMd(
                    color: BloomColors.onSuccessContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Great active recall! Tap "Next: Apply" below to test yourself on 2 quick LET scenarios.',
                  textAlign: TextAlign.center,
                  style: BloomTypography.bodyMd(
                    color: BloomColors.onSuccessContainer,
                  ),
                ),
                const SizedBox(height: BloomSpacing.md),
                TextButton.icon(
                  onPressed: _resetFlashcardDeck,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Replay Flashcards'),
                ),
              ],
            ),
          )
        else ...[
          Builder(
            builder: (context) {
              final cardIdx = _flashcardQueue.first;
              final card = module.flashcards[cardIdx];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BloomCard(
                    radius: BloomRadius.xl,
                    onTap: () => setState(
                      () => _currentCardFlipped = !_currentCardFlipped,
                    ),
                    backgroundColor: _currentCardFlipped
                        ? BloomColors.successContainer
                        : cs.surfaceContainerLowest,
                    borderColor: _currentCardFlipped
                        ? BloomColors.success.withValues(alpha: 0.5)
                        : BloomColors.primary,
                    padding: const EdgeInsets.all(BloomSpacing.xl),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 190),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _currentCardFlipped
                                      ? BloomColors.success
                                      : cs.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                ),
                                child: Text(
                                  _currentCardFlipped
                                      ? 'ANSWER'
                                      : 'PROMPT • ${_flashcardQueue.length} left',
                                  style: BloomTypography.labelSm(
                                    color: _currentCardFlipped
                                        ? Colors.white
                                        : cs.onPrimaryContainer,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Icon(
                                Icons.flip_rounded,
                                size: 20,
                                color: _currentCardFlipped
                                    ? BloomColors.onSuccessContainer
                                    : cs.secondary,
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: BloomSpacing.lg,
                            ),
                            child: Text(
                              _currentCardFlipped ? card.back : card.front,
                              style: _currentCardFlipped
                                  ? BloomTypography.bodyLg(
                                      color: BloomColors.onSuccessContainer,
                                    )
                                  : BloomTypography.headlineMd(
                                      color: cs.secondary,
                                    ),
                            ),
                          ),
                          Text(
                            _currentCardFlipped
                                ? 'Rate how well you remembered it below'
                                : 'Tap anywhere on card to flip',
                            style: BloomTypography.labelSm(
                              color: _currentCardFlipped
                                  ? BloomColors.onSuccessContainer
                                      .withValues(alpha: 0.8)
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  if (_currentCardFlipped)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _rateFlashcard(gotIt: false),
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('Practice Again'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: cs.secondary,
                              side: BorderSide(color: cs.outlineVariant),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.full),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _rateFlashcard(gotIt: true),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Got It!'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BloomColors.success,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.full),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    BloomSecondaryButton(
                      label: 'Reveal Answer',
                      icon: Icons.visibility_outlined,
                      onPressed: () =>
                          setState(() => _currentCardFlipped = true),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  // STEP 4: APPLY (Quick Understanding Check + Topic Drill Launch)
  Widget _buildStepApply(ColorScheme cs, StudyModule module) {
    final checks = module.quickChecks;
    final allAnswered =
        checks.isNotEmpty && _quickCheckAnswers.length == checks.length;
    final correctCount = _quickCheckAnswers.entries
        .where(
          (e) =>
              e.key < checks.length &&
              checks[e.key].correctIndex == e.value,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Apply What You Learned',
          style: BloomTypography.headlineMd(color: cs.secondary),
        ),
        const SizedBox(height: 4),
        Text(
          'Answer these quick LET-style scenarios to lock in mastery before finishing.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: BloomSpacing.md),

        ...checks.asMap().entries.map((entry) {
          final qIdx = entry.key;
          final check = entry.value;
          final pickedIdx = _quickCheckAnswers[qIdx];
          final answered = pickedIdx != null;
          final isCorrect = pickedIdx == check.correctIndex;

          return Padding(
            padding: const EdgeInsets.only(bottom: BloomSpacing.md),
            child: BloomCard(
              radius: BloomRadius.xl,
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scenario ${qIdx + 1}: ${check.prompt}',
                    style: BloomTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  ...check.options.asMap().entries.map((opt) {
                    final oIdx = opt.key;
                    final isPicked = pickedIdx == oIdx;
                    final isRightOpt = answered && oIdx == check.correctIndex;
                    final isWrongPick = answered && isPicked && !isCorrect;

                    Color bg = cs.surfaceContainerLow;
                    Color border = cs.outlineVariant;
                    Color fg = cs.onSurface;
                    if (isRightOpt) {
                      bg = BloomColors.successContainer;
                      border = BloomColors.success;
                      fg = BloomColors.onSuccessContainer;
                    } else if (isWrongPick) {
                      bg = cs.errorContainer;
                      border = cs.error;
                      fg = cs.onErrorContainer;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                        onTap: () => setState(() {
                          _quickCheckAnswers[qIdx] = oIdx;
                        }),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(BloomRadius.md),
                            border: Border.all(color: border),
                          ),
                          child: Text(
                            '${String.fromCharCode(65 + oIdx)}. ${opt.value}',
                            style: BloomTypography.bodyMd(color: fg),
                          ),
                        ),
                      ),
                    );
                  }),
                  if (answered) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? BloomColors.successContainer
                                .withValues(alpha: 0.65)
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.sm),
                      ),
                      child: Text(
                        '${isCorrect ? 'Correct! ' : 'Takeaway: '}${check.rationale}',
                        style: BloomTypography.bodyMd(
                          color: isCorrect
                              ? BloomColors.onSuccessContainer
                              : cs.onPrimaryContainer,
                        ).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),

        if (allAnswered) ...[
          BloomCard(
            radius: BloomRadius.xl,
            backgroundColor: BloomColors.successContainer,
            borderColor: BloomColors.success.withValues(alpha: 0.45),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 32,
                  color: BloomColors.success,
                ),
                const SizedBox(width: BloomSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lesson Ready to Complete! ($correctCount / ${checks.length})',
                        style: BloomTypography.titleMd(
                          color: BloomColors.onSuccessContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "Complete Lesson" below to earn credit, or jump straight into full topic practice.',
                        style: BloomTypography.bodyMd(
                          color: BloomColors.onSuccessContainer,
                        ).copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: BloomSpacing.md),
        ],

        if (widget.onStartQuiz != null && widget.topicQs.isNotEmpty)
          BloomSecondaryButton(
            label:
                'Practice Full ${module.subCategory} (${widget.topicQs.length} items)',
            icon: Icons.quiz_outlined,
            onPressed: () {
              widget.appState.updateModuleProgress(module.id, 1.0);
              Navigator.of(context).pop();
              widget.onStartQuiz!(
                quizKey: 'topic_${module.subCategory}',
                title: '${module.subCategory} Practice',
                subtitle: module.moduleLabel,
                questions: widget.topicQs,
                mode: QuizMode.practice,
                subject: module.subject,
              );
            },
          ),
      ],
    );
  }
}

class _ReaderCircleBtn extends StatelessWidget {
  const _ReaderCircleBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: highlighted
                ? cs.primaryContainer
                : cs.surfaceContainerLowest,
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted ? BloomColors.primary : cs.outlineVariant,
            ),
          ),
          child: Icon(icon, size: 19, color: cs.secondary),
        ),
      ),
    );
  }
}
