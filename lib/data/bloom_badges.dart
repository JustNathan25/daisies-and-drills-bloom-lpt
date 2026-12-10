import 'package:material_ui/material_ui.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';

enum BloomBadgeTier { common, rare, epic, legendary }

class BloomMiniBadgeMeta {
  const BloomMiniBadgeMeta({
    required this.id,
    required this.label,
    required this.icon,
    required this.tier,
  });

  final String id;
  final String label;
  final IconData icon;
  final BloomBadgeTier tier;

  ({Color bg, Color fg, Color border}) colors(ColorScheme cs) {
    switch (tier) {
      case BloomBadgeTier.common:
        return (
          bg: cs.primaryContainer,
          fg: cs.onPrimaryContainer,
          border: cs.outlineVariant,
        );
      case BloomBadgeTier.rare:
        return (
          bg: BloomColors.successContainer,
          fg: BloomColors.onSuccessContainer,
          border: BloomColors.success.withValues(alpha: 0.45),
        );
      case BloomBadgeTier.epic:
        return (
          bg: const Color(0xFFFFE4A3),
          fg: BloomColors.secondary,
          border: BloomColors.primary,
        );
      case BloomBadgeTier.legendary:
        return (
          bg: BloomColors.secondary,
          fg: BloomColors.primary,
          border: BloomColors.primary,
        );
    }
  }
}

/// Shared registry of all 16 Bloom LPT achievement badges used across
/// Profile and Bloom Community mini-badges.
abstract final class BloomBadgeRegistry {
  static const Map<String, BloomMiniBadgeMeta> byId = {
    'first_bloom': BloomMiniBadgeMeta(
      id: 'first_bloom',
      label: 'First Bloom',
      icon: Icons.wb_sunny_rounded,
      tier: BloomBadgeTier.common,
    ),
    'lesson_explorer': BloomMiniBadgeMeta(
      id: 'lesson_explorer',
      label: 'Explorer',
      icon: Icons.auto_stories_rounded,
      tier: BloomBadgeTier.common,
    ),
    'streak_3': BloomMiniBadgeMeta(
      id: 'streak_3',
      label: '3d Sprout',
      icon: Icons.local_florist_rounded,
      tier: BloomBadgeTier.common,
    ),
    'curator': BloomMiniBadgeMeta(
      id: 'curator',
      label: 'Curator',
      icon: Icons.bookmark_added_rounded,
      tier: BloomBadgeTier.common,
    ),
    'streak_7': BloomMiniBadgeMeta(
      id: 'streak_7',
      label: '7d Bloom',
      icon: Icons.local_fire_department_rounded,
      tier: BloomBadgeTier.rare,
    ),
    'passing_pace': BloomMiniBadgeMeta(
      id: 'passing_pace',
      label: '75%+ Pace',
      icon: Icons.workspace_premium_rounded,
      tier: BloomBadgeTier.rare,
    ),
    'mock_challenger': BloomMiniBadgeMeta(
      id: 'mock_challenger',
      label: 'Mock Ready',
      icon: Icons.timer_rounded,
      tier: BloomBadgeTier.rare,
    ),
    'dedicated_reader': BloomMiniBadgeMeta(
      id: 'dedicated_reader',
      label: 'Bookworm',
      icon: Icons.menu_book_rounded,
      tier: BloomBadgeTier.rare,
    ),
    'centurion': BloomMiniBadgeMeta(
      id: 'centurion',
      label: '100 Qs',
      icon: Icons.bolt_rounded,
      tier: BloomBadgeTier.rare,
    ),
    'flawless_drill': BloomMiniBadgeMeta(
      id: 'flawless_drill',
      label: 'Flawless',
      icon: Icons.auto_awesome_rounded,
      tier: BloomBadgeTier.epic,
    ),
    'streak_14': BloomMiniBadgeMeta(
      id: 'streak_14',
      label: '14d Grit',
      icon: Icons.whatshot_rounded,
      tier: BloomBadgeTier.epic,
    ),
    'zero_floor_guardian': BloomMiniBadgeMeta(
      id: 'zero_floor_guardian',
      label: 'Floor Safe',
      icon: Icons.shield_rounded,
      tier: BloomBadgeTier.epic,
    ),
    'grinder_250': BloomMiniBadgeMeta(
      id: 'grinder_250',
      label: '250 Qs',
      icon: Icons.fitness_center_rounded,
      tier: BloomBadgeTier.epic,
    ),
    'streak_30': BloomMiniBadgeMeta(
      id: 'streak_30',
      label: '30d Iron',
      icon: Icons.military_tech_rounded,
      tier: BloomBadgeTier.legendary,
    ),
    'prc_scholar': BloomMiniBadgeMeta(
      id: 'prc_scholar',
      label: 'PRC Scholar',
      icon: Icons.school_rounded,
      tier: BloomBadgeTier.legendary,
    ),
    'board_topnotcher': BloomMiniBadgeMeta(
      id: 'board_topnotcher',
      label: 'Topnotcher',
      icon: Icons.emoji_events_rounded,
      tier: BloomBadgeTier.legendary,
    ),
  };

  /// Computes the learner's live top 3 unlocked/featured badge IDs
  /// (prioritizing pinned Featured badges, then highest-rarity unlocked badges).
  static List<String> resolveTopBadgeIds(BloomAppState appState) {
    final completedModules =
        appState.modules.where((m) => m.progress >= 1.0).length;
    final totalModules = appState.modules.length;
    final timedMocks =
        appState.recentSessions.where((s) => s.isTimedExam).toList();
    final hasMock = timedMocks.isNotEmpty;
    final hasPassedMock = timedMocks.any((s) => s.scorePercent >= 75);
    final hasPerfect = appState.recentSessions
        .any((s) => s.totalItems >= 5 && s.scorePercent >= 100);
    final accuracy = appState.averagePracticeAccuracy ?? 0;
    final hasAccuracy = appState.averagePracticeAccuracy != null;
    final drills = appState.drillsCompleted;
    final bestStreak = appState.bestStreakDays;
    final savedTotal = appState.bookmarkedCount +
        appState.modules.where((m) => m.isSaved).length;

    // Ordered from highest rarity down so top 3 naturally showcase rarest earned
    final unlocked = <String>[
      if (drills >= 500 &&
          hasAccuracy &&
          accuracy >= 85 &&
          hasPassedMock &&
          !appState.hasSubjectBelowFifty)
        'board_topnotcher',
      if (totalModules > 0 && completedModules >= totalModules) 'prc_scholar',
      if (bestStreak >= 30) 'streak_30',
      if (drills >= 250) 'grinder_250',
      if (drills >= 50 && !appState.hasSubjectBelowFifty)
        'zero_floor_guardian',
      if (bestStreak >= 14) 'streak_14',
      if (hasPerfect) 'flawless_drill',
      if (drills >= 100) 'centurion',
      if (completedModules >= 5) 'dedicated_reader',
      if (hasMock) 'mock_challenger',
      if (drills >= 20 && hasAccuracy && accuracy >= 75) 'passing_pace',
      if (bestStreak >= 7) 'streak_7',
      if (savedTotal >= 5) 'curator',
      if (bestStreak >= 3) 'streak_3',
      if (completedModules >= 1) 'lesson_explorer',
      if (drills >= 1) 'first_bloom',
    ];

    final pinned = appState.featuredMilestoneIds
        .where((id) => byId.containsKey(id))
        .toList();
    if (pinned.isNotEmpty) {
      final merged = <String>[
        ...pinned,
        ...unlocked.where((id) => !pinned.contains(id)),
      ];
      return merged.take(3).toList();
    }
    return unlocked.take(3).toList();
  }
}
