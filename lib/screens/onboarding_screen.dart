import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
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

  // Stage 4: 5-Question PRC 2027 Warm-Up state
  List<LptQuestion> _warmupQuestions = const [];
  final Map<String, int> _warmupAnswers = {};
  int _qIndex = 0;
  int? _selectedOptionIndex;
  int _correctCount = 0;
  DateTime? _warmupStartedAt;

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

  /// Builds 5 foundational, PRC 2027-relevant questions matched to the resolved
  /// examination pathway (2 ProfEd + 2 GenEd + 1 Specialization when a verified
  /// specialization bank applies; 3 ProfEd + 2 GenEd otherwise — never guesses English).
  List<LptQuestion> _buildPrc2027WarmupQuestions() {
    final all = appState.allQuestions;
    final profEd = all
        .where((q) => q.subject == LptSubject.profEd)
        .toList(growable: false);
    final genEd = all
        .where((q) => q.subject == LptSubject.genEd)
        .toList(growable: false);
    final contentTag = appState.contentMajorTag;
    final majorQs = contentTag == null
        ? const <LptQuestion>[]
        : all
            .where(
              (q) =>
                  q.subject == LptSubject.specialization &&
                  q.majorTag != null &&
                  q.majorTag!.toLowerCase() == contentTag.toLowerCase(),
            )
            .toList(growable: false);

    final picked = <LptQuestion>[];
    final seen = <String>{};

    void takeFrom(List<LptQuestion> source, int count) {
      for (final q in source) {
        if (picked.length >= 5 || count <= 0) break;
        if (seen.add(q.id)) {
          picked.add(q);
          count--;
        }
      }
    }

    if (majorQs.isNotEmpty) {
      takeFrom(profEd, 2);
      takeFrom(genEd, 2);
      takeFrom(majorQs, 1);
    } else {
      takeFrom(profEd, 3);
      takeFrom(genEd, 2);
    }
    if (picked.length < 5) {
      takeFrom(all, 5 - picked.length);
    }
    return picked;
  }

  Future<void> _startWarmupExam() async {
    final questions = _buildPrc2027WarmupQuestions();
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

    // Finished all 5 questions -> record real session & save Stage 5 checkpoint
    final total = _warmupQuestions.length;
    final duration = _warmupStartedAt != null
        ? DateTime.now().difference(_warmupStartedAt!)
        : const Duration(seconds: 90);

    appState.recordQuizResult(
      QuizAttemptResult(
        quizKey: 'first_five_warmup',
        title: 'PRC 2027 Warm-Up',
        subtitle: appState.trackSummary,
        mode: QuizMode.practice,
        questions: _warmupQuestions,
        selectedAnswers: Map<String, int>.from(_warmupAnswers),
        duration: duration,
      ),
    );

    await appState.saveOnboardingCheckpoint(
      stage: 5,
      warmupCorrect: nextCorrect,
      warmupTotal: total,
    );

    if (!mounted) return;
    setState(() {
      _correctCount = nextCorrect;
      _stage = 5;
    });
  }

  void _openShareStory() {
    final total = appState.warmupScoreTotal > 0 ? appState.warmupScoreTotal : 5;
    final percent = ((_correctCount / total) * 100).round();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShareStoryScreen(
          appState: appState,
          drillLabel: 'PRC 2027 Warm-Up',
          subtitle: appState.trackSummary,
          scorePercent: percent,
          correctCount: _correctCount,
          totalItems: total,
        ),
      ),
    );
  }

  Future<void> _enterHomeWithTour() async {
    if (_saving) return;
    setState(() => _saving = true);
    await appState.finishOnboardingIntoHomeTour();
    if (!mounted) return;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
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
  // Stage 3: "Hello, <Name>! How about a little warm-up exercise?"
  // ---------------------------------------------------------------------------
  Widget _buildWarmupIntroStage(ColorScheme cs) {
    final trackLabel = _selectedDegree != null
        ? _resolvedPathway.pathwayTitle
        : appState.trackSummary;

    return Padding(
      key: const ValueKey('stage_3_warmup_intro'),
      padding: const EdgeInsets.all(BloomSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StageProgressBar(step: 3, totalSteps: 4),
          const SizedBox(height: BloomSpacing.lg),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.primaryContainer,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.bolt_rounded,
                        size: 32,
                        color: cs.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  Text(
                    'Hello, $_displayName!',
                    style: BloomTypography.headlineMd(
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'How about a little warm-up exercise?',
                    style: BloomTypography.displayLgMobile(color: cs.secondary),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(
                    'Answer 5 foundational PRC 2027 questions tailored for $trackLabel — with instant explanations after every item.',
                    style: BloomTypography.bodyLg(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.xl),
                  BloomCard(
                    radius: BloomRadius.xl,
                    padding: const EdgeInsets.all(BloomSpacing.lg),
                    child: const Column(
                      children: [
                        _InfoBullet(
                          icon: Icons.quiz_outlined,
                          title: '5 PRC 2027-Relevant Items',
                          subtitle: 'Real LET concepts — no fluff, ~2 minutes',
                        ),
                        Divider(height: 22),
                        _InfoBullet(
                          icon: Icons.lightbulb_outline_rounded,
                          title: 'Instant PRC Rationales',
                          subtitle: 'See why each answer is right immediately',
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
            label: 'Start Warm-Up Exercise',
            icon: Icons.play_arrow_rounded,
            onPressed: _startWarmupExam,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 4: 5-Question PRC 2027 Warm-Up Exercise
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
    const letters = ['A', 'B', 'C', 'D'];

    return Column(
      key: ValueKey('stage_4_q_$_qIndex'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Compact Warm-Up Header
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
                      'PRC 2027 Warm-Up • ${q.subject.shortLabel}',
                      style: BloomTypography.labelSm(
                        color: cs.onPrimaryContainer,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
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

        // Question, Options & Instant Rationale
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
                            'Tap an answer to see the PRC explanation right away.',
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
                  child: Text(
                    q.prompt,
                    style: BloomTypography.titleLg(color: cs.onSurface)
                        .copyWith(height: 1.4),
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

        // Sticky Next Button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.pageMargin,
            BloomSpacing.xs,
            BloomSpacing.pageMargin,
            BloomSpacing.lg,
          ),
          child: BloomPrimaryButton(
            label: isLast ? 'See My Score' : 'Next Question',
            icon: isLast
                ? Icons.emoji_events_outlined
                : Icons.arrow_forward_rounded,
            onPressed: answered ? _advanceWarmupQuestion : null,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Stage 5: Warm-Up Score Page + Optional Share Story (New-Gen Modern)
  // ---------------------------------------------------------------------------
  Widget _buildScoreStage(ColorScheme cs) {
    final total = appState.warmupScoreTotal > 0 ? appState.warmupScoreTotal : 5;
    final percent = ((_correctCount / total) * 100).round();
    final passed = percent >= 75;

    return Padding(
      key: const ValueKey('stage_5_score'),
      padding: const EdgeInsets.all(BloomSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StageProgressBar(step: 4, totalSteps: 4),
          const Spacer(),
          Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: passed
                    ? BloomColors.successContainer
                    : cs.primaryContainer,
                border: Border.all(
                  color: passed ? BloomColors.success : BloomColors.primary,
                  width: 4,
                ),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percent%',
                    style: BloomTypography.metricLg(
                      color: passed
                          ? BloomColors.onSuccessContainer
                          : cs.secondary,
                    ).copyWith(fontSize: 30),
                  ),
                  Text(
                    '$_correctCount / $total',
                    style: BloomTypography.labelMd(
                      color: passed
                          ? BloomColors.onSuccessContainer
                          : cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BloomSpacing.lg),
          Text(
            passed
                ? 'Awesome start, $_displayName!'
                : 'Great warm-up, $_displayName!',
            textAlign: TextAlign.center,
            style: BloomTypography.displayLgMobile(color: cs.secondary),
          ),
          const SizedBox(height: BloomSpacing.xs),
          Text(
            passed
                ? 'You already crossed the 75% PRC benchmark on your very first warm-up!'
                : 'Every missed item is a step closer to passing the PRC LET 2027. You just started your 1-day streak!',
            textAlign: TextAlign.center,
            style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: BloomSpacing.lg),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.wb_sunny_rounded,
                    size: 16,
                    color: cs.secondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'First Bloom Badge Unlocked • 1-Day Streak!',
                    style: BloomTypography.labelMd(
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: _openShareStory,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: cs.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BloomRadius.md),
              ),
            ),
            icon: Icon(Icons.auto_awesome, size: 18, color: cs.secondary),
            label: Text(
              'Share to Story (Optional)',
              style: BloomTypography.labelLg(color: cs.secondary),
            ),
          ),
          const SizedBox(height: BloomSpacing.sm),
          BloomPrimaryButton(
            label: _saving ? 'Opening Home...' : 'Continue to Bloom LPT',
            icon: Icons.arrow_forward_rounded,
            onPressed: _saving ? null : _enterHomeWithTour,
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
