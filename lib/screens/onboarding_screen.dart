import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/diagnostic_assessment_selector.dart';
import '../services/let_pathway_resolver.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'share_story_screen.dart';

/// Full checkpoint-persisted new-account onboarding flow (procs once only):
/// Stage 0/1: Combined Animated Bloom LPT Welcome + Nickname prompt
///            (Welcome message blooms in first, then nickname card slides up smoothly)
/// Stage 2: PRC Track & Major selection (tailors warm-up & Share Story badge)
/// Stage 3: "Hello, [Name]! How about a little warm-up exercise?"
/// Stage 4: 5 foundational PRC 2027-relevant questions with instant rationale
///          (if user quits mid-exam, app re-introduces Stage 3 on reopen)
/// Stage 5: Warm-Up Score Page + optional Stitch "Share Story (New-Gen Modern)"
///          -> proceeds to Home Dashboard with darkened Core Feature Spotlight
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.appState,
    required this.onCompleted,
  });

  final BloomAppState appState;
  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _welcomeAnim;

  late final TextEditingController _nameController;
  late int _stage; // 1..5 (0 normalizes to combined Welcome + Name stage)

  // Stage 2: Guided Conditional LET Degree Selection state (no default major!)
  int _degreeStep = 0; // 0=Degree, 1=Curriculum, 2=Specialization, 3=Summary
  LetDegree? _selectedDegree;
  LetCurriculum? _selectedCurriculum;
  String? _selectedSpecialization;

  String? _nameError;
  bool _saving = false;
  DateTime? _lastBackPressedAt;

  // Stage 4: 5-Question Initial Diagnostic Assessment state
  List<LptQuestion> _warmupQuestions = const [];
  final Map<String, int> _warmupAnswers = {};
  int _qIndex = 0;
  int? _selectedOptionIndex;
  int _correctCount = 0;
  DateTime? _warmupStartedAt;
  DiagnosticAssessmentRecord? _diagnosticRecord;

  BloomAppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    _welcomeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    final currentName = appState.learnerName;
    final cleanPrefill = (currentName == 'Future Teacher' || currentName == 'Guro')
        ? ''
        : currentName
            .replaceAll(RegExp(r"[^a-zA-Z0-9 .'\-_]"), '')
            .trim();
    _nameController = TextEditingController(
      text: cleanPrefill.length > 24 ? cleanPrefill.substring(0, 24) : cleanPrefill,
    );

    // Resume cleanly from saved checkpoint (Stage 0/1 share the combined Welcome + Name screen;
    // Stage 4 auto-normalizes to Stage 3 on reload).
    final savedStage = appState.onboardingStage;
    _stage = savedStage <= 1 ? 1 : (savedStage == 4 ? 3 : savedStage.clamp(1, 5));
    _correctCount = appState.warmupScoreCorrect;
    _diagnosticRecord = appState.initialDiagnosticResult;

    // Pre-hydrate degree state only if the user already confirmed Stage 2 previously
    if (_stage >= 3) {
      _selectedDegree = LetDegree.fromStorageCode(appState.educationCourse);
      _selectedCurriculum = LetCurriculum.fromStorageCode(appState.curriculumCode);
      final savedMajor = appState.major.trim();
      if (savedMajor.isNotEmpty &&
          savedMajor != 'Generalist' &&
          savedMajor != 'Pending Clarification') {
        _selectedSpecialization = savedMajor;
      }
    }

    if (_stage == 1) {
      if (appState.reducedMotion) {
        _welcomeAnim.value = 1.0;
      } else {
        _welcomeAnim.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _welcomeAnim.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String get _displayName {
    final typed = _nameController.text.trim();
    if (typed.isNotEmpty) return typed;
    if (appState.learnerName != 'Future Teacher' &&
        appState.learnerName != 'Guro') {
      return appState.learnerName;
    }
    return 'Future LPT';
  }

  Future<void> _submitName() async {
    final cleaned = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) {
      setState(() => _nameError = 'Please enter your name or nickname.');
      return;
    }
    setState(() => _nameError = null);
    FocusScope.of(context).unfocus();
    await appState.saveOnboardingCheckpoint(
      stage: 2,
      learnerName: cleaned,
    );
    if (!mounted) return;
    setState(() => _stage = 2);
  }

  LetExamPathwayAssignment get _resolvedPathway => LetPathwayResolver.resolve(
        degree: _selectedDegree ?? LetDegree.otherNotSure,
        curriculum: _selectedCurriculum,
        specialization: _selectedSpecialization,
      );

  void _onSelectDegree(LetDegree degree) {
    setState(() {
      if (_selectedDegree != degree) {
        _selectedDegree = degree;
        _selectedCurriculum = null;
        _selectedSpecialization = null;
      }
      if (LetPathwayResolver.needsCurriculumStep(degree)) {
        _degreeStep = 1;
      } else {
        _degreeStep = 3;
      }
    });
  }

  void _onSelectCurriculum(LetCurriculum curriculum) {
    final degree = _selectedDegree;
    if (degree == null) return;
    setState(() {
      if (_selectedCurriculum != curriculum) {
        _selectedCurriculum = curriculum;
        _selectedSpecialization = null;
      }
      if (LetPathwayResolver.needsSpecializationStep(degree, curriculum)) {
        _degreeStep = 2;
      } else {
        _degreeStep = 3;
      }
    });
  }

  void _onSelectSpecialization(String specialization) {
    setState(() {
      _selectedSpecialization = specialization;
      _degreeStep = 3;
    });
  }

  void _stepBackDegreeFlow() {
    final degree = _selectedDegree;
    setState(() {
      if (_degreeStep == 3) {
        if (degree != null &&
            LetPathwayResolver.needsSpecializationStep(
              degree,
              _selectedCurriculum,
            )) {
          _degreeStep = 2;
        } else if (degree != null &&
            LetPathwayResolver.needsCurriculumStep(degree)) {
          _degreeStep = 1;
        } else {
          _degreeStep = 0;
        }
      } else if (_degreeStep == 2) {
        if (degree != null && LetPathwayResolver.needsCurriculumStep(degree)) {
          _degreeStep = 1;
        } else {
          _degreeStep = 0;
        }
      } else if (_degreeStep == 1) {
        _degreeStep = 0;
      }
    });
  }

  Future<void> _confirmPathway() async {
    final assignment = _resolvedPathway;
    await appState.applyExamPathway(assignment, stage: 3);
    if (!mounted) return;
    setState(() => _stage = 3);
  }

  /// Selects 5 balanced introductory questions strictly according to the
  /// learner's Stage 2 LET examination pathway via [DiagnosticAssessmentSelector].
  List<LptQuestion> _buildDiagnosticQuestions() {
    return DiagnosticAssessmentSelector.selectQuestions(
      pathway: _resolvedPathway,
      availableQuestions: appState.allQuestions,
    );
  }

  Future<void> _startWarmupExam() async {
    final questions = _buildDiagnosticQuestions();
    await appState.saveOnboardingCheckpoint(stage: 4);
    if (!mounted) return;
    setState(() {
      _warmupQuestions = questions;
      _warmupAnswers.clear();
      _qIndex = 0;
      _selectedOptionIndex = null;
      _correctCount = 0;
      _warmupStartedAt = DateTime.now();
      _stage = 4;
    });
  }

  Future<void> _advanceWarmupQuestion() async {
    if (_selectedOptionIndex == null) return;
    final q = _warmupQuestions[_qIndex];
    _warmupAnswers[q.id] = _selectedOptionIndex!;
    final isCorrect = _selectedOptionIndex == q.correctIndex;
    final nextCorrect = _correctCount + (isCorrect ? 1 : 0);

    if (_qIndex + 1 < _warmupQuestions.length) {
      setState(() {
        _correctCount = nextCorrect;
        _qIndex++;
        _selectedOptionIndex = null;
      });
      return;
    }

    // Finished all 5 diagnostic questions -> build record, log session, persist offline-first
    final duration = _warmupStartedAt != null
        ? DateTime.now().difference(_warmupStartedAt!)
        : const Duration(seconds: 90);
    final pathway = _resolvedPathway;
    final record = DiagnosticAssessmentSelector.buildRecord(
      pathway: pathway,
      questions: _warmupQuestions,
      selectedAnswers: _warmupAnswers,
    );

    appState.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'initial_diagnostic',
        title: 'Initial Diagnostic Assessment',
        subtitle: pathway.pathwayTitle,
        mode: QuizMode.practice,
        questions: _warmupQuestions,
        selectedAnswers: Map<String, int>.from(_warmupAnswers),
        duration: duration,
      ),
    );

    await appState.saveInitialDiagnosticResult(record);

    if (!mounted) return;
    setState(() {
      _correctCount = record.correctCount;
      _diagnosticRecord = record;
      _stage = 5;
    });
  }

  void _openShareStory() {
    final rec = _diagnosticRecord ?? appState.initialDiagnosticResult;
    final total = rec?.totalItems ?? (appState.warmupScoreTotal > 0 ? appState.warmupScoreTotal : 5);
    final correct = rec?.correctCount ?? _correctCount;
    final percent = total == 0 ? 0 : ((correct / total) * 100).round();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShareStoryScreen(
          appState: appState,
          drillLabel: 'Initial Diagnostic Assessment',
          subtitle: rec?.pathwayTitle ?? _resolvedPathway.pathwayTitle,
          scorePercent: percent,
          correctCount: correct,
          totalItems: total,
        ),
      ),
    );
  }

  void _openReviewMistakesSheet(
    DiagnosticAssessmentRecord record, {
    bool reviewAll = false,
  }) {
    final targetIds =
        reviewAll ? record.questionIds : record.missedQuestionIds;
    final questions = _warmupQuestions.isNotEmpty
        ? _warmupQuestions
            .where((q) => targetIds.contains(q.id))
            .toList(growable: false)
        : appState.questionsByIdsAnyPool(targetIds);
    const letters = ['A', 'B', 'C', 'D'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final cs = Theme.of(sheetContext).colorScheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BloomSpacing.lg,
                      BloomSpacing.md,
                      BloomSpacing.sm,
                      BloomSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reviewAll
                                    ? 'Review All Explanations'
                                    : 'Review My Mistakes',
                                style: BloomTypography.headlineMd(
                                  color: cs.secondary,
                                ),
                              ),
                              Text(
                                reviewAll
                                    ? '${questions.length} introductory items'
                                    : '${questions.length} ${questions.length == 1 ? 'question' : 'questions'} to strengthen',
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: Icon(Icons.close_rounded, color: cs.secondary),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: questions.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(BloomSpacing.xl),
                              child: Text(
                                'No missed questions to review.',
                                style: BloomTypography.bodyLg(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.all(BloomSpacing.lg),
                            itemCount: questions.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: BloomSpacing.md),
                            itemBuilder: (_, idx) {
                              final q = questions[idx];
                              final pickedIdx = record.selectedAnswers[q.id];
                              final pickedText = (pickedIdx != null &&
                                      pickedIdx >= 0 &&
                                      pickedIdx < q.choices.length)
                                  ? '${letters[pickedIdx]}. ${q.choices[pickedIdx]}'
                                  : 'Not answered';
                              final correctText =
                                  '${letters[q.correctIndex]}. ${q.choices[q.correctIndex]}';
                              final isCorrect = pickedIdx == q.correctIndex;

                              return BloomCard(
                                radius: BloomRadius.xl,
                                padding: const EdgeInsets.all(BloomSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            DiagnosticAssessmentSelector
                                                .componentLabelFor(
                                              q,
                                              _resolvedPathway,
                                            ),
                                            style: BloomTypography.labelSm(
                                              color: cs.onPrimaryContainer,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.surfaceContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            q.topic,
                                            style: BloomTypography.labelSm(
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: BloomSpacing.sm),
                                    Text(
                                      q.prompt,
                                      style: BloomTypography.titleMd(
                                        color: cs.onSurface,
                                      ).copyWith(height: 1.35),
                                    ),
                                    const SizedBox(height: BloomSpacing.md),
                                    if (!isCorrect) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(
                                          BloomSpacing.sm,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.errorContainer,
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.md,
                                          ),
                                        ),
                                        child: Text(
                                          'Your answer: $pickedText',
                                          style: BloomTypography.bodyMd(
                                            color: cs.onErrorContainer,
                                          ).copyWith(fontSize: 13),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(
                                        BloomSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: BloomColors.successContainer,
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.md,
                                        ),
                                      ),
                                      child: Text(
                                        'Correct answer: $correctText',
                                        style: BloomTypography.bodyMd(
                                          color: BloomColors.onSuccessContainer,
                                        ).copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: BloomSpacing.sm),
                                    Text(
                                      'Explanation',
                                      style: BloomTypography.labelMd(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      q.rationale,
                                      style: BloomTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ).copyWith(fontSize: 13, height: 1.4),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Topic & Competency: ${q.subCategory} — ${q.topic}',
                                      style: BloomTypography.labelSm(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BloomSpacing.lg,
                      BloomSpacing.sm,
                      BloomSpacing.lg,
                      BloomSpacing.lg,
                    ),
                    child: BloomPrimaryButton(
                      label: 'Done Reviewing',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _enterHomeWithTour() async {
    if (_saving) return;
    setState(() => _saving = true);
    await appState.finishOnboardingIntoHomeTour();
    if (!mounted) return;
    widget.onCompleted();
  }

  void _handleSystemBack() {
    if (_stage == 2) {
      if (_degreeStep > 0) {
        _stepBackDegreeFlow();
        return;
      }
      setState(() => _stage = 1);
      return;
    }
    if (_stage == 3) {
      setState(() {
        _stage = 2;
        _degreeStep = 3;
      });
      return;
    }
    final now = DateTime.now();
    if (_lastBackPressedAt != null &&
        now.difference(_lastBackPressedAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressedAt = now;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              child: switch (_stage) {
                0 || 1 => _buildWelcomeAndNameStage(cs),
                2 => _buildTrackStage(cs),
                3 => _buildWarmupIntroStage(cs),
                4 => _buildWarmupExamStage(cs),
                _ => _buildScoreStage(cs),
              },
            ),
          ),
        ),
      ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 1 (Combined): Animated Bloom LPT Welcome + Nickname Input
  // Welcome blooms in first (0..700ms), then the name card glides up smoothly.
  // ---------------------------------------------------------------------------
  Widget _buildWelcomeAndNameStage(ColorScheme cs) {
    return SingleChildScrollView(
      key: const ValueKey('stage_1_welcome_name'),
      padding: const EdgeInsets.all(BloomSpacing.xl),
      child: AnimatedBuilder(
        animation: _welcomeAnim,
        builder: (context, _) {
          final t = _welcomeAnim.value;
          final bloomScale = Curves.easeOutBack.transform(
            (t * 2.4).clamp(0.0, 1.0),
          );
          final welcomeOpacity = Curves.easeOut.transform(
            ((t - 0.10) * 2.8).clamp(0.0, 1.0),
          );
          final nameReveal = Curves.easeOutCubic.transform(
            ((t - 0.42) / 0.58).clamp(0.0, 1.0),
          );
          final petalSpin = t * math.pi * 0.45;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StageProgressBar(step: 1, totalSteps: 4),
              const SizedBox(height: BloomSpacing.lg),

              // 1. Animated Welcome Header (shows first)
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 136 + (t * 10),
                      height: 136 + (t * 10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: BloomColors.primary.withValues(alpha: 0.16),
                      ),
                    ),
                    Transform.rotate(
                      angle: petalSpin,
                      child: SizedBox(
                        width: 116,
                        height: 116,
                        child: CustomPaint(
                          painter: _WelcomeDaisyAuraPainter(),
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: bloomScale.clamp(0.6, 1.05),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cs.surfaceContainerLowest,
                          border: Border.all(
                            color: BloomColors.primary,
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  BloomColors.secondary.withValues(alpha: 0.14),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/app_logo.jpg',
                            fit: BoxFit.cover,
                            cacheWidth: 200,
                            cacheHeight: 200,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BloomSpacing.md),
              Opacity(
                opacity: welcomeOpacity,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Text(
                        'PRC LET 2027 COMPANION',
                        style: BloomTypography.labelSm(
                          color: cs.onPrimaryContainer,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      'Welcome to Bloom LPT',
                      textAlign: TextAlign.center,
                      style: BloomTypography.headlineLg(color: cs.secondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Grow your confidence one drill at a time.',
                      textAlign: TextAlign.center,
                      style: BloomTypography.bodyMd(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: BloomSpacing.xl),

              // 2. Smoothly Revealed Nickname Card (glides up right below Welcome)
              Opacity(
                opacity: nameReveal,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - nameReveal)),
                  child: IgnorePointer(
                    ignoring: nameReveal < 0.4,
                    child: BloomCard(
                      radius: BloomRadius.xl,
                      padding: const EdgeInsets.all(BloomSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cs.primaryContainer,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.waving_hand_rounded,
                                  size: 20,
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.sm),
                              Expanded(
                                child: Text(
                                  'How should we call our future LPT?',
                                  style: BloomTypography.titleLg(
                                    color: cs.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: BloomSpacing.xs),
                          Text(
                            'Enter your first name or favorite nickname (up to 24 characters).',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.md),
                          TextField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r"[a-zA-Z0-9 .'\-_]"),
                              ),
                              LengthLimitingTextInputFormatter(24),
                            ],
                            onChanged: (_) {
                              if (_nameError != null) {
                                setState(() => _nameError = null);
                              }
                            },
                            onSubmitted: (_) => _submitName(),
                            style: BloomTypography.bodyLg(color: cs.onSurface),
                            decoration: InputDecoration(
                              hintText: "e.g., Maria, Ma'am Ana, Teacher Jay",
                              errorText: _nameError,
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: cs.secondary,
                              ),
                              filled: true,
                              fillColor: cs.surfaceContainerLowest,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.lg),
                                borderSide: BorderSide(
                                  color: cs.outlineVariant,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.lg),
                                borderSide: BorderSide(
                                  color: cs.outlineVariant,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.lg),
                                borderSide: const BorderSide(
                                  color: BloomColors.primary,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.lg),
                          BloomPrimaryButton(
                            label: 'Continue',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _submitName,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 2: Guided Conditional LET Degree Selection (PRC Res. 2053(A), s. 2025)
  // Step 1: Select Degree -> Step 2: Curriculum (conditional)
  // -> Step 3: Major/Specialization (conditional) -> Step 4: Summary (Edit/Confirm)
  // ---------------------------------------------------------------------------
  Widget _buildTrackStage(ColorScheme cs) {
    final degree = _selectedDegree;
    final hasCurr =
        degree != null && LetPathwayResolver.needsCurriculumStep(degree);
    final hasSpec = degree != null &&
        LetPathwayResolver.needsSpecializationStep(degree, _selectedCurriculum);

    // Dynamic sub-step progress label for clarity
    final totalSubSteps = 2 + (hasCurr ? 1 : 0) + (hasSpec ? 1 : 0);
    final currentSubStep = switch (_degreeStep) {
      0 => 1,
      1 => 2,
      2 => hasCurr ? 3 : 2,
      _ => totalSubSteps,
    };

    return Column(
      key: const ValueKey('stage_2_track'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.lg,
            BloomSpacing.xl,
            0,
          ),
          child: Column(
            children: [
              _StageProgressBar(step: 2, totalSteps: 4),
              const SizedBox(height: BloomSpacing.sm),
              Row(
                children: [
                  if (_degreeStep > 0)
                    InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: _stepBackDegreeFlow,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_rounded,
                              size: 16,
                              color: cs.secondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Back',
                              style: BloomTypography.labelMd(
                                color: cs.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Text(
                      'Hello, $_displayName!',
                      style: BloomTypography.labelLg(
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      'Question $currentSubStep of $totalSubSteps',
                      style: BloomTypography.labelSm(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: switch (_degreeStep) {
              0 => _buildDegreeStep1(cs),
              1 => _buildCurriculumStep2(cs),
              2 => _buildSpecializationStep3(cs),
              _ => _buildSelectionSummaryStep4(cs),
            },
          ),
        ),
      ],
    );
  }

  /// STEP 1 — Select Degree (exact 9 options, acronym + full name at ~60% opacity)
  Widget _buildDegreeStep1(ColorScheme cs) {
    return SingleChildScrollView(
      key: const ValueKey('degree_step_1'),
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.xl,
        BloomSpacing.md,
        BloomSpacing.xl,
        BloomSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select your education degree',
            style: BloomTypography.headlineLg(color: cs.secondary),
          ),
          const SizedBox(height: BloomSpacing.xs),
          Text(
            'Choose the degree you graduated from (or are taking) so we can match your official PRC LET examination pathway.',
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.lg),
          for (final d in LetDegree.values) ...[
            _TrackOptionCard(
              title: d.acronym,
              subtitle: d.fullName,
              subtitleOpacity: 0.60,
              selected: _selectedDegree == d,
              onTap: () => _onSelectDegree(d),
            ),
            const SizedBox(height: BloomSpacing.sm),
          ],
        ],
      ),
    );
  }

  /// STEP 2 — Curriculum (shown ONLY for BEEd, BSEd, BTLEd)
  Widget _buildCurriculumStep2(ColorScheme cs) {
    final degree = _selectedDegree ?? LetDegree.beed;
    return SingleChildScrollView(
      key: ValueKey('degree_step_2_${degree.storageCode}'),
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.xl,
        BloomSpacing.md,
        BloomSpacing.xl,
        BloomSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(BloomRadius.full),
            ),
            child: Text(
              '${degree.acronym} • ${degree.fullName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BloomTypography.labelSm(
                color: cs.onPrimaryContainer,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: BloomSpacing.md),
          Text(
            'Which curriculum did you graduate under?',
            style: BloomTypography.headlineLg(color: cs.secondary),
          ),
          const SizedBox(height: BloomSpacing.xs),
          Text(
            'Under PRC guidelines, old and current curricula can follow different specialization pathways. If you are unsure, we will not guess.',
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.lg),
          for (final curr in LetCurriculum.values) ...[
            _TrackOptionCard(
              title: curr.label,
              subtitle: curr.subtitle,
              subtitleOpacity: 0.68,
              selected: _selectedCurriculum == curr,
              onTap: () => _onSelectCurriculum(curr),
            ),
            const SizedBox(height: BloomSpacing.md),
          ],
        ],
      ),
    );
  }

  /// STEP 3 — Major / Specialization (shown ONLY when applicable)
  Widget _buildSpecializationStep3(ColorScheme cs) {
    final degree = _selectedDegree ?? LetDegree.bsed;
    final options =
        LetPathwayResolver.specializationsFor(degree, _selectedCurriculum);
    final currLabel = _selectedCurriculum?.label;

    return SingleChildScrollView(
      key: ValueKey(
        'degree_step_3_${degree.storageCode}_${_selectedCurriculum?.storageCode}',
      ),
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.xl,
        BloomSpacing.md,
        BloomSpacing.xl,
        BloomSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(BloomRadius.full),
            ),
            child: Text(
              currLabel != null
                  ? '${degree.acronym} • $currLabel'
                  : degree.acronym,
              style: BloomTypography.labelSm(
                color: cs.onPrimaryContainer,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: BloomSpacing.md),
          Text(
            'Select your Major / Specialization',
            style: BloomTypography.headlineLg(color: cs.secondary),
          ),
          const SizedBox(height: BloomSpacing.xs),
          Text(
            'Only specializations applicable to your degree and curriculum are shown.',
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.lg),
          for (final spec in options) ...[
            _TrackOptionCard(
              title: spec,
              subtitle: degree == LetDegree.beed
                  ? 'BEEd Old-Curriculum Pathway'
                  : '${degree.acronym} Area of Specialization',
              subtitleOpacity: 0.60,
              selected: _selectedSpecialization == spec,
              onTap: () => _onSelectSpecialization(spec),
            ),
            const SizedBox(height: BloomSpacing.sm),
          ],
        ],
      ),
    );
  }

  /// STEP 4 — Selection Summary (with Edit & Confirm)
  Widget _buildSelectionSummaryStep4(ColorScheme cs) {
    final assignment = _resolvedPathway;
    return Column(
      key: const ValueKey('degree_step_4_summary'),
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.xl,
              BloomSpacing.md,
              BloomSpacing.xl,
              BloomSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confirm your LET pathway',
                  style: BloomTypography.headlineLg(color: cs.secondary),
                ),
                const SizedBox(height: BloomSpacing.xs),
                Text(
                  'Review your assigned PRC examination coverage before starting your warm-up.',
                  style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: BloomSpacing.lg),

                BloomCard(
                  radius: BloomRadius.xl,
                  padding: const EdgeInsets.all(BloomSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryRow(
                        label: 'Degree',
                        value: assignment.degree.acronym,
                        subValue: assignment.degree.fullName,
                      ),
                      if (assignment.curriculum != null) ...[
                        const Divider(height: 22),
                        _SummaryRow(
                          label: 'Curriculum',
                          value: assignment.curriculum!.label,
                        ),
                      ],
                      if (assignment.displaySpecialization != null) ...[
                        const Divider(height: 22),
                        _SummaryRow(
                          label: 'Major / Specialization',
                          value: assignment.displaySpecialization!,
                        ),
                      ],
                      const Divider(height: 22),
                      _SummaryRow(
                        label: 'Assigned Examination Pathway',
                        value: assignment.pathwayTitle,
                      ),
                      const Divider(height: 22),
                      Text(
                        'Applicable Examination Components',
                        style: BloomTypography.labelSm(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      for (final comp in assignment.components)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: BloomColors.success,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  comp,
                                  style: BloomTypography.bodyMd(
                                    color: cs.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                if (assignment.needsClarification &&
                    assignment.clarificationNote != null) ...[
                  const SizedBox(height: BloomSpacing.md),
                  BloomCard(
                    radius: BloomRadius.lg,
                    backgroundColor: cs.primaryContainer,
                    borderColor: BloomColors.primary,
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: cs.onPrimaryContainer,
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Flagged for Clarification',
                                style: BloomTypography.labelLg(
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                assignment.clarificationNote!,
                                style: BloomTypography.bodyMd(
                                  color: cs.onPrimaryContainer,
                                ).copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (assignment.needsContentBankReview &&
                    assignment.contentReviewNote != null) ...[
                  const SizedBox(height: BloomSpacing.md),
                  BloomCard(
                    radius: BloomRadius.lg,
                    backgroundColor: cs.surfaceContainerLow,
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: cs.secondary,
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: Text(
                            assignment.contentReviewNote!,
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 13),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.sm,
            BloomSpacing.xl,
            BloomSpacing.xl,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: BloomSecondaryButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onPressed: () => setState(() => _degreeStep = 0),
                ),
              ),
              const SizedBox(width: BloomSpacing.md),
              Expanded(
                flex: 3,
                child: BloomPrimaryButton(
                  label: 'Confirm',
                  icon: Icons.check_rounded,
                  onPressed: _confirmPathway,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 3: Diagnostic Assessment Introduction
  // ---------------------------------------------------------------------------
  Widget _buildWarmupIntroStage(ColorScheme cs) {
    final pathwayTitle = _selectedDegree != null
        ? _resolvedPathway.pathwayTitle
        : appState.trackSummary;

    return Padding(
      key: const ValueKey('stage_3_diagnostic_intro'),
      padding: const EdgeInsets.all(BloomSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StageProgressBar(step: 3, totalSteps: 4),
          const SizedBox(height: BloomSpacing.lg),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      'YOUR STARTING POINT',
                      style: BloomTypography.labelSm(
                        color: cs.onPrimaryContainer,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Text(
                    "Let's discover what you already know!",
                    style: BloomTypography.displayLgMobile(color: cs.secondary),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(
                    'Before beginning your review journey, answer a few questions based on your selected LET examination pathway ($pathwayTitle).',
                    style: BloomTypography.bodyLg(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.lg),

                  // Quick 5 Questions / ~3 Minutes summary card
                  BloomCard(
                    radius: BloomRadius.xl,
                    padding: const EdgeInsets.all(BloomSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _InfoBullet(
                          icon: Icons.quiz_outlined,
                          title: '5 Questions',
                          subtitle: 'Practice questions',
                        ),
                        const Divider(height: 20),
                        const _InfoBullet(
                          icon: Icons.schedule_rounded,
                          title: 'Approximately 3 minutes',
                          subtitle: 'Estimated time',
                        ),
                        const Divider(height: 22),
                        Text(
                          "What you'll get:",
                          style: BloomTypography.titleMd(color: cs.secondary),
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        for (final benefit in const [
                          'An initial indication of your current knowledge.',
                          'Explanations to help you understand the correct answers.',
                          'A starting point for your personalized review journey.',
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: BloomColors.success,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    benefit,
                                    style: BloomTypography.bodyMd(
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),

                  // Short, honest introductory disclaimer
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Note: This is an introductory practice assessment, not an official LET examination or a reliable prediction of your likelihood of passing.',
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ).copyWith(height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BloomSpacing.md),
          BloomPrimaryButton(
            label: 'Start Assessment',
            icon: Icons.play_arrow_rounded,
            onPressed: _startWarmupExam,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 4: Five-Question Initial Diagnostic Assessment
  // ---------------------------------------------------------------------------
  Widget _buildWarmupExamStage(ColorScheme cs) {
    if (_warmupQuestions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: BloomColors.primary),
      );
    }

    final q = _warmupQuestions[_qIndex];
    final answered = _selectedOptionIndex != null;
    final isLast = _qIndex == _warmupQuestions.length - 1;
    final componentLabel =
        DiagnosticAssessmentSelector.componentLabelFor(q, _resolvedPathway);
    const letters = ['A', 'B', 'C', 'D'];

    return Column(
      key: ValueKey('stage_4_q_$_qIndex'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Compact Diagnostic Header
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.md,
            BloomSpacing.pageMargin,
            BloomSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Text(
                        'Initial Assessment • $componentLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BloomTypography.labelSm(
                          color: cs.onPrimaryContainer,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Question ${_qIndex + 1} of ${_warmupQuestions.length}',
                    style: BloomTypography.metricMd(color: cs.secondary)
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              BloomProgressBar(
                value: (_qIndex + 1) / _warmupQuestions.length,
                height: 7,
                fillColor: BloomColors.primary,
              ),
            ],
          ),
        ),

        // Question, Options & Instant Explanation
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.sm,
              BloomSpacing.pageMargin,
              BloomSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_qIndex == 0 && !answered) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 16,
                          color: cs.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tap an answer to see the explanation right away.',
                            style: BloomTypography.labelSm(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${q.subCategory} • ${q.topic}',
                        style: BloomTypography.labelSm(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      Text(
                        q.prompt,
                        style: BloomTypography.titleLg(color: cs.onSurface)
                            .copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BloomSpacing.md),
                for (var i = 0; i < q.choices.length; i++) ...[
                  _WarmupOptionTile(
                    letter: i < letters.length ? letters[i] : '${i + 1}',
                    text: q.choices[i],
                    answered: answered,
                    isSelected: _selectedOptionIndex == i,
                    isCorrectOption: i == q.correctIndex,
                    onTap: answered
                        ? null
                        : () => setState(() => _selectedOptionIndex = i),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                ],
                if (answered) ...[
                  const SizedBox(height: BloomSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(BloomSpacing.md),
                    decoration: BoxDecoration(
                      color: _selectedOptionIndex == q.correctIndex
                          ? BloomColors.successContainer
                          : BloomColors.errorContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _selectedOptionIndex == q.correctIndex
                                  ? Icons.check_circle_rounded
                                  : Icons.info_outline_rounded,
                              size: 18,
                              color: _selectedOptionIndex == q.correctIndex
                                  ? BloomColors.onSuccessContainer
                                  : BloomColors.onErrorContainer,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedOptionIndex == q.correctIndex
                                  ? 'Correct!'
                                  : 'Correct Answer: ${letters[q.correctIndex]}',
                              style: BloomTypography.titleMd(
                                color: _selectedOptionIndex == q.correctIndex
                                    ? BloomColors.onSuccessContainer
                                    : BloomColors.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          q.rationale,
                          style: BloomTypography.bodyMd(
                            color: _selectedOptionIndex == q.correctIndex
                                ? BloomColors.onSuccessContainer
                                : BloomColors.onErrorContainer,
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

        // Sticky Next / View Results Button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.lg,
          ),
          child: BloomPrimaryButton(
            label: isLast ? 'View My Results' : 'Next Question',
            icon: isLast
                ? Icons.assessment_outlined
                : Icons.arrow_forward_rounded,
            onPressed: answered ? _advanceWarmupQuestion : null,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 5: Diagnostic Results (Accurate Quiz Accuracy — Zero Readiness Claims)
  // ---------------------------------------------------------------------------
  Widget _buildScoreStage(ColorScheme cs) {
    final record = _diagnosticRecord ?? appState.initialDiagnosticResult;
    final total = record?.totalItems ??
        (appState.warmupScoreTotal > 0 ? appState.warmupScoreTotal : 5);
    final correct = record?.correctCount ?? _correctCount;
    final missedCount = record?.missedQuestionIds.length ?? (total - correct);
    final hasMistakes = missedCount > 0 && record != null;

    final String headline;
    if (correct >= total && total > 0) {
      headline = 'Strong start, $_displayName!';
    } else if (correct >= 3) {
      headline = 'Good starting point!';
    } else {
      headline = 'Great first step, $_displayName!';
    }

    final missedTopics = record?.missedTopics ?? const <String>[];
    final String opportunityCopy;
    if (missedTopics.isEmpty && missedCount == 0) {
      opportunityCopy =
          'You answered all $total introductory questions correctly! Continue to your study dashboard to explore broader topics across your pathway.';
    } else if (missedTopics.length == 1) {
      opportunityCopy =
          'Your missed question was related to ${missedTopics.first}. Take a moment to review the explanation and strengthen your understanding before moving on to your next practice activity.';
    } else if (missedTopics.isNotEmpty) {
      final joined = missedTopics.take(2).join(' and ');
      final extra =
          missedTopics.length > 2 ? ' (+${missedTopics.length - 2} more)' : '';
      opportunityCopy =
          'Your missed questions were related to $joined$extra. Take a moment to review the explanations and strengthen your understanding before moving on to your next practice activity.';
    } else {
      opportunityCopy =
          'Review the explanations for the questions you missed to build a stronger foundation before your next practice session.';
    }

    return Padding(
      key: const ValueKey('stage_5_diagnostic_results'),
      padding: const EdgeInsets.all(BloomSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StageProgressBar(step: 4, totalSteps: 4),
          const SizedBox(height: BloomSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Text(
                        'ASSESSMENT COMPLETED',
                        style: BloomTypography.labelSm(
                          color: cs.onPrimaryContainer,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Center(
                    child: Text(
                      '$correct / $total',
                      style: BloomTypography.displayLgMobile(color: cs.secondary)
                          .copyWith(fontSize: 44, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: BloomTypography.headlineMd(color: cs.secondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You answered $correct out of $total questions correctly.',
                    textAlign: TextAlign.center,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.lg),

                  // Dynamic Component Breakdown (only components represented)
                  if (record != null &&
                      record.componentBreakdown.isNotEmpty) ...[
                    BloomCard(
                      radius: BloomRadius.xl,
                      padding: const EdgeInsets.all(BloomSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your initial assessment',
                            style: BloomTypography.titleMd(color: cs.secondary),
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          for (final comp in record.componentBreakdown)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      comp.label,
                                      style: BloomTypography.bodyMd(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${comp.correct}/${comp.total}',
                                    style: BloomTypography.metricMd(
                                      color: cs.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Topic Mastery & Exam Readiness',
                                  style: BloomTypography.labelSm(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Text(
                                'Not enough data yet',
                                style: BloomTypography.labelSm(
                                  color: cs.onSurfaceVariant,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                  ],

                  // Next Learning Opportunity Card
                  BloomCard(
                    radius: BloomRadius.xl,
                    backgroundColor: cs.surfaceContainerLow,
                    padding: const EdgeInsets.all(BloomSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: cs.secondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Your next learning opportunity',
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.xs),
                        Text(
                          opportunityCopy,
                          style: BloomTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ).copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BloomSpacing.md),

          // Primary & Secondary CTAs
          if (hasMistakes) ...[
            BloomPrimaryButton(
              label: 'Review My Mistakes',
              icon: Icons.menu_book_outlined,
              onPressed: () => _openReviewMistakesSheet(record),
            ),
            const SizedBox(height: BloomSpacing.sm),
            BloomSecondaryButton(
              label: _saving ? 'Opening Dashboard...' : 'Go to My Study Dashboard',
              icon: Icons.arrow_forward_rounded,
              onPressed: _saving ? null : _enterHomeWithTour,
            ),
          ] else ...[
            BloomPrimaryButton(
              label: _saving ? 'Opening Dashboard...' : 'Go to My Study Dashboard',
              icon: Icons.arrow_forward_rounded,
              onPressed: _saving ? null : _enterHomeWithTour,
            ),
            if (record != null) ...[
              const SizedBox(height: BloomSpacing.sm),
              BloomSecondaryButton(
                label: 'Review Explanations',
                icon: Icons.menu_book_outlined,
                onPressed: () =>
                    _openReviewMistakesSheet(record, reviewAll: true),
              ),
            ],
          ],
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: _openShareStory,
              icon: Icon(Icons.auto_awesome, size: 16, color: cs.onSurfaceVariant),
              label: Text(
                'Share Initial Assessment (Optional)',
                style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageProgressBar extends StatelessWidget {
  const _StageProgressBar({required this.step, required this.totalSteps});

  final int step;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          'Step $step of $totalSteps',
          style: BloomTypography.metricMd(color: cs.secondary)
              .copyWith(fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(BloomRadius.full),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 6,
            backgroundColor: cs.surfaceContainer,
            valueColor: const AlwaysStoppedAnimation<Color>(
              BloomColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeDaisyAuraPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = BloomColors.primary.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 12; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * (math.pi / 6));
      final rect = Rect.fromCenter(
        center: Offset(0, -size.height * 0.42),
        width: 14,
        height: 26,
      );
      canvas.drawOval(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrackOptionCard extends StatelessWidget {
  const _TrackOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.subtitleOpacity = 0.60,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final double subtitleOpacity;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.lg),
      onTap: onTap,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: BloomSpacing.lg,
          vertical: BloomSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.lg),
          border: Border.all(
            color: selected ? BloomColors.primary : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BloomTypography.titleMd(color: cs.secondary)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: BloomTypography.bodyMd(
                      color: (selected ? cs.onPrimaryContainer : cs.onSurface)
                          .withValues(alpha: subtitleOpacity),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? cs.secondary : cs.outline,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.subValue,
  });

  final String label;
  final String value;
  final String? subValue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: BloomTypography.titleMd(color: cs.secondary)
              .copyWith(fontWeight: FontWeight.w700),
        ),
        if (subValue != null) ...[
          const SizedBox(height: 2),
          Text(
            subValue!,
            style: BloomTypography.bodyMd(
              color: cs.onSurface.withValues(alpha: 0.60),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoBullet extends StatelessWidget {
  const _InfoBullet({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(BloomRadius.md),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: cs.secondary),
        ),
        const SizedBox(width: BloomSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: BloomTypography.titleMd(color: cs.secondary)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WarmupOptionTile extends StatelessWidget {
  const _WarmupOptionTile({
    required this.letter,
    required this.text,
    required this.answered,
    required this.isSelected,
    required this.isCorrectOption,
    this.onTap,
  });

  final String letter;
  final String text;
  final bool answered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg = cs.surfaceContainerLowest;
    Color border = cs.outlineVariant;
    Color badgeBg = cs.surfaceContainerLow;
    Color badgeFg = cs.secondary;

    if (answered) {
      if (isCorrectOption) {
        bg = BloomColors.successContainer;
        border = BloomColors.success;
        badgeBg = BloomColors.success;
        badgeFg = Colors.white;
      } else if (isSelected) {
        bg = BloomColors.errorContainer;
        border = BloomColors.error;
        badgeBg = BloomColors.error;
        badgeFg = Colors.white;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.md),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(BloomSpacing.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(BloomRadius.md),
          border: Border.all(
            color: border,
            width: (answered && (isCorrectOption || isSelected)) ? 1.8 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: badgeBg,
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: BloomTypography.labelMd(color: badgeFg)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  text,
                  style: BloomTypography.bodyMd(color: cs.onSurface),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
