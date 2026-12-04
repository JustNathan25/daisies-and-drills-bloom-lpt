import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../services/home_widget_bridge.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'widget_settings_screen.dart';

/// Official Google Stitch "Profile Dashboard" design — fully wired & functional:
/// - AppBar with interactive Streak Pill (opens 7-day Daily Study Streak sheet)
/// - Student Identity Card (64x64 sunflower initials avatar, editable name, track,
///   interactive target exam pill, and 3 interactive stat tiles: Days left | Drills | Saved)
/// - Study Preferences (Daily Study Reminder + custom time picker, Dark Mode,
///   Display & Accessibility bottom sheet for Text Size, Language, Reduced Motion)
/// - Account (Specialization & Exam Date, Saved Questions launcher, Cloud Sync with
///   real status feedback, Reset All Progress)
/// - Clean outlined crimson Log Out button with confirmation dialog
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onExitPreviewToAuth,
    this.onOpenSavedQuestions,
    this.onOpenProgress,
    this.onOpenHome,
  });

  final BloomAppState appState;
  final VoidCallback onExitPreviewToAuth;
  final VoidCallback? onOpenSavedQuestions;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onOpenHome;

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'FT';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _targetPillText(DateTime? date) {
    if (date == null) {
      return appState.tr('Target: Set Exam Date', 'Target: Itakda ang Petsa');
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return 'Target: ${months[date.month - 1]} ${date.year} LPT';
  }

  void _showSnack(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editName(BuildContext context) async {
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(
        initialName: appState.learnerName == 'Future Teacher' ||
                appState.learnerName == 'Guro'
            ? ''
            : appState.learnerName,
        title: appState.tr('Edit Display Name', 'Palitan ang Pangalan'),
        cancelLabel: appState.tr('Cancel', 'Kanselahin'),
        saveLabel: appState.tr('Save', 'I-save'),
      ),
    );
    if (saved != null) {
      await appState.updateProfile(learnerName: saved);
      if (context.mounted) {
        _showSnack(
          context,
          appState.tr('Display name updated.', 'Na-update ang iyong pangalan.'),
        );
      }
    }
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: appState.studyReminderHour,
        minute: appState.studyReminderMinute,
      ),
    );
    if (picked != null) {
      await appState.setStudyReminderTime(picked.hour, picked.minute);
      if (context.mounted) {
        _showSnack(
          context,
          appState.tr(
            'Daily study reminder set for ${appState.studyReminderTimeLabel}.',
            'Nakatakda ang paalala tuwing ${appState.studyReminderTimeLabel}.',
          ),
        );
      }
    }
  }

  void _handleOpenSavedQuestions(BuildContext context) {
    if (appState.bookmarkedCount == 0) {
      _showSnack(
        context,
        appState.tr(
          'No saved questions yet. Tap the bookmark icon during any quiz.',
          'Wala pang naka-save na tanong. I-tap ang bookmark sa kahit anong quiz.',
        ),
      );
      return;
    }
    Navigator.of(context).pop();
    onOpenSavedQuestions?.call();
  }

  Future<void> _handleCloudSync(BuildContext context) async {
    if (appState.isPreviewMode) {
      Navigator.of(context).pop();
      onExitPreviewToAuth();
      return;
    }
    if (appState.isSyncing) return;

    await appState.syncWithCloud();
    if (!context.mounted) return;
    if (appState.lastSyncError != null) {
      _showSnack(
        context,
        appState.tr(
          'Sync failed — your progress is safely saved locally.',
          'Hindi naka-sync — ligtas na naka-save sa device ang iyong progreso.',
        ),
      );
    } else {
      _showSnack(
        context,
        appState.tr(
          'All study progress synced with Supabase!',
          'Na-sync na ang iyong progreso sa Supabase!',
        ),
      );
    }
  }

  Future<void> _openTrackAndExamDateSheet(BuildContext context) async {
    var level = appState.level;
    var major = appState.major;
    var examDate = appState.targetExamDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final cs = Theme.of(modalContext).colorScheme;
            final dateLabel = examDate == null
                ? appState.tr('Not set (optional)', 'Hindi pa nakatakda')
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
                      appState.tr(
                        'Specialization & Exam Date',
                        'Espesyalisasyon at Petsa ng Exam',
                      ),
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
                          onTap: () => setModalState(() {
                            level = l;
                            if (l == LptLevel.secondary &&
                                !LptContentBank.secondaryMajors
                                    .contains(major)) {
                              major = LptContentBank.secondaryMajors.first;
                            }
                          }),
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
                        initialValue:
                            LptContentBank.secondaryMajors.contains(major)
                                ? major
                                : LptContentBank.secondaryMajors.first,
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
                        final now = DateTime.now();
                        final firstDate = DateTime(now.year, now.month, now.day);
                        final lastDate = firstDate.add(const Duration(days: 730));
                        final candidate =
                            examDate ?? firstDate.add(const Duration(days: 60));
                        final safeInitial = candidate.isBefore(firstDate)
                            ? firstDate
                            : (candidate.isAfter(lastDate)
                                ? lastDate
                                : candidate);
                        final picked = await showDatePicker(
                          context: modalContext,
                          initialDate: safeInitial,
                          firstDate: firstDate,
                          lastDate: lastDate,
                        );
                        if (picked != null && modalContext.mounted) {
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
                                  appState.tr(
                                    'Target PRC LET Date',
                                    'Target na Petsa ng PRC LET',
                                  ),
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
                              child: Text(appState.tr('Clear', 'Burahin')),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    BloomPrimaryButton(
                      label: appState.tr('Save Changes', 'I-save ang Pagbabago'),
                      onPressed: () async {
                        await appState.updateProfile(
                          level: level,
                          major: major,
                          targetExamDate: examDate,
                          clearExamDate: examDate == null,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        if (context.mounted) {
                          _showSnack(
                            context,
                            appState.tr(
                              'Exam path and target date updated.',
                              'Na-update ang iyong exam track at petsa.',
                            ),
                          );
                        }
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: appState,
          builder: (modalContext, _) {
            final cs = Theme.of(modalContext).colorScheme;
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BloomSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.tr(
                        'Display & Accessibility',
                        'Display at Accessibility',
                      ),
                      style: BloomTypography.headlineMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            appState.tr('Text Size', 'Laki ng Teksto'),
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final opt in [
                                (label: 'Small', scale: 0.9),
                                (label: 'Normal', scale: 1.0),
                                (label: 'Large', scale: 1.15),
                              ])
                                _ChoicePill(
                                  label: opt.label,
                                  selected:
                                      (appState.textScale - opt.scale).abs() <
                                          0.05,
                                  onTap: () => appState.setTextScale(opt.scale),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            appState.tr('Language', 'Wika'),
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _ChoicePill(
                                label: 'English',
                                selected: !appState.isFilipino,
                                onTap: () => appState.setLanguageCode('en'),
                              ),
                              _ChoicePill(
                                label: 'Filipino',
                                selected: appState.isFilipino,
                                onTap: () => appState.setLanguageCode('fil'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: BloomColors.surfaceContainerLowest,
                      activeTrackColor: BloomColors.primary,
                      title: Text(
                        appState.tr('Reduced Motion', 'Bawasan ang Animasyon'),
                        style: BloomTypography.titleMd(color: cs.onSurface),
                      ),
                      value: appState.reducedMotion,
                      onChanged: (v) => appState.setReducedMotion(v),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    BloomPrimaryButton(
                      label: appState.tr('Done', 'Tapos na'),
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
          appState.tr('Reset All Progress?', 'I-reset ang Lahat ng Progreso?'),
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: Text(
          appState.tr(
            'This clears your streak, drill scores, bookmarks, and reviewer progress so you can start fresh.',
            'Buburahin nito ang iyong streak, marka sa quiz, bookmarks, at progreso sa mga reviewer.',
          ),
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(appState.tr('Cancel', 'Kanselahin')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              appState.tr('Reset', 'I-reset'),
              style: BloomTypography.labelLg(color: cs.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.resetAllProgress();
      if (context.mounted) {
        _showSnack(
          context,
          appState.tr(
            'All progress reset to zero.',
            'Na-reset na sa zero ang lahat ng progreso.',
          ),
        );
      }
    }
  }

  Future<void> _handleLogOut(BuildContext context) async {
    if (appState.isPreviewMode) {
      Navigator.of(context).pop();
      onExitPreviewToAuth();
      return;
    }

    final cs = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(
          appState.tr('Log Out?', 'Mag-log Out?'),
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: Text(
          appState.tr(
            'Your study progress is synced to your account. You can sign back in anytime.',
            'Naka-save ang iyong progreso sa iyong account. Maaari kang mag-sign in muli kahit kailan.',
          ),
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(appState.tr('Cancel', 'Kanselahin')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              appState.tr('Log Out', 'Mag-log Out'),
              style: BloomTypography.labelLg(color: cs.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.signOut();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final days = appState.daysUntilExam;
        final initials = _initialsFor(appState.learnerName);

        final headerFg = BloomLivelyHeader.foregroundColor(context);

        return Scaffold(
          backgroundColor: cs.surface,
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: BloomSpacing.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloomLivelyHeader(
                  topPadding: BloomSpacing.sm,
                  bottomPadding: BloomSpacing.md,
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.arrow_back, color: headerFg),
                        ),
                      Expanded(
                        child: Text(
                          appState.tr('Profile', 'Profile'),
                          style: BloomTypography.headlineMd(color: headerFg),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                        onTap: () => showBloomStreakSheet(
                          context: context,
                          streakDays: appState.streakDays,
                          bestStreakDays: appState.bestStreakDays,
                          studiedToday: appState.studiedToday,
                          last7Days: appState.last7DaysActivity,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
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
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        BloomSpacing.pageMargin,
                        BloomSpacing.md,
                        BloomSpacing.pageMargin,
                        0,
                      ),
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                // 1. Student Identity Card (Exact Stitch Layout, Fully Interactive)
                BloomCard(
                  radius: BloomRadius.xl,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(BloomRadius.full),
                            onTap: () => _editName(context),
                            child: Container(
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
                          ),
                          const SizedBox(width: BloomSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(
                                    BloomRadius.sm,
                                  ),
                                  onTap: () => _editName(context),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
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
                                  ),
                                ),
                                Text(
                                  'Future LPT • ${appState.trackSummary}',
                                  style: BloomTypography.bodyMd(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  borderRadius: BorderRadius.circular(
                                    BloomRadius.full,
                                  ),
                                  onTap: () =>
                                      _openTrackAndExamDateSheet(context),
                                  child: Container(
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
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      // 3-Column Interactive Stat Row (Days left | Drills | Saved)
                      Row(
                        children: [
                          Expanded(
                            child: _IdentityStatTile(
                              value: days == null ? '--' : '$days',
                              label: appState.tr('Days left', 'Araw na natitira'),
                              onTap: () => _openTrackAndExamDateSheet(context),
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _IdentityStatTile(
                              value: '${appState.drillsCompleted}',
                              label: appState.tr('Drills', 'Mga Drill'),
                              onTap: () {
                                Navigator.of(context).pop();
                                onOpenProgress?.call();
                              },
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: _IdentityStatTile(
                              value: '${appState.bookmarkedCount}',
                              label: appState.tr('Saved', 'Naka-save'),
                              onTap: () => _handleOpenSavedQuestions(context),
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
                  appState.tr('Study Preferences', 'Mga Kagustuhan sa Pag-aaral'),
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
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  BloomRadius.sm,
                                ),
                                onTap: () => _pickReminderTime(context),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appState.tr(
                                          'Daily Study Reminder',
                                          'Araw-araw na Paalala',
                                        ),
                                        style: BloomTypography.titleMd(
                                          color: cs.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        appState.studyRemindersEnabled
                                            ? '${appState.studyReminderTimeLabel} every day • Tap to change'
                                            : '${appState.studyReminderTimeLabel} (off • tap to set time)',
                                        style: BloomTypography.bodyMd(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      if (appState.studyRemindersEnabled) ...[
                                        const SizedBox(height: 6),
                                        InkWell(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.full,
                                          ),
                                          onTap: () async {
                                            final granted = await HomeWidgetBridge
                                                .requestNotificationPermission();
                                            final sent = granted
                                                ? await HomeWidgetBridge
                                                    .sendTestNotification()
                                                : false;
                                            if (context.mounted) {
                                              _showSnack(
                                                context,
                                                sent
                                                    ? 'Pop-up notification sent!'
                                                    : 'Please allow notifications in Android Settings to see pop-up alerts.',
                                              );
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: cs.primaryContainer,
                                              borderRadius: BorderRadius.circular(
                                                BloomRadius.full,
                                              ),
                                            ),
                                            child: Text(
                                              'Send Test Pop-up',
                                              style: BloomTypography.labelSm(
                                                color: cs.onPrimaryContainer,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Switch(
                              activeThumbColor: BloomColors.onPrimary,
                              activeTrackColor: BloomColors.primary,
                              value: appState.studyRemindersEnabled,
                              onChanged: (v) async {
                                await appState.setStudyRemindersEnabled(v);
                                if (v) {
                                  final hasPerm = await HomeWidgetBridge
                                      .checkNotificationPermission();
                                  if (hasPerm == false) {
                                    final granted = await HomeWidgetBridge
                                        .requestNotificationPermission();
                                    if (!granted) {
                                      await appState
                                          .setStudyRemindersEnabled(false);
                                      if (context.mounted) {
                                        _showSnack(
                                          context,
                                          appState.tr(
                                            'Please allow notifications in Android Settings to enable daily study reminders.',
                                            'Payagan ang notifications sa Android Settings para gumana ang paalala.',
                                          ),
                                        );
                                      }
                                      return;
                                    }
                                    await appState
                                        .setStudyRemindersEnabled(true);
                                  }
                                }
                                if (context.mounted) {
                                  _showSnack(
                                    context,
                                    v
                                        ? appState.tr(
                                            'Daily study reminder turned on (${appState.studyReminderTimeLabel}).',
                                            'Naka-on ang paalala tuwing ${appState.studyReminderTimeLabel}.',
                                          )
                                        : appState.tr(
                                            'Daily study reminder turned off.',
                                            'Naka-off ang araw-araw na paalala.',
                                          ),
                                  );
                                }
                              },
                            ),
                          ],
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
                          activeThumbColor: BloomColors.onPrimary,
                          activeTrackColor: BloomColors.primary,
                          title: Text(
                            appState.tr('Dark Mode', 'Dark Mode'),
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          subtitle: Text(
                            appState.tr(
                              'Warm espresso theme for night study',
                              'Madilim na tema para sa pag-aaral sa gabi',
                            ),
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
                        title: appState.tr(
                          'Home Screen Widget',
                          'Home Screen Widget',
                        ),
                        subtitle: appState.tr(
                          'Add Today\'s Mini Drill to your phone home screen',
                          'Ilagay ang Today\'s Mini Drill sa home screen ng telepono',
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HomeWidgetSettingsScreen(
                                appState: appState,
                                onOpenApp: () {
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                  onOpenHome?.call();
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      _PreferenceActionRow(
                        title: appState.tr(
                          'Display & Accessibility',
                          'Display at Accessibility',
                        ),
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
                  appState.tr('Account', 'Account'),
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
                        label: appState.tr(
                          'Specialization & Exam Date',
                          'Espesyalisasyon at Petsa ng Exam',
                        ),
                        onTap: () => _openTrackAndExamDateSheet(context),
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: Icons.bookmark_outline,
                        label:
                            '${appState.tr('Saved Questions', 'Naka-save na Tanong')} (${appState.bookmarkedCount})',
                        onTap: () => _handleOpenSavedQuestions(context),
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: appState.isPreviewMode
                            ? Icons.person_add_outlined
                            : (appState.hasPendingSync
                                ? Icons.cloud_upload_outlined
                                : Icons.cloud_done_outlined),
                        label: appState.isPreviewMode
                            ? appState.tr(
                                'Create Account to Sync',
                                'Gumawa ng Account para Mag-sync',
                              )
                            : (appState.isSyncing
                                ? appState.tr(
                                    'Syncing with Supabase...',
                                    'Nagsi-sync sa Supabase...',
                                  )
                                : 'Cloud Sync (${appState.userEmail ?? 'Connected'})'),
                        trailing: appState.isSyncing
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.secondary,
                                ),
                              )
                            : null,
                        onTap: () => _handleCloudSync(context),
                      ),
                      const Divider(height: 1),
                      _AccountRow(
                        icon: Icons.delete_outline,
                        label: appState.tr(
                          'Reset All Progress',
                          'I-reset ang Lahat ng Progreso',
                        ),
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
                    onPressed: () => _handleLogOut(context),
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
                      appState.isPreviewMode
                          ? appState.tr(
                              'Exit Preview & Sign In',
                              'Lumabas sa Preview at Mag-sign In',
                            )
                          : appState.tr('Log Out', 'Mag-log Out'),
                      style: BloomTypography.labelLg(color: cs.error),
                    ),
                  ),
                ),
                      ],
                    ),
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
  const _IdentityStatTile({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(BloomRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: BloomSpacing.sm,
            horizontal: BloomSpacing.xs,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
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
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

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
            trailing ?? Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({
    required this.initialName,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
  });

  final String initialName;
  final String title;
  final String cancelLabel;
  final String saveLabel;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: cs.surface,
      title: Text(
        widget.title,
        style: BloomTypography.titleLg(color: cs.onSurface),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(36),
        ],
        onSubmitted: (value) => Navigator.pop(context, value),
        decoration: const InputDecoration(hintText: 'e.g., Maria Clara Santos'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(widget.saveLabel),
        ),
      ],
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
