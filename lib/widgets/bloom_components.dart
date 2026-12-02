import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';

/// Top brand bar shared across Home, Review, Progress, and Profile screens.
/// Tapping the streak pill opens the interactive 7-Day Daily Streak sheet.
class BloomTopHeader extends StatelessWidget {
  const BloomTopHeader({
    super.key,
    required this.streakDays,
    this.bestStreakDays = 0,
    this.studiedToday = false,
    this.last7Days = const [],
  });

  final int streakDays;
  final int bestStreakDays;
  final bool studiedToday;
  final List<({String dayLetter, String ymd, bool completed, bool isToday})>
      last7Days;

  void _openStreakSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BloomColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.xl,
              BloomSpacing.md,
              BloomSpacing.xl,
              BloomSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BloomColors.outlineVariant,
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Study Streak', style: BloomTypography.headlineMd()),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: studiedToday
                          ? BloomColors.successContainer
                          : BloomColors.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      studiedToday ? 'Done today' : 'Study today',
                      style: BloomTypography.labelMd(
                        color: studiedToday
                            ? BloomColors.onSuccessContainer
                            : BloomColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: BloomCard(
                      padding: const EdgeInsets.all(BloomSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Current Streak', style: BloomTypography.labelSm()),
                          const SizedBox(height: 4),
                          Text(
                            '$streakDays ${streakDays == 1 ? 'day' : 'days'}',
                            style: BloomTypography.metricLg(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: BloomCard(
                      padding: const EdgeInsets.all(BloomSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Best Streak', style: BloomTypography.labelSm()),
                          const SizedBox(height: 4),
                          Text(
                            '$bestStreakDays ${bestStreakDays == 1 ? 'day' : 'days'}',
                            style: BloomTypography.metricLg(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (last7Days.isNotEmpty) ...[
                const SizedBox(height: BloomSpacing.lg),
                Text('Last 7 Days', style: BloomTypography.titleMd()),
                const SizedBox(height: BloomSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: last7Days.map((day) {
                    return Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: day.completed
                                ? BloomColors.primary
                                : BloomColors.surfaceContainer,
                            border: day.isToday
                                ? Border.all(
                                    color: BloomColors.secondary,
                                    width: 2,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            day.completed
                                ? Icons.local_florist
                                : Icons.circle_outlined,
                            size: day.completed ? 18 : 12,
                            color: day.completed
                                ? BloomColors.secondary
                                : BloomColors.outline,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          day.dayLetter,
                          style: BloomTypography.labelSm(
                            color: day.isToday
                                ? BloomColors.secondary
                                : BloomColors.onSurfaceVariant,
                          ).copyWith(
                            fontWeight:
                                day.isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: BloomSpacing.lg),
              Text(
                studiedToday
                    ? 'Great consistency! Come back tomorrow to keep your streak blooming.'
                    : 'Complete any drill or read a reviewer module today to earn today’s streak.',
                style: BloomTypography.bodyMd(),
              ),
              const SizedBox(height: BloomSpacing.lg),
              BloomPrimaryButton(
                label: 'Got it',
                onPressed: () => Navigator.pop(sheetContext),
              ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color pillBg = studiedToday
        ? BloomColors.primary
        : (streakDays > 0
            ? BloomColors.primaryContainer
            : BloomColors.surfaceContainer);
    final Color pillFg = studiedToday
        ? BloomColors.onPrimary
        : (streakDays > 0
            ? BloomColors.onPrimaryContainer
            : BloomColors.onSurfaceVariant);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: BloomColors.surfaceContainerLowest,
                border: Border.all(
                  color: BloomColors.primary,
                  width: 1.5,
                ),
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
                  style: BloomTypography.titleMd(color: BloomColors.secondary),
                ),
                Text(
                  'Bloom LPT',
                  style: BloomTypography.labelSm(
                    color: BloomColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        InkWell(
          borderRadius: BorderRadius.circular(BloomRadius.full),
          onTap: () => _openStreakSheet(context),
          child: AnimatedContainer(
            duration: BloomMotion.stateChange,
            padding: const EdgeInsets.symmetric(
              horizontal: BloomSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(BloomRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  studiedToday ? Icons.local_florist : Icons.local_florist_outlined,
                  size: 14,
                  color: pillFg,
                ),
                const SizedBox(width: BloomSpacing.xs),
                Text(
                  '$streakDays-day streak',
                  style: BloomTypography.labelMd(color: pillFg),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Elevated study card following Stitch's warm tonal elevation.
class BloomCard extends StatelessWidget {
  const BloomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BloomSpacing.lg),
    this.radius = BloomRadius.lg,
    this.backgroundColor = BloomColors.surfaceContainerLowest,
    this.borderColor = BloomColors.outlineVariant,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor),
      boxShadow: const [
        BoxShadow(
          color: BloomColors.warmShadow,
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    );

    if (onTap == null) {
      return Container(
        decoration: decoration,
        padding: padding,
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Primary Sunflower Yellow CTA button.
class BloomPrimaryButton extends StatelessWidget {
  const BloomPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: BloomColors.primary,
        foregroundColor: BloomColors.onPrimary,
        disabledBackgroundColor: BloomColors.primary.withValues(alpha: 0.45),
        disabledForegroundColor: BloomColors.onPrimary.withValues(alpha: 0.6),
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.md),
        ),
        textStyle: BloomTypography.labelLg(color: BloomColors.onPrimary),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: BloomSpacing.sm),
          ],
          Text(label),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary white/espresso bordered button.
class BloomSecondaryButton extends StatelessWidget {
  const BloomSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: BloomColors.surfaceContainerLowest,
        foregroundColor: BloomColors.secondary,
        disabledForegroundColor: BloomColors.outline,
        side: const BorderSide(color: BloomColors.outlineVariant),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.md),
        ),
        textStyle: BloomTypography.labelLg(color: BloomColors.secondary),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: BloomSpacing.sm),
          ],
          Text(label),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Smooth rounded linear progress bar.
class BloomProgressBar extends StatelessWidget {
  const BloomProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.fillColor = BloomColors.primary,
  });

  final double value;
  final double height;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: Container(
        height: height,
        width: double.infinity,
        color: BloomColors.surfaceContainer,
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: BloomMotion.surfaceEnter,
          curve: BloomMotion.surfaceCurve,
          widthFactor: clamped,
          child: Container(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(BloomRadius.full),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact numeric badge in Sunflower Yellow with tabular numerals.
class BloomNumericBadge extends StatelessWidget {
  const BloomNumericBadge({
    super.key,
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: BloomColors.primary,
        borderRadius: BorderRadius.circular(BloomRadius.full),
      ),
      child: Text(
        '$count',
        style: BloomTypography.metricMd(color: BloomColors.onPrimary)
            .copyWith(fontSize: 12),
      ),
    );
  }
}

/// 5-tab bottom navigation bar matching Google Stitch:
/// Home, Review, Quiz, Progress, Profile.
class BloomBottomNavBar extends StatelessWidget {
  const BloomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    (
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book,
      label: 'Review',
    ),
    (icon: Icons.quiz_outlined, activeIcon: Icons.quiz, label: 'Quiz'),
    (
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart,
      label: 'Progress',
    ),
    (icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: BloomColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: BloomColors.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BloomSpacing.sm,
            vertical: BloomSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  onTap: () => onTap(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: BloomMotion.stateChange,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? BloomColors.primaryContainer
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Icon(
                            isSelected ? item.activeIcon : item.icon,
                            size: 22,
                            color: isSelected
                                ? BloomColors.secondary
                                : BloomColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: BloomTypography.labelSm(
                            color: isSelected
                                ? BloomColors.secondary
                                : BloomColors.onSurfaceVariant,
                          ).copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
