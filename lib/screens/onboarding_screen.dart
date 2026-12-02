import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';

/// Official Google Stitch "New Account Survey" shown to newly created accounts
/// right after signup & verification before proceeding to the Home Dashboard.
///
/// 5 algorithm-powering steps + "Study Plan Ready" summary card:
/// 1. Philippine Education Course (BEED / BSED / BECED / BTLED) -> PRC Track
/// 2. Priority LPT Exam Area (GenEd / ProfEd / Specialization / Balanced) -> Recommendation focus
/// 3. Daily Drill Pace (10 / 15 / 30 / 50 questions/day) -> Weekly goal & drill length
/// 4. Preferred Study Style (Reviewers / Drills / Timed / Mixed) -> Default mode & starter flow
/// 5. Current LET Confidence (Starter / Refreshing / Board-Ready) -> Adaptive difficulty & spaced repetition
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

class _SurveyOption {
  const _SurveyOption({
    required this.value,
    required this.title,
    required this.description,
  });

  final String value;
  final String title;
  final String description;
}

class _SurveyStep {
  const _SurveyStep({
    required this.question,
    required this.options,
  });

  final String question;
  final List<_SurveyOption> options;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_SurveyStep> _steps = [
    _SurveyStep(
      question: 'Which Philippine Education course did you complete?',
      options: [
        _SurveyOption(
          value: 'BEED',
          title: 'BEED',
          description: 'Bachelor of Elementary Education',
        ),
        _SurveyOption(
          value: 'BSED',
          title: 'BSED',
          description: 'Bachelor of Secondary Education',
        ),
        _SurveyOption(
          value: 'BECED',
          title: 'BECED',
          description: 'Bachelor of Early Childhood Education',
        ),
        _SurveyOption(
          value: 'BTLED',
          title: 'BTLED',
          description: 'Bachelor of Technology & Livelihood Education',
        ),
      ],
    ),
    _SurveyStep(
      question: 'Which LPT exam area do you want to prioritize?',
      options: [
        _SurveyOption(
          value: 'genEd',
          title: 'General Education (GenEd)',
          description: 'English, Filipino, Math, Science & Social Studies',
        ),
        _SurveyOption(
          value: 'profEd',
          title: 'Professional Education (ProfEd)',
          description: 'Teaching principles, child dev & assessment',
        ),
        _SurveyOption(
          value: 'specialization',
          title: 'Field of Specialization',
          description: 'Major subject drills',
        ),
        _SurveyOption(
          value: 'balanced',
          title: 'Balanced Mix',
          description: 'Equal coverage across all three areas',
        ),
      ],
    ),
    _SurveyStep(
      question: 'How many drill questions per day fits your schedule?',
      options: [
        _SurveyOption(
          value: '10',
          title: '10 questions / day',
          description: 'Light warm-up',
        ),
        _SurveyOption(
          value: '15',
          title: '15 questions / day',
          description: 'Recommended steady pace',
        ),
        _SurveyOption(
          value: '30',
          title: '30 questions / day',
          description: 'Focused daily review',
        ),
        _SurveyOption(
          value: '50',
          title: '50 questions / day',
          description: 'Full exam crunch',
        ),
      ],
    ),
    _SurveyStep(
      question: 'How do you prefer to study for the LPT?',
      options: [
        _SurveyOption(
          value: 'reviewers',
          title: 'Read Reviewers First',
          description: 'Master organized PRC TOS notes before taking quizzes',
        ),
        _SurveyOption(
          value: 'drills',
          title: 'Practice Drills with Explanations',
          description: 'Learn actively through instant answer rationales',
        ),
        _SurveyOption(
          value: 'timed',
          title: 'Timed Exam Simulation',
          description: 'Build board-exam speed and pacing early',
        ),
        _SurveyOption(
          value: 'mixed',
          title: 'Mix of Reviewers & Drills',
          description: 'Alternate short study guides with quick quizzes',
        ),
      ],
    ),
    _SurveyStep(
      question: 'How confident do you feel about the upcoming PRC LET?',
      options: [
        _SurveyOption(
          value: 'starter',
          title: 'Just Getting Started',
          description: 'Start with foundational items & shorter review cycles',
        ),
        _SurveyOption(
          value: 'refreshing',
          title: 'Refreshing Old Lessons',
          description: 'Balanced difficulty with steady spaced repetition',
        ),
        _SurveyOption(
          value: 'boardReady',
          title: 'Ready for Board-Level Drills',
          description: 'Prioritize HOTS & situational PRC board questions',
        ),
      ],
    ),
  ];

  int _currentStep = 0;
  bool _showingSummary = false;
  bool _saving = false;

  // Defaults matching Stitch (BSED, Balanced Mix, 15/day, Mix, Refreshing)
  late final List<int> _answers = [
    widget.appState.level == LptLevel.elementary ? 0 : 1,
    3,
    1,
    3,
    1,
  ];

  _SurveyOption _selectedOption(int stepIndex) =>
      _steps[stepIndex].options[_answers[stepIndex]];

  LptLevel _resolveLevel(String course) {
    if (course == 'BEED' || course == 'BECED') {
      return LptLevel.elementary;
    }
    return LptLevel.secondary;
  }

  String _resolveMajor(String course) {
    if (course == 'BTLED') return 'TLE / TVTEd';
    if (course == 'BEED' || course == 'BECED') return 'Generalist';
    return widget.appState.major.isNotEmpty ? widget.appState.major : 'English';
  }

  Future<void> _saveAndFinish() async {
    if (_saving) return;
    setState(() => _saving = true);

    final course = _selectedOption(0).value;
    final focus = _selectedOption(1).value;
    final dailyGoal = int.tryParse(_selectedOption(2).value) ?? 15;
    final studyStyle = _selectedOption(3).value;
    final confidence = _selectedOption(4).value;

    await widget.appState.completeOnboarding(
      level: _resolveLevel(course),
      major: _resolveMajor(course),
      educationCourse: course,
      priorityFocus: focus,
      dailyQuestionGoal: dailyGoal,
      studyStyle: studyStyle,
      confidenceLevel: confidence,
    );

    if (mounted) {
      widget.onCompleted();
    }
  }

  void _onContinue() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep += 1);
    } else {
      setState(() => _showingSummary = true);
    }
  }

  void _onBack() {
    if (_showingSummary) {
      setState(() => _showingSummary = false);
    } else if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final progress = _showingSummary
        ? 1.0
        : (_currentStep + 1) / _steps.length;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Minimal Header (Exact Stitch Layout)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.pageMargin,
                BloomSpacing.lg,
                BloomSpacing.pageMargin,
                BloomSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Visibility(
                        visible: _currentStep > 0 || _showingSummary,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                          onTap: _onBack,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cs.surfaceContainerLowest,
                              border: Border.all(color: cs.outlineVariant),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.arrow_back,
                              size: 18,
                              color: cs.secondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Text(
                        _showingSummary
                            ? 'Complete'
                            : 'Step ${_currentStep + 1} of ${_steps.length}',
                        style: BloomTypography.metricMd(color: cs.secondary),
                      ),
                    ],
                  ),
                  if (!_showingSummary)
                    TextButton(
                      onPressed: _saving ? null : _saveAndFinish,
                      child: Text(
                        'Skip',
                        style: BloomTypography.labelMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Thin Progress Bar (Exact Stitch h-1.5)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BloomSpacing.pageMargin,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(BloomRadius.full),
                child: SizedBox(
                  height: 6,
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: cs.surfaceContainer,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      BloomColors.primary,
                    ),
                  ),
                ),
              ),
            ),

            // Body: Active Survey Step OR Summary Card
            Expanded(
              child: _showingSummary
                  ? _buildSummaryView(context)
                  : _buildActiveStep(context),
            ),

            // Sticky Bottom Continue Dock (Exact Stitch Footer)
            if (!_showingSummary)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: BloomSpacing.pageMargin,
                  vertical: BloomSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest,
                  border: Border(top: BorderSide(color: cs.outlineVariant)),
                ),
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: BloomColors.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                  ),
                  child: Text(
                    _currentStep == _steps.length - 1
                        ? 'Finish Setup'
                        : 'Continue',
                    style: BloomTypography.labelLg(
                      color: BloomColors.onPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveStep(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final step = _steps[_currentStep];
    final selectedIdx = _answers[_currentStep];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.pageMargin,
        BloomSpacing.xl,
        BloomSpacing.pageMargin,
        BloomSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.question,
            style: BloomTypography.displayLgMobile(color: cs.secondary),
          ),
          const SizedBox(height: BloomSpacing.xl),
          ...List.generate(step.options.length, (idx) {
            final opt = step.options[idx];
            final isSelected = idx == selectedIdx;

            return Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.md),
              child: Material(
                color: isSelected
                    ? cs.primaryContainer
                    : cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(BloomRadius.lg),
                child: InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.lg),
                  onTap: () => setState(() => _answers[_currentStep] = idx),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(BloomSpacing.lg),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(BloomRadius.lg),
                      border: Border.all(
                        color: isSelected
                            ? BloomColors.primary
                            : cs.outlineVariant,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          opt.title,
                          style: BloomTypography.titleMd(
                            color: isSelected ? cs.secondary : cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.xs),
                        Text(
                          opt.description,
                          style: BloomTypography.bodyMd(
                            color: isSelected
                                ? cs.onPrimaryContainer
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Exact Stitch "Study Plan Ready" Summary View
  Widget _buildSummaryView(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.pageMargin,
          BloomSpacing.xl,
          BloomSpacing.pageMargin,
          BloomSpacing.section,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(BloomSpacing.xl),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(BloomRadius.xl),
            border: Border.all(color: cs.outlineVariant),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A3A1D0C),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Study Plan Ready',
                style: BloomTypography.displayLgMobile(color: cs.secondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: BloomSpacing.xs),
              Text(
                'Tailored for your Philippine LPT review.',
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: BloomSpacing.lg),
              _SummaryRow(label: 'Course', value: _selectedOption(0).title),
              const SizedBox(height: BloomSpacing.sm),
              _SummaryRow(label: 'Focus Area', value: _selectedOption(1).title),
              const SizedBox(height: BloomSpacing.sm),
              _SummaryRow(label: 'Daily Pace', value: _selectedOption(2).title),
              const SizedBox(height: BloomSpacing.sm),
              _SummaryRow(label: 'Study Style', value: _selectedOption(3).title),
              const SizedBox(height: BloomSpacing.sm),
              _SummaryRow(label: 'Confidence', value: _selectedOption(4).title),
              const SizedBox(height: BloomSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _saveAndFinish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: BloomColors.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                  ),
                  child: Text(
                    _saving ? 'Preparing Dashboard...' : 'Go to Dashboard',
                    style: BloomTypography.labelLg(
                      color: BloomColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BloomSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: BloomSpacing.md),
          Flexible(
            child: Text(
              value,
              style: BloomTypography.titleMd(color: cs.secondary),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
