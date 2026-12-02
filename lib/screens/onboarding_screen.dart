import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Streamlined, low-friction first-run onboarding:
/// 1. Examination level (Elementary BEEd / Secondary BSEd)
/// 2. Specialization (only when Secondary is selected)
/// 3. Target examination date (optional — skippable)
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
  LptLevel _selectedLevel = LptLevel.secondary;
  String _selectedMajor = LptContentBank.secondaryMajors.first;
  DateTime? _selectedExamDate;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedExamDate ?? DateTime.now().add(const Duration(days: 60)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _selectedExamDate = picked);
    }
  }

  Future<void> _submit() async {
    await widget.appState.completeOnboarding(
      level: _selectedLevel,
      major: _selectedMajor,
      targetExamDate: _selectedExamDate,
    );
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateText = _selectedExamDate == null
        ? 'Not set (optional — you can add this later)'
        : '${_selectedExamDate!.year}-${_selectedExamDate!.month.toString().padLeft(2, '0')}-${_selectedExamDate!.day.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: cs.surface,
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
                    width: 44,
                    height: 44,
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
                        style: BloomTypography.titleLg(color: cs.secondary),
                      ),
                      Text(
                        'Quick LPT Setup',
                        style: BloomTypography.labelMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xl),
              Text(
                'Choose your LPT path',
                style: BloomTypography.headlineLg(color: cs.secondary),
              ),
              const SizedBox(height: BloomSpacing.xs),
              Text(
                'Just pick your examination level so we can show the right subjects. You can change everything later in Profile.',
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: BloomSpacing.xl),

              // 1. Examination Level
              Text(
                '1. Examination Level',
                style: BloomTypography.labelLg(color: cs.onSurface),
              ),
              const SizedBox(height: BloomSpacing.sm),
              ...LptLevel.values.map((level) {
                final selected = _selectedLevel == level;
                return Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                  child: BloomCard(
                    backgroundColor: selected
                        ? cs.primaryContainer
                        : cs.surfaceContainerLowest,
                    borderColor:
                        selected ? BloomColors.primary : cs.outlineVariant,
                    onTap: () => setState(() => _selectedLevel = level),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: selected ? cs.secondary : cs.outline,
                        ),
                        const SizedBox(width: BloomSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level.label,
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                level.weightSummary,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // 2. Specialization (Secondary only)
              if (_selectedLevel == LptLevel.secondary) ...[
                const SizedBox(height: BloomSpacing.sm),
                Text(
                  '2. Area of Specialization (Major)',
                  style: BloomTypography.labelLg(color: cs.onSurface),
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
                              ? cs.secondary
                              : cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                          border: Border.all(
                            color: selected ? cs.secondary : cs.outlineVariant,
                          ),
                        ),
                        child: Text(
                          major,
                          style: BloomTypography.labelMd(
                            color: selected
                                ? cs.onSecondary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: BloomSpacing.xl),

              // 3. Optional Target Exam Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Target Exam Date (Optional)',
                    style: BloomTypography.labelLg(color: cs.onSurface),
                  ),
                  if (_selectedExamDate != null)
                    TextButton(
                      onPressed: () => setState(() => _selectedExamDate = null),
                      child: Text(
                        'Skip',
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xs),
              BloomCard(
                onTap: _pickDate,
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Text(
                        dateText,
                        style: BloomTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),

              const SizedBox(height: BloomSpacing.xl),
              BloomPrimaryButton(
                label: 'Start Studying',
                icon: Icons.arrow_forward,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
