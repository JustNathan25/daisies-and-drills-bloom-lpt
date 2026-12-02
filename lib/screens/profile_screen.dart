import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Official Google Stitch "Profile Dashboard" design:
/// - Student Identity Card (64x64 sunflower initials avatar, name, track, target pill, 3-col stats)
/// - Study Preferences (single clean divided card with switches & progressive disclosure)
/// - Account (single clean divided card: Specialization & Exam Date, Saved Questions, Cloud Sync, Reset)
/// - Clean outlined crimson Log Out button
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onReplaySplash,
    required this.onExitPreviewToAuth,
    this.onOpenSavedQuestions,
  });

  final BloomAppState appState;
  final VoidCallback onReplaySplash;
  final VoidCallback onExitPreviewToAuth;
  final VoidCallback? onOpenSavedQuestions;

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'FT';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _targetPillText(DateTime? date) {
    if (date == null) return 'Target: Set Exam Date';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return 'Target: ${months[date.month - 1]} ${date.year} LPT';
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
        title: Text(
          'Edit Display Name',
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g., Maria Clara Santos'),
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

  Future<void> _openTrackAndExamDateSheet(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    var level = appState.level;
    var major = appState.major;
    var examDate = appState.targetExamDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final dateLabel = examDate == null
                ? 'Not set (optional)'
                : '${examDate!.year}-${examDate!.month.toString().padLeft(2, '0')}-${examDate!.day.toString().padLeft(2, '0')}';

            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BloomSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Specialization & Exam Date',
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
                    const SizedBox(height: BloomSpacing.md),
                    BloomCard(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: examDate ??
                              DateTime.now().add(const Duration(days: 60)),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setModalState(() => examDate = picked);
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: cs.secondary,
                          ),
                          const SizedBox(width: BloomSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Target PRC LET Date',
                                  style: BloomTypography.titleMd(
                                    color: cs.onSurface,
                                  ),
                                ),
                                Text(
                                  dateLabel,
                                  style: BloomTypography.bodyMd(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (examDate != null)
                            TextButton(
                              onPressed: () =>
                                  setModalState(() => examDate = null),
                              child: const Text('Clear'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    BloomPrimaryButton(
                      label: 'Save Changes',
                      onPressed: () async {
                        await appState.updateProfile(
                          level: level,
                          major: major,
                          targetExamDate: examDate,
                          clearExamDate: examDate == null,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openComfortSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BloomSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Display & Accessibility',
                      style: BloomTypography.headlineMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Text Size',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        Row(
                          children: [
                            for (final opt in [
                              (label: 'Small', scale: 0.9),
                              (label: 'Normal', scale: 1.0),
                              (label: 'Large', scale: 1.15),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: _ChoicePill(
                                  label: opt.label,
                                  selected:
                                      (appState.textScale - opt.scale).abs() <
                                          0.05,
                                  onTap: () => appState.setTextScale(opt.scale),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Language',
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        Row(
                          children: [
                            _ChoicePill(
                              label: 'English',
                              selected: !appState.isFilipino,
                              onTap: () => appState.setLanguageCode('en'),
                            ),
                            const SizedBox(width: 6),
                            _ChoicePill(
                              label: 'Filipino',
                              selected: appState.isFilipino,
                              onTap: () => appState.setLanguageCode('fil'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Reduced Motion',
                        style: BloomTypography.titleMd(color: cs.onSurface),
                      ),
                      value: appState.reducedMotion,
                      onChanged: (v) => appState.setReducedMotion(v),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    BloomPrimaryButton(
                      label: 'Done',
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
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
          'This clears your streak, drill scores, bookmarks, and reviewer progress so you can start fresh.',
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
        final days = appState.daysUntilExam;
        final initials = _initialsFor(appState.learnerName);

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(
              'Profile',
              style: BloomTypography.titleLg(color: cs.secondary),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: BloomSpacing.md),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_florist,
                          size: 14,
                          color: cs.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${appState.streakDays}-day streak',
                          style: BloomTypography.labelMd(
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
                // 1. Student Identity Card (Exact Stitch Layout)
                BloomCard(
                  radius: BloomRadius.xl,
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                        onTap: () => _editName(context),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: BloomColors.primary,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initials,
                                style: BloomTypography.headlineMd(
                                  color: BloomColors.onPrimary,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          appState.learnerName,
                                          style: BloomTypography.headlineMd(
                                            color: cs.secondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 15,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Future LPT • ${appState.trackSummary}',
                                    style: BloomTypography.bodyMd(
                                      color: cs.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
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
                                      _targetPillText(appState.targetExamDate),
                                      style: BloomTypography.labelMd(
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      // 3-Column Stat Row (Days left | Drills | Saved)
                      Row(
                        children: [
                          Expanded(
                            child: _IdentityStatTile(
                              value: days == null ? '--' : '$days',
                              label: 'Days left',
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _IdentityStatTile(
                              value: '${appState.drillsCompleted}',
                              label: 'Drills',
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _IdentityStatTile(
                              value: '${appState.bookmarkedCount}',
                              label: 'Saved',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),

                // 2. Study Preferences (Single Divided Card — Stitch Layout)
                Text(
                  'Study Preferences',
                  style: BloomTypography.headlineMd(color: cs.secondary),
                ),
                const SizedBox(height: BloomSpacing.md),
                BloomCard(
                  radius: BloomRadius.xl,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.lg,
                          vertical: BloomSpacing.sm,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: BloomColors.surfaceContainerLowest,
                          activeTrackColor: BloomColors.primary,
                          title: Text(
                            'Daily Study Reminder',
                            style:
                                BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          subtitle: Text(
                            '7:00 PM every evening (optional)',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: appState.studyRemindersEnabled,
                          onChanged: (v) =>
                              appState.setStudyRemindersEnabled(v),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.lg,
                          vertical: BloomSpacing.sm,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: BloomColors.surfaceContainerLowest,
                          activeTrackColor: BloomColors.primary,
                          title: Text(
                            'Dark Mode',
                            style:
                                BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          subtitle: Text(
                            'Warm espresso theme for night study',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: appState.isDarkMode,
                          onChanged: (v) => appState.setDarkMode(v),
                        ),
                      ),
                      const Divider(height: 1),
                      _PreferenceActionRow(
                        title: 'Display & Accessibility',
                        subtitle:
                            '${appState.isFilipino ? 'Filipino' : 'English'} • Text ${(appState.textScale * 100).round()}%',
                        onTap: () => _openComfortSheet(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.xl),

                // 3. Account Section (Single Divided Card — Stitch Layout)
                Text(
                  'Account',
                  style: BloomTypography.headlineMd(color: cs.secondary),
                ),
                const SizedBox(height: BloomSpacing.md),
                BloomCard(
                  radius: BloomRadius.xl,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _AccountRow(
                        icon: Icons.school_outlined,
                        label: 'Specialization & Exam Date',
                        onTap: () => _openTrackAndExamDateSheet(context),
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: Icons.bookmark_outline,
                        label: 'Saved Questions (${appState.bookmarkedCount})',
                        onTap: () {
                          if (appState.bookmarkedCount == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No saved questions yet. Tap the bookmark icon during any quiz.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.of(context).pop();
                          onOpenSavedQuestions?.call();
                        },
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: appState.isPreviewMode
                            ? Icons.person_add_outlined
                            : Icons.cloud_done_outlined,
                        label: appState.isPreviewMode
                            ? 'Create Account to Sync'
                            : (appState.isSyncing
                                ? 'Syncing with Supabase...'
                                : 'Cloud Sync (${appState.userEmail ?? 'Connected'})'),
                        onTap: () {
                          if (appState.isPreviewMode) {
                            Navigator.of(context).pop();
                            onExitPreviewToAuth();
                          } else if (!appState.isSyncing) {
                            appState.syncWithCloud();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Syncing with Supabase...'),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: Icons.replay,
                        label: 'Replay Intro Splash',
                        onTap: () {
                          Navigator.of(context).pop();
                          onReplaySplash();
                        },
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: Icons.delete_outline,
                        label: 'Reset All Progress',
                        onTap: () => _confirmReset(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: BloomSpacing.lg),

                // 4. Destructive Outlined Log Out Button (Exact Stitch Spec)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      if (appState.isPreviewMode) {
                        onExitPreviewToAuth();
                      } else {
                        await appState.signOut();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: cs.surfaceContainerLowest,
                      foregroundColor: cs.error,
                      side: BorderSide(color: cs.outlineVariant),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text(
                      appState.isPreviewMode ? 'Exit Preview & Sign In' : 'Log Out',
                      style: BloomTypography.labelLg(color: cs.error),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IdentityStatTile extends StatelessWidget {
  const _IdentityStatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: BloomSpacing.sm,
        horizontal: BloomSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: BloomTypography.metricMd(color: cs.secondary),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PreferenceActionRow extends StatelessWidget {
  const _PreferenceActionRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(BloomSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: BloomTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(BloomSpacing.lg),
        child: Row(
          children: [
            Icon(icon, size: 20, color: cs.secondary),
            const SizedBox(width: BloomSpacing.md),
            Expanded(
              child: Text(
                label,
                style: BloomTypography.titleMd(color: cs.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.sm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? BloomColors.primary : cs.surfaceContainer,
          borderRadius: BorderRadius.circular(BloomRadius.sm),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? BloomColors.onPrimary : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
