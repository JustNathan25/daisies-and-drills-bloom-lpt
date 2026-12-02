import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Profile & Settings screen accessed from the top-right Profile button.
/// Houses Account/Sync, Accessibility (Dark Mode, Text Size, Reduced Motion,
/// English/Filipino, Optional Reminders), PRC LET Path, and Reset Progress.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onReplaySplash,
    required this.onExitPreviewToAuth,
  });

  final BloomAppState appState;
  final VoidCallback onReplaySplash;
  final VoidCallback onExitPreviewToAuth;

  Future<void> _pickExamDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          appState.targetExamDate ?? DateTime.now().add(const Duration(days: 60)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      await appState.updateProfile(targetExamDate: picked);
    }
  }

  Future<void> _editName(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    final controller = TextEditingController(
      text: appState.learnerName == 'Future Teacher' ||
              appState.learnerName == 'Guro'
          ? ''
          : appState.learnerName,
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text('Your Name', style: BloomTypography.titleLg(color: cs.onSurface)),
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
    final cs = Theme.of(context).colorScheme;
    var level = appState.level;
    var major = appState.major;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surface,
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
                  Text(
                    'PRC LET Exam Path',
                    style: BloomTypography.headlineMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  ...LptLevel.values.map((l) {
                    final selected = level == l;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
                      child: BloomCard(
                        backgroundColor: selected
                            ? cs.primaryContainer
                            : cs.surfaceContainerLowest,
                        borderColor: selected
                            ? BloomColors.primary
                            : cs.outlineVariant,
                        onTap: () => setModalState(() => level = l),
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
                                    l.label,
                                    style: BloomTypography.titleMd(
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  Text(
                                    l.weightSummary,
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
    final cs = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(
          'Reset All Progress?',
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: Text(
          'This clears your streak, drill scores, bookmarks, and module progress so you can start completely fresh.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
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
              style: BloomTypography.labelLg(color: cs.error),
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
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final examDate = appState.targetExamDate;
        final formattedDate = examDate == null
            ? 'Not set (tap to choose)'
            : '${examDate.year}-${examDate.month.toString().padLeft(2, '0')}-${examDate.day.toString().padLeft(2, '0')} (${appState.daysUntilExam} days left)';

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(
              'Profile & Settings',
              style: BloomTypography.titleLg(color: cs.secondary),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              BloomSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Account / Cloud Sync Card
                BloomCard(
                  radius: BloomRadius.xl,
                  backgroundColor: appState.isPreviewMode
                      ? cs.primaryContainer
                      : BloomColors.successContainer.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: appState.isPreviewMode
                                  ? cs.secondary
                                  : BloomColors.success,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.md),
                            ),
                            child: Icon(
                              appState.isPreviewMode
                                  ? Icons.visibility_outlined
                                  : Icons.cloud_done_outlined,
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
                                  appState.isPreviewMode
                                      ? 'Sample Preview Mode'
                                      : 'Verified Cloud Account',
                                  style: BloomTypography.titleMd(
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  appState.isPreviewMode
                                      ? 'Create an account to unlock all content & cloud sync'
                                      : (appState.userEmail ??
                                          'Connected to Supabase'),
                                  style: BloomTypography.bodyMd(
                                    color: cs.onSurfaceVariant,
                                  ).copyWith(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      if (appState.isPreviewMode)
                        BloomPrimaryButton(
                          label: 'Create Account / Sign In',
                          icon: Icons.person_add_outlined,
                          onPressed: () {
                            Navigator.of(context).pop();
                            onExitPreviewToAuth();
                          },
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: BloomSecondaryButton(
                                label: appState.isSyncing
                                    ? 'Syncing...'
                                    : (appState.hasPendingSync
                                        ? 'Sync Pending'
                                        : 'Sync Now'),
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
                                onPressed: () async {
                                  Navigator.of(context).pop();
                                  await appState.signOut();
                                },
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),
                Text(
                  'Examination Path',
                  style: BloomTypography.titleLg(color: cs.onSurface),
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomCard(
                  onTap: () => _editName(context),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, color: cs.secondary),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Display Name',
                              style: BloomTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              appState.learnerName,
                              style: BloomTypography.titleMd(
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_outlined, size: 18, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomCard(
                  onTap: () => _editTrack(context),
                  child: Row(
                    children: [
                      Icon(Icons.school_outlined, color: cs.secondary),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PRC LET Exam Track',
                              style: BloomTypography.titleMd(
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              appState.trackSummary,
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomCard(
                  onTap: () => _pickExamDate(context),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: cs.secondary),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Target Exam Date',
                              style: BloomTypography.titleMd(
                                color: cs.onSurface,
                              ),
                            ),
                            Text(
                              formattedDate,
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_outlined, size: 18, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),
                Text(
                  'Comfort & Accessibility',
                  style: BloomTypography.titleLg(color: cs.onSurface),
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BloomSpacing.lg,
                    vertical: BloomSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Dark Mode',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        subtitle: Text(
                          'Warm espresso theme for night study',
                          style: BloomTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ).copyWith(fontSize: 13),
                        ),
                        value: appState.isDarkMode,
                        onChanged: (v) => appState.setDarkMode(v),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Text Size',
                              style:
                                  BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            Row(
                              children: [
                                for (final opt in [
                                  (label: 'S', scale: 0.9),
                                  (label: 'M', scale: 1.0),
                                  (label: 'L', scale: 1.15),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.sm,
                                      ),
                                      onTap: () =>
                                          appState.setTextScale(opt.scale),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (appState.textScale - opt.scale)
                                                      .abs() <
                                                  0.05
                                              ? BloomColors.primary
                                              : cs.surfaceContainer,
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.sm,
                                          ),
                                        ),
                                        child: Text(
                                          opt.label,
                                          style: BloomTypography.labelMd(
                                            color: (appState.textScale -
                                                            opt.scale)
                                                        .abs() <
                                                    0.05
                                                ? BloomColors.onPrimary
                                                : cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Language',
                              style:
                                  BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            Row(
                              children: [
                                for (final lang in [
                                  (label: 'English', code: 'en'),
                                  (label: 'Filipino', code: 'fil'),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.sm,
                                      ),
                                      onTap: () =>
                                          appState.setLanguageCode(lang.code),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: appState.languageCode ==
                                                  lang.code
                                              ? BloomColors.primary
                                              : cs.surfaceContainer,
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.sm,
                                          ),
                                        ),
                                        child: Text(
                                          lang.label,
                                          style: BloomTypography.labelMd(
                                            color: appState.languageCode ==
                                                    lang.code
                                                ? BloomColors.onPrimary
                                                : cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Reduced Motion',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        value: appState.reducedMotion,
                        onChanged: (v) => appState.setReducedMotion(v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Study Reminders (Optional)',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        value: appState.studyRemindersEnabled,
                        onChanged: (v) => appState.setStudyRemindersEnabled(v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),
                BloomSecondaryButton(
                  label: 'Replay Intro Splash Screen',
                  icon: Icons.replay,
                  onPressed: () {
                    Navigator.of(context).pop();
                    onReplaySplash();
                  },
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
      },
    );
  }
}
