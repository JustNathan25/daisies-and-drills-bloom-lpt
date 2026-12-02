import 'package:material_ui/material_ui.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Profile & Exam Settings tab (5th bottom navigation tab).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onReplaySplash,
  });

  final BloomAppState appState;
  final VoidCallback onReplaySplash;

  Future<void> _pickExamDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: appState.targetExamDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      appState.updateProfile(targetExamDate: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final examDate = appState.targetExamDate;
    final formattedDate =
        '${examDate.year}-${examDate.month.toString().padLeft(2, '0')}-${examDate.day.toString().padLeft(2, '0')}';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.pageMargin,
          BloomSpacing.lg,
          BloomSpacing.pageMargin,
          BloomSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BloomTopHeader(streakDays: appState.streakDays),
            const SizedBox(height: BloomSpacing.xl),
            Text('Profile', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Personalize your LPT exam countdown and review preferences.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.xl),

            BloomCard(
              radius: BloomRadius.xl,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: BloomColors.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 28,
                      color: BloomColors.secondary,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.learnerName,
                          style: BloomTypography.titleLg(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.specializationTrack,
                          style: BloomTypography.bodyMd(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.lg),
            BloomCard(
              onTap: () => _pickExamDate(context),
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
                          'Target LPT Exam Date',
                          style: BloomTypography.titleMd(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$formattedDate (${appState.daysUntilExam} days left)',
                          style: BloomTypography.bodyMd(),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: BloomColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.md),
            BloomCard(
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: BloomColors.successContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                    child: const Icon(
                      Icons.verified_outlined,
                      size: 20,
                      color: BloomColors.onSuccessContainer,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LPT Passing Benchmark',
                          style: BloomTypography.titleMd(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '75% readiness target • Max 2 retakes per drill',
                          style: BloomTypography.bodyMd(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            BloomSecondaryButton(
              label: 'Replay Intro Splash Screen',
              icon: Icons.replay,
              onPressed: onReplaySplash,
            ),
          ],
        ),
      ),
    );
  }
}
