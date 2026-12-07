import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'materials_screen.dart';
import 'settings_screen.dart';

/// Official Stitch "Profile Page (Social Style)" — Instagram-inspired, 100% live:
/// - Top bar with handle, interactive Streak pill, and Settings gear icon
/// - Cover photo banner with upload/remove camera control & Batch pill
/// - Circular profile photo (uploadable from gallery) + verified check + 3 live stats
/// - Name, track, editable bio, and 2 actions: Edit Profile & Share Progress
/// - Featured Achievements (strictly max 3, customizable & persisted)
/// - 3 live tabs: Activity, Badges, Saved
class ProfileScreen extends StatefulWidget {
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

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  int _activeTab = 0; // 0 = Activity, 1 = Badges, 2 = Saved

  BloomAppState get appState => widget.appState;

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

  String _batchLabel(DateTime? date) {
    if (date == null) {
      return appState.tr('Future LPT', 'Future LPT');
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return 'Batch ${months[date.month - 1]} ${date.year}';
  }

  bool _hasValidLocalFile(String? path) {
    if (kIsWeb || path == null || path.isEmpty) return false;
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          appState: appState,
          onExitPreviewToAuth: widget.onExitPreviewToAuth,
          onOpenHome: widget.onOpenHome,
        ),
      ),
    );
  }

  Future<void> _pickImage({required bool isCover}) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: isCover ? 1400 : 720,
        maxHeight: isCover ? 700 : 720,
        imageQuality: 85,
      );
      if (picked == null) return;
      if (isCover) {
        await appState.setCoverPhotoPath(picked.path);
        _showSnack(
          appState.tr('Cover photo updated!', 'Na-update ang cover photo!'),
        );
      } else {
        await appState.setProfilePhotoPath(picked.path);
        _showSnack(
          appState.tr('Profile photo updated!', 'Na-update ang profile photo!'),
        );
      }
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not open gallery on this device.',
          'Hindi mabuksan ang gallery sa device na ito.',
        ),
      );
    }
  }

  Future<void> _showPhotoOptionsSheet({required bool isCover}) async {
    final cs = Theme.of(context).colorScheme;
    final hasPhoto = _hasValidLocalFile(
      isCover ? appState.coverPhotoPath : appState.profilePhotoPath,
    );
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.md,
            BloomSpacing.xl,
            BloomSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              Text(
                isCover
                    ? appState.tr('Cover Photo', 'Cover Photo')
                    : appState.tr('Profile Photo', 'Profile Photo'),
                style: BloomTypography.headlineMd(color: cs.secondary),
              ),
              const SizedBox(height: BloomSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: cs.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  appState.tr('Upload from Gallery', 'Pumili mula sa Gallery'),
                  style: BloomTypography.titleMd(color: cs.onSurface),
                ),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImage(isCover: isCover);
                },
              ),
              if (hasPhoto)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: cs.errorContainer,
                    child: Icon(
                      Icons.delete_outline,
                      color: cs.onErrorContainer,
                    ),
                  ),
                  title: Text(
                    appState.tr('Remove Photo', 'Alisin ang Larawan'),
                    style: BloomTypography.titleMd(color: cs.error),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    if (isCover) {
                      await appState.setCoverPhotoPath(null);
                    } else {
                      await appState.setProfilePhotoPath(null);
                    }
                    _showSnack(
                      appState.tr('Photo removed.', 'Naalis na ang larawan.'),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditProfileSheet() async {
    final cs = Theme.of(context).colorScheme;
    final initialName = appState.learnerName == 'Future Teacher' ||
            appState.learnerName == 'Guro'
        ? ''
        : appState.learnerName;

    final result = await showModalBottomSheet<({String? name, String bio})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => _EditProfileSheet(
        appState: appState,
        initialName: initialName,
        initialBio: appState.profileBio,
        onPickProfilePhoto: () {
          Navigator.pop(sheetCtx);
          _pickImage(isCover: false);
        },
        onPickCoverPhoto: () {
          Navigator.pop(sheetCtx);
          _pickImage(isCover: true);
        },
      ),
    );

    if (result == null || !mounted) return;
    if (result.name != null && result.name!.isNotEmpty) {
      await appState.updateProfile(learnerName: result.name);
    }
    await appState.setProfileBio(result.bio);
    if (!mounted) return;
    _showSnack(
      appState.tr('Profile updated!', 'Na-update ang profile!'),
    );
  }

  Future<void> _shareProgress() async {
    final acc = appState.averagePracticeAccuracy;
    final days = appState.daysUntilExam;
    final accPart = acc != null ? '$acc% accuracy' : 'getting started';
    final daysPart = days != null ? ' • ${days}d until LPT' : '';
    final summary =
        'Daisies & Drills: Bloom LPT\n'
        '${appState.learnerName} (${appState.trackSummary})\n'
        '${appState.streakDays}-day streak • ${appState.drillsCompleted} drills • $accPart$daysPart\n'
        'Blooming one drill at a time!';
    await Clipboard.setData(ClipboardData(text: summary));
    _showSnack(
      appState.tr(
        'Progress summary copied! Ready to paste & share.',
        'Nakopya na ang iyong progreso! Handa nang i-share.',
      ),
    );
  }

  Future<void> _pickExamDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rawInitial =
        appState.targetExamDate ?? today.add(const Duration(days: 60));
    final initial = rawInitial.isBefore(today) ? today : rawInitial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      await appState.updateProfile(targetExamDate: picked);
      _showSnack(
        appState.tr(
          'Target LPT exam date updated.',
          'Na-update ang target na petsa ng LPT.',
        ),
      );
    }
  }

  List<_MilestoneItem> _buildMilestones() {
    final completedModules =
        appState.modules.where((m) => m.progress >= 1.0).length;
    final hasMock = appState.recentSessions.any((s) => s.isTimedExam);
    final accuracy = appState.averagePracticeAccuracy ?? 0;
    final hasAccuracy = appState.averagePracticeAccuracy != null;

    return [
      _MilestoneItem(
        id: 'first_bloom',
        icon: Icons.wb_sunny_rounded,
        title: 'First Bloom',
        subtitle: 'Complete 1st drill',
        unlocked: appState.drillsCompleted >= 1,
        progressLabel: appState.drillsCompleted >= 1 ? 'Unlocked' : '0 / 1 drill',
      ),
      _MilestoneItem(
        id: 'streak_3',
        icon: Icons.local_florist_rounded,
        title: '3-Day Streak',
        subtitle: '3 days in a row',
        unlocked: appState.bestStreakDays >= 3,
        progressLabel: appState.bestStreakDays >= 3
            ? 'Unlocked'
            : '${appState.bestStreakDays} / 3d',
      ),
      _MilestoneItem(
        id: 'streak_7',
        icon: Icons.local_fire_department_rounded,
        title: 'Early Bird',
        subtitle: '7-day study streak',
        unlocked: appState.bestStreakDays >= 7,
        progressLabel: appState.bestStreakDays >= 7
            ? 'Unlocked'
            : '${appState.bestStreakDays} / 7d',
      ),
      _MilestoneItem(
        id: 'passing_pace',
        icon: Icons.workspace_premium_rounded,
        title: 'Passing Pace',
        subtitle: '75%+ accuracy',
        unlocked: hasAccuracy && accuracy >= 75,
        progressLabel: hasAccuracy
            ? (accuracy >= 75 ? '$accuracy% avg' : '$accuracy% / 75%')
            : '0% / 75%',
      ),
      _MilestoneItem(
        id: 'mock_challenger',
        icon: Icons.timer_rounded,
        title: 'Mock Ready',
        subtitle: 'Finish mock exam',
        unlocked: hasMock,
        progressLabel: hasMock ? 'Unlocked' : '0 / 1 exam',
      ),
      _MilestoneItem(
        id: 'dedicated_reader',
        icon: Icons.menu_book_rounded,
        title: 'Bookworm',
        subtitle: '3 PRC reviewers',
        unlocked: completedModules >= 3,
        progressLabel: completedModules >= 3
            ? 'Unlocked'
            : '$completedModules / 3 done',
      ),
    ];
  }

  List<_MilestoneItem> _resolveFeatured(List<_MilestoneItem> all) {
    final pinnedIds = appState.featuredMilestoneIds;
    if (pinnedIds.isNotEmpty) {
      final byId = {for (final m in all) m.id: m};
      final chosen = pinnedIds
          .map((id) => byId[id])
          .whereType<_MilestoneItem>()
          .take(3)
          .toList();
      if (chosen.isNotEmpty) return chosen;
    }
    // Default: show up to 3 unlocked milestones first, filling up to 3 total
    final unlocked = all.where((m) => m.unlocked).toList();
    final locked = all.where((m) => !m.unlocked).toList();
    return [...unlocked, ...locked].take(3).toList();
  }

  Future<void> _openFeaturedPicker(List<_MilestoneItem> all) async {
    final cs = Theme.of(context).colorScheme;
    final selected = _resolveFeatured(all).map((m) => m.id).toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.xl,
                  BloomSpacing.md,
                  BloomSpacing.xl,
                  BloomSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cs.outlineVariant,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                      ),
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          appState.tr(
                            'Featured Achievements',
                            'Mga Paboritong Badge',
                          ),
                          style: BloomTypography.headlineMd(color: cs.secondary),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            '${selected.length} / 3 max',
                            style: BloomTypography.labelSm(
                              color: cs.onPrimaryContainer,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appState.tr(
                        'Pick up to 3 achievements to showcase on your profile.',
                        'Pumili ng hanggang 3 badge na ipapakita sa iyong profile.',
                      ),
                      style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                          .copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    ...all.map((m) {
                      final isPicked = selected.contains(m.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: BloomSpacing.xs),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                          onTap: () {
                            setSheetState(() {
                              if (isPicked) {
                                selected.remove(m.id);
                              } else if (selected.length < 3) {
                                selected.add(m.id);
                              } else {
                                _showSnack(
                                  appState.tr(
                                    'Maximum of 3 featured achievements allowed.',
                                    'Hanggang 3 badge lang ang maaaring piliin.',
                                  ),
                                );
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isPicked
                                  ? cs.primaryContainer
                                  : cs.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.md),
                              border: Border.all(
                                color: isPicked
                                    ? BloomColors.primary
                                    : cs.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  m.icon,
                                  size: 20,
                                  color: m.unlocked
                                      ? cs.secondary
                                      : cs.onSurfaceVariant,
                                ),
                                const SizedBox(width: BloomSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        style: BloomTypography.titleMd(
                                          color: cs.onSurface,
                                        ),
                                      ),
                                      Text(
                                        '${m.subtitle} • ${m.progressLabel}',
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isPicked
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: isPicked
                                      ? BloomColors.success
                                      : cs.outline,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: BloomSpacing.md),
                    BloomPrimaryButton(
                      label: appState.tr(
                        'Save Featured (${selected.length}/3)',
                        'I-save (${selected.length}/3)',
                      ),
                      icon: Icons.check_rounded,
                      onPressed: () async {
                        await appState.setFeaturedMilestoneIds(selected);
                        if (!sheetCtx.mounted) return;
                        Navigator.pop(sheetCtx);
                        _showSnack(
                          appState.tr(
                            'Featured achievements updated!',
                            'Na-update na ang mga napiling badge!',
                          ),
                        );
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final days = appState.daysUntilExam;
        final initials = _initialsFor(appState.learnerName);
        final accuracy = appState.averagePracticeAccuracy ?? 0;
        final hasAccuracy = appState.averagePracticeAccuracy != null;
        final milestones = _buildMilestones();
        final featured = _resolveFeatured(milestones);
        final unlockedCount = milestones.where((m) => m.unlocked).length;
        final savedModules =
            appState.modules.where((m) => m.isSaved).toList(growable: false);
        final hasCover = _hasValidLocalFile(appState.coverPhotoPath);
        final hasAvatar = _hasValidLocalFile(appState.profilePhotoPath);
        final bioText = appState.profileBio.isNotEmpty
            ? appState.profileBio
            : appState.tr(
                'Future Licensed Professional Teacher blooming one drill at a time.',
                'Future LPT — isang drill bawat araw tungo sa lisensya.',
              );

        return Scaffold(
          backgroundColor: cs.surface,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Sticky Social-Style Top Bar: Back + @handle + Streak Pill + Settings Gear
                Container(
                  decoration: BoxDecoration(
                    color: cs.surface,
                    border: Border(
                      bottom: BorderSide(color: cs.outlineVariant),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.pageMargin,
                          vertical: BloomSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            if (Navigator.of(context).canPop()) ...[
                              IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                icon: Icon(
                                  Icons.arrow_back,
                                  size: 20,
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                            const Spacer(),
                            InkWell(
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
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
                                      color: cs.secondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${appState.streakDays}d streak',
                                      style: BloomTypography.labelMd(
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: appState.tr('Settings', 'Mga Setting'),
                              onPressed: _openSettings,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: Icon(
                                Icons.settings_outlined,
                                size: 21,
                                color: cs.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Scrollable Social Profile Content
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.only(bottom: BloomSpacing.section),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Cover Photo Banner + Batch Pill + Camera Button
                            SizedBox(
                              height: 132,
                              width: double.infinity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (hasCover)
                                    Image.file(
                                      File(appState.coverPhotoPath!),
                                      fit: BoxFit.cover,
                                    )
                                  else
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: isDark
                                              ? const [
                                                  BloomColors.darkSurfaceLow,
                                                  Color(0xFF3A2B12),
                                                ]
                                              : const [
                                                  BloomColors.primary,
                                                  Color(0xFFFFDE6A),
                                                ],
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            top: -24,
                                            right: -20,
                                            child: Container(
                                              width: 110,
                                              height: 110,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: BloomColors
                                                    .primaryContainer
                                                    .withValues(
                                                  alpha: isDark ? 0.12 : 0.45,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: -20,
                                            left: -24,
                                            child: Container(
                                              width: 84,
                                              height: 84,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: BloomColors
                                                    .primaryContainer
                                                    .withValues(
                                                  alpha: isDark ? 0.08 : 0.35,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  // Top-left Batch Pill
                                  Positioned(
                                    top: 12,
                                    left: BloomSpacing.pageMargin,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cs.surfaceContainerLowest
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.full,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.school_rounded,
                                            size: 14,
                                            color: cs.secondary,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            _batchLabel(
                                              appState.targetExamDate,
                                            ),
                                            style: BloomTypography.labelSm(
                                              color: cs.secondary,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Bottom-right Change Cover Camera Button
                                  Positioned(
                                    bottom: 10,
                                    right: BloomSpacing.pageMargin,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.full,
                                      ),
                                      onTap: () => _showPhotoOptionsSheet(
                                        isCover: true,
                                      ),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: cs.surfaceContainerLowest,
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x22000000),
                                              blurRadius: 6,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.photo_camera_outlined,
                                          size: 18,
                                          color: cs.secondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 2. Profile Identity Block (Avatar + 3 Stats + Name + Bio + Edit/Share)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                BloomSpacing.pageMargin,
                                BloomSpacing.md,
                                BloomSpacing.pageMargin,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      InkWell(
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.full,
                                        ),
                                        onTap: () => _showPhotoOptionsSheet(
                                          isCover: false,
                                        ),
                                        child: Stack(
                                          children: [
                                            Container(
                                              width: 80,
                                              height: 80,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: BloomColors.primary,
                                                border: Border.all(
                                                  color:
                                                      cs.surfaceContainerLowest,
                                                  width: 3,
                                                ),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Color(0x183A1D0C),
                                                    blurRadius: 10,
                                                    offset: Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              clipBehavior: Clip.antiAlias,
                                              alignment: Alignment.center,
                                              child: hasAvatar
                                                  ? Image.file(
                                                      File(
                                                        appState
                                                            .profilePhotoPath!,
                                                      ),
                                                      width: 80,
                                                      height: 80,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : Text(
                                                      initials,
                                                      style: BloomTypography
                                                          .headlineLg(
                                                        color: BloomColors
                                                            .onPrimary,
                                                      ),
                                                    ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              bottom: 0,
                                              child: Container(
                                                width: 24,
                                                height: 24,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: appState.isSignedIn
                                                      ? BloomColors.success
                                                      : cs.secondary,
                                                  border: Border.all(
                                                    color: cs
                                                        .surfaceContainerLowest,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Icon(
                                                  appState.isSignedIn
                                                      ? Icons.check
                                                      : Icons
                                                          .photo_camera_outlined,
                                                  size: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: BloomSpacing.md),
                                      Expanded(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            _ProfileStatColumn(
                                              value:
                                                  '${appState.drillsCompleted}',
                                              label: 'Drills',
                                              onTap: widget.onOpenProgress,
                                            ),
                                            _ProfileStatColumn(
                                              value: hasAccuracy
                                                  ? '$accuracy%'
                                                  : '--',
                                              label: 'Readiness',
                                              onTap: widget.onOpenProgress,
                                            ),
                                            _ProfileStatColumn(
                                              value: days != null
                                                  ? '${days}d'
                                                  : 'Set',
                                              label: 'To Exam',
                                              onTap: _pickExamDate,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: BloomSpacing.md),
                                  Text(
                                    appState.learnerName,
                                    style: BloomTypography.headlineMd(
                                      color: cs.secondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    appState.trackSummary,
                                    style: BloomTypography.labelMd(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    bioText,
                                    style: BloomTypography.bodyMd(
                                      color: cs.onSurface,
                                    ).copyWith(fontSize: 13.5),
                                  ),
                                  const SizedBox(height: BloomSpacing.md),

                                  // 2 Action Buttons: Edit Profile + Share Progress (NO duplicate Settings button!)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: _openEditProfileSheet,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                BloomColors.primary,
                                            foregroundColor:
                                                BloomColors.onPrimary,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.md,
                                              ),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 16,
                                          ),
                                          label: Text(
                                            appState.tr(
                                              'Edit Profile',
                                              'I-edit ang Profile',
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: BloomTypography.labelLg(
                                              color: BloomColors.onPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: BloomSpacing.sm),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: _shareProgress,
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor:
                                                cs.surfaceContainerLowest,
                                            foregroundColor: cs.secondary,
                                            side: BorderSide(
                                              color: cs.outlineVariant,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.md,
                                              ),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.share_outlined,
                                            size: 16,
                                          ),
                                          label: Text(
                                            appState.tr(
                                              'Share Progress',
                                              'I-share',
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: BloomTypography.labelLg(
                                              color: cs.secondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: BloomSpacing.lg),

                                  // 3. Featured Achievements (Max 3, Interactive & Persisted)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          appState.tr(
                                            'Featured Achievements',
                                            'Mga Paboritong Badge',
                                          ),
                                          style: BloomTypography.titleMd(
                                            color: cs.secondary,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.full,
                                        ),
                                        onTap: () =>
                                            _openFeaturedPicker(milestones),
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
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${featured.length}/3 • Edit',
                                                style: BloomTypography.labelSm(
                                                  color: cs.onPrimaryContainer,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: BloomSpacing.sm),
                                  Row(
                                    children: List.generate(featured.length, (i) {
                                      final m = featured[i];
                                      return Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: i < featured.length - 1
                                                ? BloomSpacing.sm
                                                : 0,
                                          ),
                                          child: BloomCard(
                                            onTap: () =>
                                                _openFeaturedPicker(milestones),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 12,
                                            ),
                                            child: Column(
                                              children: [
                                                Container(
                                                  width: 38,
                                                  height: 38,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: m.unlocked
                                                        ? cs.primaryContainer
                                                        : cs.surfaceContainer,
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Icon(
                                                    m.icon,
                                                    size: 19,
                                                    color: m.unlocked
                                                        ? cs.secondary
                                                        : cs.onSurfaceVariant,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  m.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: BloomTypography.labelMd(
                                                    color: cs.secondary,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  m.progressLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: BloomTypography.labelSm(
                                                    color: m.unlocked
                                                        ? BloomColors.success
                                                        : cs.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),

                                  const SizedBox(height: BloomSpacing.lg),

                                  // 4. Instagram-Style Underline Tabs: Activity | Badges | Saved
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: cs.outlineVariant,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        _SocialProfileTab(
                                          icon: Icons.dynamic_feed_outlined,
                                          label: appState.tr(
                                            'Activity',
                                            'Aktibidad',
                                          ),
                                          selected: _activeTab == 0,
                                          onTap: () =>
                                              setState(() => _activeTab = 0),
                                        ),
                                        _SocialProfileTab(
                                          icon: Icons.workspace_premium_outlined,
                                          label: 'Badges ($unlockedCount)',
                                          selected: _activeTab == 1,
                                          onTap: () =>
                                              setState(() => _activeTab = 1),
                                        ),
                                        _SocialProfileTab(
                                          icon: Icons.bookmark_outline,
                                          label:
                                              'Saved (${appState.bookmarkedCount})',
                                          selected: _activeTab == 2,
                                          onTap: () =>
                                              setState(() => _activeTab = 2),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: BloomSpacing.md),

                                  // 5. Active Tab Content
                                  if (_activeTab == 0)
                                    _buildActivityTab(context, cs)
                                  else if (_activeTab == 1)
                                    _buildMilestonesTab(
                                      context,
                                      cs,
                                      milestones,
                                      unlockedCount,
                                    )
                                  else
                                    _buildSavedTab(context, cs, savedModules),
                                ],
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildActivityTab(BuildContext context, ColorScheme cs) {
    final posts = appState.profilePosts;
    final sessions = appState.recentSessions;
    final hasAvatar = _hasValidLocalFile(appState.profilePhotoPath);
    final initials = _initialsFor(appState.learnerName);

    if (posts.isEmpty && sessions.isEmpty) {
      return BloomCard(
        child: Column(
          children: [
            Icon(Icons.quiz_outlined, size: 32, color: cs.onSurfaceVariant),
            const SizedBox(height: BloomSpacing.sm),
            Text(
              appState.tr(
                'No study activity yet',
                'Wala pang aktibidad sa pag-aaral',
              ),
              style: BloomTypography.titleMd(color: cs.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              appState.tr(
                'Finish a quiz or mock exam and tap "Share to Profile" to post your milestone here.',
                'Tapusin ang isang quiz o mock exam at i-tap ang "Share to Profile" para mai-post dito.',
              ),
              textAlign: TextAlign.center,
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                  .copyWith(fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stitch Social-Style Shared Quiz Posts
        ...posts.map((post) {
          final passed = post.scorePercent >= 75;
          return Padding(
            padding: const EdgeInsets.only(bottom: BloomSpacing.md),
            child: BloomCard(
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: BloomColors.primary,
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: hasAvatar
                            ? Image.file(
                                File(appState.profilePhotoPath!),
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                              )
                            : Text(
                                initials,
                                style: BloomTypography.labelLg(
                                  color: BloomColors.onPrimary,
                                ),
                              ),
                      ),
                      const SizedBox(width: BloomSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.learnerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.titleMd(
                                color: cs.secondary,
                              ),
                            ),
                            Text(
                              '${post.relativeTimeLabel} • ${post.isTimedExam ? 'Mock Exam' : 'Practice Drill'}',
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: passed
                              ? BloomColors.successContainer
                              : cs.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          passed
                              ? '${post.scorePercent}% Passed'
                              : '${post.scorePercent}% Review',
                          style: BloomTypography.labelSm(
                            color: passed
                                ? BloomColors.onSuccessContainer
                                : cs.onPrimaryContainer,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        tooltip: 'Delete post',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: () => appState.deleteProfilePost(post.id),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (post.caption.isNotEmpty) ...[
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      post.caption,
                      style: BloomTypography.bodyMd(color: cs.onSurface)
                          .copyWith(fontSize: 13.5),
                    ),
                  ],
                  const SizedBox(height: BloomSpacing.sm),
                  // Embedded Stitch Quiz Result Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          post.isTimedExam
                              ? Icons.timer_rounded
                              : Icons.quiz_rounded,
                          size: 19,
                          color: cs.secondary,
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.quizTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BloomTypography.labelLg(
                                  color: cs.secondary,
                                ),
                              ),
                              if (post.subtitle.isNotEmpty)
                                Text(
                                  post.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BloomTypography.labelSm(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: BloomSpacing.sm),
                        Text(
                          '${post.correctCount} / ${post.totalItems}',
                          style: BloomTypography.metricMd(color: cs.secondary)
                              .copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        // Recent Sessions History below shared posts
        if (sessions.isNotEmpty) ...[
          if (posts.isNotEmpty) ...[
            const SizedBox(height: BloomSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
              child: Text(
                appState.tr('Recent Drills', 'Mga Huling Drill'),
                style: BloomTypography.labelLg(color: cs.onSurfaceVariant),
              ),
            ),
          ],
          ...sessions.take(8).map((s) {
            final passed = s.scorePercent >= 75;
            return Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
              child: BloomCard(
                padding: const EdgeInsets.all(BloomSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: passed
                            ? BloomColors.successContainer
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.md),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        s.isTimedExam
                            ? Icons.timer_outlined
                            : Icons.quiz_outlined,
                        size: 20,
                        color: passed
                            ? BloomColors.onSuccessContainer
                            : cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${s.correctCount} / ${s.totalItems} correct • ${s.dateLabel}',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BloomSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: passed
                            ? BloomColors.successContainer
                            : cs.surfaceContainer,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                      child: Text(
                        '${s.scorePercent}%',
                        style: BloomTypography.metricMd(
                          color: passed
                              ? BloomColors.onSuccessContainer
                              : cs.secondary,
                        ).copyWith(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildMilestonesTab(
    BuildContext context,
    ColorScheme cs,
    List<_MilestoneItem> milestones,
    int unlockedCount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...milestones.map((m) {
          return Padding(
            padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
            child: BloomCard(
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: m.unlocked
                          ? cs.primaryContainer
                          : cs.surfaceContainer,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      m.icon,
                      size: 21,
                      color: m.unlocked ? cs.secondary : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.title,
                          style: BloomTypography.titleMd(
                            color: m.unlocked
                                ? cs.onSurface
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          m.subtitle,
                          style: BloomTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ).copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: m.unlocked
                          ? BloomColors.successContainer
                          : cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      m.progressLabel,
                      style: BloomTypography.labelSm(
                        color: m.unlocked
                            ? BloomColors.onSuccessContainer
                            : cs.onSurfaceVariant,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSavedTab(
    BuildContext context,
    ColorScheme cs,
    List<StudyModule> savedModules,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BloomCard(
          onTap: appState.bookmarkedCount > 0 &&
                  widget.onOpenSavedQuestions != null
              ? widget.onOpenSavedQuestions
              : null,
          padding: const EdgeInsets.all(BloomSpacing.md),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.bookmark_rounded,
                  size: 20,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: BloomSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appState.tr('Saved Questions', 'Mga Naka-save na Tanong'),
                      style: BloomTypography.titleMd(color: cs.onSurface),
                    ),
                    Text(
                      appState.bookmarkedCount == 0
                          ? appState.tr(
                              'Tap the bookmark icon during a quiz to save items.',
                              'I-tap ang bookmark habang nag-qu-quiz para mai-save ang tanong.',
                            )
                          : '${appState.bookmarkedCount} bookmarked ${appState.bookmarkedCount == 1 ? 'item' : 'items'} — tap to practice',
                      style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                          .copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              if (appState.bookmarkedCount > 0)
                Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        Text(
          appState.tr(
            'Saved Reviewers (${savedModules.length})',
            'Mga Naka-save na Reviewer (${savedModules.length})',
          ),
          style: BloomTypography.titleMd(color: cs.secondary),
        ),
        const SizedBox(height: BloomSpacing.sm),
        if (savedModules.isEmpty)
          BloomCard(
            child: Text(
              appState.tr(
                'No saved reviewers yet. Bookmark any lesson in the Learn tab to access it quickly here.',
                'Wala pang naka-save na reviewer. I-bookmark ang anumang aralin sa Mag-aral tab para madaling mabalikan dito.',
              ),
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                  .copyWith(fontSize: 13),
            ),
          )
        else
          ...savedModules.map(
            (mod) => Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
              child: BloomCard(
                onTap: () => showStudyModuleReader(
                  context: context,
                  appState: appState,
                  module: mod,
                ),
                padding: const EdgeInsets.all(BloomSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 20,
                      color: cs.secondary,
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mod.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          Text(
                            '${mod.subCategory} • ${(mod.progress * 100).round()}% read',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ).copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MilestoneItem {
  const _MilestoneItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.progressLabel,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool unlocked;
  final String progressLabel;
}

class _ProfileStatColumn extends StatelessWidget {
  const _ProfileStatColumn({
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.md),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Text(
              value,
              style: BloomTypography.metricMd(color: cs.secondary)
                  .copyWith(fontSize: 18),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialProfileTab extends StatelessWidget {
  const _SocialProfileTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? cs.secondary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? cs.secondary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.labelSm(
                    color: selected ? cs.secondary : cs.onSurfaceVariant,
                  ).copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

/// Stateful bottom sheet for editing profile name & bio so TextEditingControllers
/// are disposed strictly inside `State.dispose()` after the modal route finishes
/// its closing animation (preventing `_dependents.isEmpty` assertion errors).
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.appState,
    required this.initialName,
    required this.initialBio,
    required this.onPickProfilePhoto,
    required this.onPickCoverPhoto,
  });

  final BloomAppState appState;
  final String initialName;
  final String initialBio;
  final VoidCallback onPickProfilePhoto;
  final VoidCallback onPickCoverPhoto;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _bioController =
      TextEditingController(text: widget.initialBio);

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final trimmedName = _nameController.text.trim();
    Navigator.of(context).pop<({String? name, String bio})>((
      name: trimmedName.isNotEmpty ? trimmedName : null,
      bio: _bioController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final appState = widget.appState;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          BloomSpacing.xl,
          BloomSpacing.md,
          BloomSpacing.xl,
          BloomSpacing.xl + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              Text(
                appState.tr('Edit Profile', 'I-edit ang Profile'),
                style: BloomTypography.headlineMd(color: cs.secondary),
              ),
              const SizedBox(height: BloomSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onPickProfilePhoto,
                      icon: const Icon(Icons.person_pin_outlined, size: 17),
                      label: Text(
                        appState.tr('Profile Photo', 'Profile Photo'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onPickCoverPhoto,
                      icon: const Icon(Icons.wallpaper_outlined, size: 17),
                      label: Text(
                        appState.tr('Cover Photo', 'Cover Photo'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.md),
              Text(
                appState.tr('Full Name', 'Buong Pangalan'),
                style: BloomTypography.labelMd(color: cs.secondary),
              ),
              const SizedBox(height: BloomSpacing.xs),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(36)],
                decoration: InputDecoration(
                  hintText: 'Maria Clara Santos',
                  filled: true,
                  fillColor: cs.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(BloomRadius.md),
                    borderSide: BorderSide(color: cs.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.md),
              Text(
                appState.tr('Bio / Study Motto', 'Bio / Motto sa Pag-aaral'),
                style: BloomTypography.labelMd(color: cs.secondary),
              ),
              const SizedBox(height: BloomSpacing.xs),
              TextField(
                controller: _bioController,
                maxLines: 2,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(
                  hintText: 'Future LPT blooming one drill at a time!',
                  filled: true,
                  fillColor: cs.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(BloomRadius.md),
                    borderSide: BorderSide(color: cs.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              BloomPrimaryButton(
                label: appState.tr('Save Profile', 'I-save ang Profile'),
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
