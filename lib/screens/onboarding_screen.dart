import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'auth_sheet.dart';

/// First-run setup screen so every LPT taker starts cleanly from scratch
/// with their real name, PRC exam track (Elementary / Secondary), major,
/// and target LET exam date.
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

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  LptLevel _selectedLevel = LptLevel.secondary;
  String _selectedMajor = LptContentBank.secondaryMajors.first;
  DateTime _selectedExamDate = DateTime.now().add(const Duration(days: 60));

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExamDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _selectedExamDate = picked);
    }
  }

  Future<void> _submit() async {
    await widget.appState.completeOnboarding(
      learnerName: _nameController.text,
      level: _selectedLevel,
      major: _selectedMajor,
      targetExamDate: _selectedExamDate,
    );
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        '${_selectedExamDate.year}-${_selectedExamDate.month.toString().padLeft(2, '0')}-${_selectedExamDate.day.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.xl,
            BloomSpacing.xl,
            BloomSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: BloomColors.primary, width: 1.5),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_logo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daisies&Drills',
                        style: BloomTypography.titleLg(
                          color: BloomColors.secondary,
                        ),
                      ),
                      Text(
                        'Bloom LPT • PRC LET Companion',
                        style: BloomTypography.labelMd(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xl),
              Text(
                'Set up your LPT review plan',
                style: BloomTypography.headlineLg(),
              ),
              const SizedBox(height: BloomSpacing.xs),
              Text(
                'You’re starting fresh from zero. Tell us your PRC exam track so we can tailor your subjects and weighted passing score.',
                style: BloomTypography.bodyMd(),
              ),
              const SizedBox(height: BloomSpacing.xl),

              // Name
              Text('Your Name (Optional)', style: BloomTypography.labelLg()),
              const SizedBox(height: BloomSpacing.sm),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g., Maria, Nathan, Future LPT',
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: BloomColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.xl),

              // LPT Level
              Text('PRC LET Exam Level', style: BloomTypography.labelLg()),
              const SizedBox(height: BloomSpacing.sm),
              ...LptLevel.values.map((level) {
                final selected = _selectedLevel == level;
                return Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                  child: BloomCard(
                    backgroundColor: selected
                        ? BloomColors.primaryContainer
                        : BloomColors.surfaceContainerLowest,
                    borderColor: selected
                        ? BloomColors.primary
                        : BloomColors.outlineVariant,
                    onTap: () => setState(() => _selectedLevel = level),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: selected
                              ? BloomColors.secondary
                              : BloomColors.outline,
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level.label,
                                style: BloomTypography.titleMd(
                                  color: BloomColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                level.weightSummary,
                                style: BloomTypography.bodyMd(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // Major selector for Secondary
              if (_selectedLevel == LptLevel.secondary) ...[
                const SizedBox(height: BloomSpacing.sm),
                Text(
                  'Area of Specialization (Major)',
                  style: BloomTypography.labelLg(),
                ),
                const SizedBox(height: BloomSpacing.sm),
                Wrap(
                  spacing: BloomSpacing.sm,
                  runSpacing: BloomSpacing.sm,
                  children: LptContentBank.secondaryMajors.map((major) {
                    final selected = _selectedMajor == major;
                    return InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: () => setState(() => _selectedMajor = major),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? BloomColors.secondary
                              : BloomColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                          border: Border.all(
                            color: selected
                                ? BloomColors.secondary
                                : BloomColors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          major,
                          style: BloomTypography.labelMd(
                            color: selected
                                ? BloomColors.onSecondary
                                : BloomColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: BloomSpacing.xl),
              Text('Target PRC LET Exam Date', style: BloomTypography.labelLg()),
              const SizedBox(height: BloomSpacing.sm),
              BloomCard(
                onTap: _pickDate,
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: BloomColors.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: BloomColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formattedDate,
                            style: BloomTypography.metricMd(),
                          ),
                          Text(
                            'Tap to pick your PRC exam schedule',
                            style: BloomTypography.bodyMd(),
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

              const SizedBox(height: BloomSpacing.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(BloomSpacing.md),
                decoration: BoxDecoration(
                  color: BloomColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  border: Border.all(color: BloomColors.outlineVariant),
                ),
                child: Text(
                  'PRC Passing Standard: At least 75% weighted general average with no subject below 50%.',
                  style: BloomTypography.bodyMd(),
                ),
              ),
              const SizedBox(height: BloomSpacing.xl),
              BloomPrimaryButton(
                label: 'Start My LPT Journey',
                icon: Icons.arrow_forward,
                onPressed: _submit,
              ),
              const SizedBox(height: BloomSpacing.md),
              BloomSecondaryButton(
                label: 'Already have an account? Sign In',
                icon: Icons.cloud_done_outlined,
                onPressed: () async {
                  final ok = await showBloomAuthSheet(
                    context,
                    appState: widget.appState,
                  );
                  if (ok == true && mounted) {
                    widget.onCompleted();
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
