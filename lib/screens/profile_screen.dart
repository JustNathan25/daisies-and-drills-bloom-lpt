import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import '../widgets/bloom_image_cropper.dart';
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
  String _badgeFilter = 'all'; // all, unlocked, rare, legendary
  String? _cachedPhotoKey;
  Uint8List? _cachedPhotoBytes;
  String? _cachedCoverKey;
  Uint8List? _cachedCoverBytes;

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

  bool _hasValidPhoto(String? source) {
    if (source == null || source.trim().isEmpty) return false;
    final trimmed = source.trim();
    // Never treat ephemeral browser blob: URLs as valid persisted photos
    // (they expire on reload and cause broken image icons).
    if (trimmed.startsWith('blob:')) return false;
    if (trimmed.startsWith('data:image/') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return true;
    }
    if (kIsWeb) return false;
    try {
      return File(trimmed).existsSync();
    } catch (_) {
      return false;
    }
  }

  Uint8List? _decodeDataUri(String source, {required bool isCover}) {
    if (isCover && _cachedCoverKey == source && _cachedCoverBytes != null) {
      return _cachedCoverBytes;
    }
    if (!isCover && _cachedPhotoKey == source && _cachedPhotoBytes != null) {
      return _cachedPhotoBytes;
    }
    final commaIdx = source.indexOf(',');
    if (commaIdx == -1) return null;
    try {
      final decoded = base64Decode(source.substring(commaIdx + 1));
      if (isCover) {
        _cachedCoverKey = source;
        _cachedCoverBytes = decoded;
      } else {
        _cachedPhotoKey = source;
        _cachedPhotoBytes = decoded;
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  Widget _buildStoredPhoto(
    String source, {
    required bool isCover,
    required Widget fallback,
    double? width,
    double? height,
  }) {
    final trimmed = source.trim();
    if (trimmed.startsWith('data:image/')) {
      final bytes = _decodeDataUri(trimmed, isCover: isCover);
      if (bytes != null) {
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback,
        );
      }
      return fallback;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (kIsWeb) return fallback;
    return Image.file(
      File(trimmed),
      width: width,
      height: height,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => fallback,
    );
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
        maxWidth: isCover ? 1600 : 1024,
        maxHeight: isCover ? 1000 : 1024,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;

      final Uint8List rawBytes = await picked.readAsBytes();
      if (rawBytes.isEmpty || !mounted) return;

      final Uint8List? croppedBytes = await showBloomImageCropper(
        context,
        imageBytes: rawBytes,
        isCover: isCover,
        title: isCover
            ? appState.tr('Crop Cover Photo', 'I-crop ang Cover Photo')
            : appState.tr('Crop Profile Photo', 'I-crop ang Profile Photo'),
        hint: appState.tr(
          'Drag to position • Use slider or pinch to zoom',
          'I-drag para ayusin • Gamitin ang slider para mag-zoom',
        ),
        cancelLabel: appState.tr('Cancel', 'Kanselahin'),
        saveLabel: appState.tr('Save', 'I-save'),
      );

      if (croppedBytes == null || !mounted) return;

      final dataUri = 'data:image/png;base64,${base64Encode(croppedBytes)}';
      if (isCover) {
        _cachedCoverKey = dataUri;
        _cachedCoverBytes = croppedBytes;
        await appState.saveCroppedProfileMedia(
          bytes: croppedBytes,
          isCover: true,
        );
        _showSnack(
          appState.tr('Cover photo updated!', 'Na-update ang cover photo!'),
        );
      } else {
        _cachedPhotoKey = dataUri;
        _cachedPhotoBytes = croppedBytes;
        await appState.saveCroppedProfileMedia(
          bytes: croppedBytes,
          isCover: false,
        );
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
    final hasPhoto = _hasValidPhoto(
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
    final totalModules = appState.modules.length;
    final timedMocks =
        appState.recentSessions.where((s) => s.isTimedExam).toList();
    final hasMock = timedMocks.isNotEmpty;
    final hasPassedMock = timedMocks.any((s) => s.scorePercent >= 75);
    final hasPerfectSession = appState.recentSessions
        .any((s) => s.totalItems >= 5 && s.scorePercent >= 100);
    final accuracy = appState.averagePracticeAccuracy ?? 0;
    final hasAccuracy = appState.averagePracticeAccuracy != null;
    final drills = appState.drillsCompleted;
    final bestStreak = appState.bestStreakDays;
    final savedTotal = appState.bookmarkedCount +
        appState.modules.where((m) => m.isSaved).length;
    final noFloorViolations =
        drills >= 50 && !appState.hasSubjectBelowFifty;
    final topnotcherReady = drills >= 500 &&
        hasAccuracy &&
        accuracy >= 85 &&
        hasPassedMock &&
        !appState.hasSubjectBelowFifty;

    double ratio(num current, num target) =>
        target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0).toDouble();

    return [
      // COMMON — Starter Milestones
      _MilestoneItem(
        id: 'first_bloom',
        icon: Icons.wb_sunny_rounded,
        title: 'First Bloom',
        subtitle: 'Complete your 1st drill',
        howToUnlock:
            'Answer at least 1 LET practice question to start your Bloom LPT journey.',
        rarity: _AchievementRarity.common,
        unlocked: drills >= 1,
        progress: ratio(drills, 1),
        progressLabel: drills >= 1 ? 'Unlocked' : '$drills / 1',
      ),
      _MilestoneItem(
        id: 'lesson_explorer',
        icon: Icons.auto_stories_rounded,
        title: 'Lesson Explorer',
        subtitle: 'Finish 1st active lesson',
        howToUnlock:
            'Complete any active-learning PRC lesson in the Learn tab.',
        rarity: _AchievementRarity.common,
        unlocked: completedModules >= 1,
        progress: ratio(completedModules, 1),
        progressLabel:
            completedModules >= 1 ? 'Unlocked' : '$completedModules / 1',
      ),
      _MilestoneItem(
        id: 'streak_3',
        icon: Icons.local_florist_rounded,
        title: '3-Day Sprout',
        subtitle: '3-day study streak',
        howToUnlock: 'Study for 3 consecutive calendar days.',
        rarity: _AchievementRarity.common,
        unlocked: bestStreak >= 3,
        progress: ratio(bestStreak, 3),
        progressLabel: bestStreak >= 3 ? 'Unlocked' : '$bestStreak / 3d',
      ),
      _MilestoneItem(
        id: 'curator',
        icon: Icons.bookmark_added_rounded,
        title: 'Study Curator',
        subtitle: 'Save 5 questions or lessons',
        howToUnlock:
            'Bookmark at least 5 high-yield questions or lessons for quick revision.',
        rarity: _AchievementRarity.common,
        unlocked: savedTotal >= 5,
        progress: ratio(savedTotal, 5),
        progressLabel: savedTotal >= 5 ? 'Unlocked' : '$savedTotal / 5',
      ),

      // RARE — Consistent Study Habits
      _MilestoneItem(
        id: 'streak_7',
        icon: Icons.local_fire_department_rounded,
        title: '7-Day Bloom',
        subtitle: '7-day study streak',
        howToUnlock:
            'Maintain a full 7-day study streak without breaking your chain.',
        rarity: _AchievementRarity.rare,
        unlocked: bestStreak >= 7,
        progress: ratio(bestStreak, 7),
        progressLabel: bestStreak >= 7 ? 'Unlocked' : '$bestStreak / 7d',
      ),
      _MilestoneItem(
        id: 'passing_pace',
        icon: Icons.workspace_premium_rounded,
        title: 'Passing Pace',
        subtitle: '75%+ avg (≥ 20 items)',
        howToUnlock:
            'Reach at least 75% average practice accuracy after answering 20 or more items.',
        rarity: _AchievementRarity.rare,
        unlocked: drills >= 20 && hasAccuracy && accuracy >= 75,
        progress: drills < 20
            ? ratio(drills, 20) * 0.5
            : ratio(accuracy, 75),
        progressLabel: drills >= 20 && accuracy >= 75
            ? '$accuracy% avg'
            : (drills < 20 ? '$drills/20 Qs' : '$accuracy% / 75%'),
      ),
      _MilestoneItem(
        id: 'mock_challenger',
        icon: Icons.timer_rounded,
        title: 'Mock Challenger',
        subtitle: 'Finish 1st timed mock exam',
        howToUnlock:
            'Complete a full timed Mock Examination under exam countdown pressure.',
        rarity: _AchievementRarity.rare,
        unlocked: hasMock,
        progress: hasMock ? 1.0 : 0.0,
        progressLabel: hasMock ? 'Unlocked' : '0 / 1 exam',
      ),
      _MilestoneItem(
        id: 'dedicated_reader',
        icon: Icons.menu_book_rounded,
        title: 'Bookworm',
        subtitle: 'Complete 5 PRC lessons',
        howToUnlock:
            'Master 5 active-learning PRC lessons across ProfEd, GenEd, or your Major.',
        rarity: _AchievementRarity.rare,
        unlocked: completedModules >= 5,
        progress: ratio(completedModules, 5),
        progressLabel:
            completedModules >= 5 ? 'Unlocked' : '$completedModules / 5',
      ),
      _MilestoneItem(
        id: 'centurion',
        icon: Icons.bolt_rounded,
        title: 'Centurion Driller',
        subtitle: 'Answer 100 LET questions',
        howToUnlock:
            'Build real board stamina by answering 100 cumulative practice questions.',
        rarity: _AchievementRarity.rare,
        unlocked: drills >= 100,
        progress: ratio(drills, 100),
        progressLabel: drills >= 100 ? 'Unlocked' : '$drills / 100',
      ),

      // EPIC — Deep Mastery & Consistency
      _MilestoneItem(
        id: 'flawless_drill',
        icon: Icons.auto_awesome_rounded,
        title: 'Flawless Drill',
        subtitle: '100% on a 5+ item set',
        howToUnlock:
            'Achieve a perfect 100% score on any quiz or drill with at least 5 questions.',
        rarity: _AchievementRarity.epic,
        unlocked: hasPerfectSession,
        progress: hasPerfectSession ? 1.0 : 0.0,
        progressLabel: hasPerfectSession ? 'Unlocked' : '0 / 1 perfect',
      ),
      _MilestoneItem(
        id: 'streak_14',
        icon: Icons.whatshot_rounded,
        title: '14-Day Dedication',
        subtitle: '2-week study streak',
        howToUnlock:
            'Sustain 14 consecutive days of daily LET review—true board-exam grit.',
        rarity: _AchievementRarity.epic,
        unlocked: bestStreak >= 14,
        progress: ratio(bestStreak, 14),
        progressLabel: bestStreak >= 14 ? 'Unlocked' : '$bestStreak / 14d',
      ),
      _MilestoneItem(
        id: 'zero_floor_guardian',
        icon: Icons.shield_rounded,
        title: 'Zero-Floor Guardian',
        subtitle: 'All subjects ≥ 50% (50+ Qs)',
        howToUnlock:
            'Answer at least 50 questions while keeping EVERY active PRC subject at or above the 50% Floor Rule.',
        rarity: _AchievementRarity.epic,
        unlocked: noFloorViolations,
        progress: ratio(drills, 50) * (appState.hasSubjectBelowFifty ? 0.6 : 1.0),
        progressLabel: noFloorViolations
            ? 'Floor Safe'
            : (drills < 50 ? '$drills / 50 Qs' : 'Lift <50% area'),
      ),
      _MilestoneItem(
        id: 'grinder_250',
        icon: Icons.fitness_center_rounded,
        title: '250-Item Grinder',
        subtitle: 'Answer 250 LET questions',
        howToUnlock:
            'Complete 250 cumulative LET practice items across your degree pathway.',
        rarity: _AchievementRarity.epic,
        unlocked: drills >= 250,
        progress: ratio(drills, 250),
        progressLabel: drills >= 250 ? 'Unlocked' : '$drills / 250',
      ),

      // LEGENDARY — Long-Term & Hard-to-Achieve Feats
      _MilestoneItem(
        id: 'streak_30',
        icon: Icons.military_tech_rounded,
        title: '30-Day Iron Discipline',
        subtitle: '30-day unbroken streak',
        howToUnlock:
            'Review every single day for an entire 30-day month. Reserved for the most dedicated Future LPTs.',
        rarity: _AchievementRarity.legendary,
        unlocked: bestStreak >= 30,
        progress: ratio(bestStreak, 30),
        progressLabel: bestStreak >= 30 ? 'Unlocked' : '$bestStreak / 30d',
      ),
      _MilestoneItem(
        id: 'prc_scholar',
        icon: Icons.school_rounded,
        title: 'PRC Scholar',
        subtitle: 'Master every PRC lesson',
        howToUnlock:
            'Complete 100% of all active-learning lessons available for your LET pathway.',
        rarity: _AchievementRarity.legendary,
        unlocked: totalModules > 0 && completedModules >= totalModules,
        progress: ratio(completedModules, totalModules),
        progressLabel: totalModules > 0 && completedModules >= totalModules
            ? 'All Mastered'
            : '$completedModules / $totalModules',
      ),
      _MilestoneItem(
        id: 'board_topnotcher',
        icon: Icons.emoji_events_rounded,
        title: 'Board-Ready Topnotcher',
        subtitle: '500+ Qs • 85%+ avg • Mock ≥75%',
        howToUnlock:
            'The ultimate Bloom LPT honor: answer 500+ questions, hold 85%+ average accuracy, pass a timed Mock Exam (≥75%), and keep zero subjects below 50%.',
        rarity: _AchievementRarity.legendary,
        unlocked: topnotcherReady,
        progress: ((ratio(drills, 500) +
                    ratio(accuracy, 85) +
                    (hasPassedMock ? 1.0 : 0.0) +
                    (!appState.hasSubjectBelowFifty && drills > 0 ? 1.0 : 0.0)) /
                4.0)
            .clamp(0.0, 1.0),
        progressLabel: topnotcherReady ? 'LEGENDARY' : '$drills/500 • $accuracy%',
      ),
    ];
  }

  Future<void> _showAchievementInspector(
    _MilestoneItem item,
    List<_MilestoneItem> all,
  ) async {
    final cs = Theme.of(context).colorScheme;
    final isFeatured = _resolveFeatured(all).any((m) => m.id == item.id);
    final rarityColors = item.rarity.colors(cs);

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
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.unlocked
                        ? rarityColors.bg
                        : cs.surfaceContainer,
                    border: Border.all(
                      color: item.unlocked
                          ? rarityColors.border
                          : cs.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    size: 32,
                    color: item.unlocked
                        ? rarityColors.fg
                        : cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: rarityColors.bg,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      border: Border.all(color: rarityColors.border),
                    ),
                    child: Text(
                      item.rarity.label.toUpperCase(),
                      style: BloomTypography.labelSm(color: rarityColors.fg)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: item.unlocked
                          ? BloomColors.successContainer
                          : cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      item.unlocked
                          ? appState.tr('Unlocked', 'Na-unlock')
                          : appState.tr('In Progress', 'Ginagawa Pa'),
                      style: BloomTypography.labelSm(
                        color: item.unlocked
                            ? BloomColors.onSuccessContainer
                            : cs.onSurfaceVariant,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: BloomTypography.headlineMd(color: cs.secondary),
              ),
              const SizedBox(height: 6),
              Text(
                item.howToUnlock,
                textAlign: TextAlign.center,
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: BloomSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    appState.tr('Progress', 'Progreso'),
                    style: BloomTypography.labelMd(color: cs.secondary),
                  ),
                  Text(
                    '${item.progressLabel} (${(item.progress * 100).round()}%)',
                    style: BloomTypography.metricMd(color: cs.secondary)
                        .copyWith(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              BloomProgressBar(
                value: item.progress,
                fillColor: item.unlocked
                    ? BloomColors.success
                    : BloomColors.primary,
              ),
              const SizedBox(height: BloomSpacing.lg),
              BloomPrimaryButton(
                label: isFeatured
                    ? appState.tr(
                        'Pinned to Featured (Edit)',
                        'Naka-pin sa Featured (Palitan)',
                      )
                    : appState.tr(
                        'Pin to Profile Featured',
                        'I-pin sa Featured ng Profile',
                      ),
                icon: isFeatured
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  if (isFeatured) {
                    _openFeaturedPicker(all);
                  } else {
                    final current =
                        _resolveFeatured(all).map((m) => m.id).toList();
                    final next = [
                      item.id,
                      ...current.where((id) => id != item.id),
                    ].take(3).toList();
                    await appState.setFeaturedMilestoneIds(next);
                    _showSnack(
                      appState.tr(
                        'Pinned "${item.title}" to Featured Achievements!',
                        'Na-pin ang "${item.title}" sa Featured!',
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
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
        final hasCover = _hasValidPhoto(appState.coverPhotoPath);
        final hasAvatar = _hasValidPhoto(appState.profilePhotoPath);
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
                  child: RefreshIndicator(
                    color: BloomColors.secondary,
                    backgroundColor: BloomColors.primary,
                    onRefresh: appState.pullToRefresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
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
                                    _buildStoredPhoto(
                                      appState.coverPhotoPath!,
                                      isCover: true,
                                      fallback: Container(
                                        color: isDark
                                            ? BloomColors.darkSurfaceLow
                                            : BloomColors.primary,
                                      ),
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
                                                  ? _buildStoredPhoto(
                                                      appState
                                                          .profilePhotoPath!,
                                                      isCover: false,
                                                      width: 80,
                                                      height: 80,
                                                      fallback: Text(
                                                        initials,
                                                        style: BloomTypography
                                                            .headlineLg(
                                                          color: BloomColors
                                                              .onPrimary,
                                                        ),
                                                      ),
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
                                            Expanded(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: _ProfileStatColumn(
                                                  value:
                                                      '${appState.drillsCompleted}',
                                                  label: 'Drills',
                                                  onTap: widget.onOpenProgress,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: _ProfileStatColumn(
                                                  value: hasAccuracy
                                                      ? '$accuracy%'
                                                      : '--',
                                                  label: 'Readiness',
                                                  onTap: widget.onOpenProgress,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: _ProfileStatColumn(
                                                  value: days != null
                                                      ? '${days}d'
                                                      : 'Set',
                                                  label: 'To Exam',
                                                  onTap: _pickExamDate,
                                                ),
                                              ),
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
                                                _showAchievementInspector(
                                              m,
                                              milestones,
                                            ),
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
    final hasAvatar = _hasValidPhoto(appState.profilePhotoPath);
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
                            ? _buildStoredPhoto(
                                appState.profilePhotoPath!,
                                isCover: false,
                                width: 36,
                                height: 36,
                                fallback: Text(
                                  initials,
                                  style: BloomTypography.labelLg(
                                    color: BloomColors.onPrimary,
                                  ),
                                ),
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
    final visible = milestones.where((m) {
      switch (_badgeFilter) {
        case 'unlocked':
          return m.unlocked;
        case 'rare':
          return m.rarity == _AchievementRarity.rare ||
              m.rarity == _AchievementRarity.epic;
        case 'legendary':
          return m.rarity == _AchievementRarity.legendary;
        default:
          return true;
      }
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary + Filter Strip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$unlockedCount / ${milestones.length} ${appState.tr('Unlocked', 'Na-unlock')}',
              style: BloomTypography.titleMd(color: cs.secondary),
            ),
            Text(
              appState.tr('Tap any badge to inspect', 'I-tap para suriin'),
              style: BloomTypography.labelSm(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in const [
                ('all', 'All (16)'),
                ('unlocked', 'Unlocked'),
                ('rare', 'Rare & Epic'),
                ('legendary', 'Legendary'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: BloomSpacing.xs),
                  child: ChoiceChip(
                    label: Text(entry.$2),
                    selected: _badgeFilter == entry.$1,
                    onSelected: (_) => setState(() => _badgeFilter = entry.$1),
                    selectedColor: BloomColors.primary,
                    labelStyle: BloomTypography.labelSm(
                      color: _badgeFilter == entry.$1
                          ? BloomColors.onPrimary
                          : cs.secondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: BloomSpacing.md),
        if (visible.isEmpty)
          BloomCard(
            child: Center(
              child: Text(
                appState.tr(
                  'No achievements in this filter yet — keep studying to unlock!',
                  'Wala pang achievement dito — magpatuloy sa pag-aaral!',
                ),
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
            ),
          ),
        ...visible.map((m) {
          final rarityColors = m.rarity.colors(cs);
          return Padding(
            padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
            child: BloomCard(
              onTap: () => _showAchievementInspector(m, milestones),
              borderColor: m.unlocked ? rarityColors.border : cs.outlineVariant,
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: m.unlocked
                              ? rarityColors.bg
                              : cs.surfaceContainer,
                          border: Border.all(
                            color: m.unlocked
                                ? rarityColors.border
                                : cs.outlineVariant,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          m.icon,
                          size: 21,
                          color: m.unlocked
                              ? rarityColors.fg
                              : cs.onSurfaceVariant,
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
                                    m.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: BloomTypography.titleMd(
                                      color: m.unlocked
                                          ? cs.onSurface
                                          : cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: rarityColors.bg,
                                    borderRadius: BorderRadius.circular(
                                      BloomRadius.full,
                                    ),
                                  ),
                                  child: Text(
                                    m.rarity.label,
                                    style: BloomTypography.labelSm(
                                      color: rarityColors.fg,
                                    ).copyWith(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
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
                  if (!m.unlocked && m.progress > 0) ...[
                    const SizedBox(height: 8),
                    BloomProgressBar(value: m.progress),
                  ],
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

enum _AchievementRarity {
  common('Common'),
  rare('Rare'),
  epic('Epic'),
  legendary('Legendary');

  const _AchievementRarity(this.label);
  final String label;

  ({Color bg, Color fg, Color border}) colors(ColorScheme cs) {
    switch (this) {
      case _AchievementRarity.common:
        return (
          bg: cs.primaryContainer,
          fg: cs.onPrimaryContainer,
          border: cs.outlineVariant,
        );
      case _AchievementRarity.rare:
        return (
          bg: BloomColors.successContainer,
          fg: BloomColors.onSuccessContainer,
          border: BloomColors.success.withValues(alpha: 0.45),
        );
      case _AchievementRarity.epic:
        return (
          bg: const Color(0xFFFFE4A3),
          fg: BloomColors.secondary,
          border: BloomColors.primary,
        );
      case _AchievementRarity.legendary:
        return (
          bg: BloomColors.secondary,
          fg: BloomColors.primary,
          border: BloomColors.primary,
        );
    }
  }
}

class _MilestoneItem {
  const _MilestoneItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.howToUnlock,
    required this.rarity,
    required this.unlocked,
    required this.progress,
    required this.progressLabel,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final String howToUnlock;
  final _AchievementRarity rarity;
  final bool unlocked;
  final double progress;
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
