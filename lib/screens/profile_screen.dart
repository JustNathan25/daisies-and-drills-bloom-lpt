import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Profile & PRC LET Settings tab (5th bottom navigation tab).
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
      await appState.updateProfile(targetExamDate: picked);
    }
  }

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(
      text: appState.learnerName == 'Future Teacher'
          ? ''
          : appState.learnerName,
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BloomColors.surface,
        title: Text('Your Name', style: BloomTypography.titleLg()),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null) {
      await appState.updateProfile(learnerName: saved);
    }
  }

  Future<void> _editTrack(BuildContext context) async {
    var level = appState.level;
    var major = appState.major;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: BloomColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(BloomSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PRC LET Exam Track', style: BloomTypography.headlineMd()),
                  const SizedBox(height: BloomSpacing.md),
                  ...LptLevel.values.map(
                    (l) {
                      final selected = level == l;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
                        child: BloomCard(
                          backgroundColor: selected
                              ? BloomColors.primaryContainer
                              : BloomColors.surfaceContainerLowest,
                          borderColor: selected
                              ? BloomColors.primary
                              : BloomColors.outlineVariant,
                          onTap: () => setModalState(() => level = l),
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
                                      l.label,
                                      style: BloomTypography.titleMd(),
                                    ),
                                    Text(
                                      l.weightSummary,
                                      style: BloomTypography.bodyMd(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  if (level == LptLevel.secondary) ...[
                    const SizedBox(height: BloomSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: major,
                      decoration: const InputDecoration(
                        labelText: 'Area of Specialization (Major)',
                      ),
                      items: LptContentBank.secondaryMajors
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => major = v);
                      },
                    ),
                  ],
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: 'Save Track',
                    onPressed: () async {
                      await appState.updateProfile(level: level, major: major);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BloomColors.surface,
        title: Text('Reset All Progress?', style: BloomTypography.titleLg()),
        content: Text(
          'This clears your streak, drill scores, bookmarks, and module reading progress so you can start completely fresh.',
          style: BloomTypography.bodyMd(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Reset',
              style: BloomTypography.labelLg(color: BloomColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All progress reset to zero.')),
        );
      }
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
            BloomTopHeader(
              streakDays: appState.streakDays,
              bestStreakDays: appState.bestStreakDays,
              studiedToday: appState.studiedToday,
              last7Days: appState.last7DaysActivity,
            ),
            const SizedBox(height: BloomSpacing.xl),
            Text('Profile', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Manage your PRC LET track, exam date, and local progress.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.xl),

            // Verified Supabase Account Card
            BloomCard(
              radius: BloomRadius.xl,
              backgroundColor:
                  BloomColors.successContainer.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: BloomColors.success,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: const Icon(
                          Icons.cloud_done_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verified Cloud Account',
                              style: BloomTypography.titleMd(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appState.userEmail ?? 'Connected to Supabase',
                              style: BloomTypography.bodyMd()
                                  .copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: BloomSecondaryButton(
                          label: appState.isSyncing ? 'Syncing...' : 'Sync Now',
                          icon: Icons.sync,
                          onPressed: appState.isSyncing
                              ? null
                              : () => appState.syncWithCloud(),
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Expanded(
                        child: BloomSecondaryButton(
                          label: 'Sign Out',
                          icon: Icons.logout,
                          onPressed: () => appState.signOut(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.lg),

            BloomCard(
              radius: BloomRadius.xl,
              onTap: () => _editName(context),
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
                          appState.trackSummary,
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

            const SizedBox(height: BloomSpacing.lg),
            BloomCard(
              onTap: () => _editTrack(context),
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
                      Icons.school_outlined,
                      size: 20,
                      color: BloomColors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PRC LET Exam Track',
                          style: BloomTypography.titleMd(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.level.weightSummary,
                          style: BloomTypography.bodyMd(),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: BloomColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.md),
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
                          'PRC Passing Standard',
                          style: BloomTypography.titleMd(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '≥75% weighted avg • No subject below 50%',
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
            const SizedBox(height: BloomSpacing.md),
            BloomSecondaryButton(
              label: 'Reset All Progress',
              icon: Icons.delete_outline,
              onPressed: () => _confirmReset(context),
            ),
          ],
        ),
      ),
    );
  }
}
