import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';

/// Shared 7-day Daily Study Streak bottom sheet used by TopHeader and Profile.
void showBloomStreakSheet({
  required BuildContext context,
  required int streakDays,
  required int bestStreakDays,
  required bool studiedToday,
  required List<({String dayLetter, String ymd, bool completed, bool isToday})>
      last7Days,
}) {
  final cs = Theme.of(context).colorScheme;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surface,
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
                    'Daily Study Streak',
                    style: BloomTypography.headlineMd(color: cs.onSurface),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: studiedToday
                          ? BloomColors.successContainer
                          : cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Text(
                      studiedToday ? 'Done today' : 'Study today',
                      style: BloomTypography.labelMd(
                        color: studiedToday
                            ? BloomColors.onSuccessContainer
                            : cs.onPrimaryContainer,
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
                          Text(
                            'Current Streak',
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$streakDays ${streakDays == 1 ? 'day' : 'days'}',
                            style: BloomTypography.metricLg(
                              color: cs.secondary,
                            ),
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
                          Text(
                            'Best Streak',
                            style: BloomTypography.labelSm(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$bestStreakDays ${bestStreakDays == 1 ? 'day' : 'days'}',
                            style: BloomTypography.metricLg(
                              color: cs.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (last7Days.isNotEmpty) ...[
                const SizedBox(height: BloomSpacing.lg),
                Text(
                  'Last 7 Days',
                  style: BloomTypography.titleMd(color: cs.onSurface),
                ),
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
                                : cs.surfaceContainer,
                            border: day.isToday
                                ? Border.all(
                                    color: cs.secondary,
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
                                ? BloomColors.onPrimary
                                : cs.outline,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          day.dayLetter,
                          style: BloomTypography.labelSm(
                            color: day.isToday
                                ? cs.secondary
                                : cs.onSurfaceVariant,
                          ).copyWith(
                            fontWeight: day.isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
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
                style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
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

/// Top brand bar shared across Home, Learn, Practice, and Progress screens.
/// Includes the official logo, optional offline/preview status badge,
/// tappable 7-Day Daily Streak pill, and Profile/Settings menu button.
class BloomTopHeader extends StatelessWidget {
  const BloomTopHeader({
    super.key,
    required this.streakDays,
    this.bestStreakDays = 0,
    this.studiedToday = false,
    this.last7Days = const [],
    this.hasPendingSync = false,
    this.isPreviewMode = false,
    this.onOpenProfile,
  });

  final int streakDays;
  final int bestStreakDays;
  final bool studiedToday;
  final List<({String dayLetter, String ymd, bool completed, bool isToday})>
      last7Days;
  final bool hasPendingSync;
  final bool isPreviewMode;
  final VoidCallback? onOpenProfile;

  void _openStreakSheet(BuildContext context) {
    showBloomStreakSheet(
      context: context,
      streakDays: streakDays,
      bestStreakDays: bestStreakDays,
      studiedToday: studiedToday,
      last7Days: last7Days,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 360;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color pillBg = studiedToday
        ? (isDark ? BloomColors.primary : cs.surfaceContainerLowest)
        : cs.primaryContainer;
    final Color pillFg = studiedToday
        ? (isDark ? BloomColors.onPrimary : BloomColors.secondary)
        : cs.onPrimaryContainer;
    final Color brandTitleColor =
        isDark ? BloomColors.darkOnSurface : BloomColors.secondary;
    final Color brandSubColor =
        isDark ? BloomColors.darkOnSurfaceVariant : BloomColors.onPrimaryContainer;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: compact ? 34 : 38,
                height: compact ? 34 : 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerLowest,
                  border: Border.all(
                    color: cs.surfaceContainerLowest,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_logo.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 96,
                    cacheHeight: 96,
                  ),
                ),
              ),
              SizedBox(width: compact ? 6 : BloomSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daisies&Drills',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.titleMd(color: brandTitleColor),
                    ),
                    Text(
                      isPreviewMode
                          ? 'Sample Preview'
                          : (hasPendingSync
                              ? 'Offline • Sync pending'
                              : 'Bloom LPT'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BloomTypography.labelSm(
                        color: hasPendingSync ? cs.error : brandSubColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: compact ? 4 : BloomSpacing.xs),
        Flexible(
          flex: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: compact ? 116 : 165,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                  onTap: () => _openStreakSheet(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            studiedToday
                                ? Icons.local_florist
                                : Icons.local_florist_outlined,
                            size: 14,
                            color: pillFg,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$streakDays-day streak',
                            style: BloomTypography.labelMd(color: pillFg),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onOpenProfile != null) ...[
                SizedBox(width: compact ? 4 : BloomSpacing.sm),
                IconButton(
                  tooltip: 'Profile & Settings',
                  onPressed: onOpenProfile,
                  visualDensity: compact
                      ? VisualDensity.compact
                      : VisualDensity.standard,
                  style: IconButton.styleFrom(
                    backgroundColor: cs.surfaceContainerLowest,
                    side: BorderSide(color: cs.outlineVariant),
                    minimumSize: const Size(38, 38),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    Icons.person_outline,
                    size: 20,
                    color: cs.secondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Elevated study card following Stitch's warm tonal elevation (Light & Dark aware).
class BloomCard extends StatelessWidget {
  const BloomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BloomSpacing.lg),
    this.radius = BloomRadius.lg,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final decoration = BoxDecoration(
      color: backgroundColor ?? cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? cs.outlineVariant),
      boxShadow: isDark
          ? const []
          : const [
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
        child: Material(
          type: MaterialType.transparency,
          child: child,
        ),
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary bordered button (Light & Dark aware).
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
    final cs = Theme.of(context).colorScheme;
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: cs.surfaceContainerLowest,
        foregroundColor: cs.secondary,
        disabledForegroundColor: cs.outline,
        side: BorderSide(color: cs.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.md),
        ),
        textStyle: BloomTypography.labelLg(color: cs.secondary),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: BloomSpacing.sm),
          ],
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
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
    final cs = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: Container(
        height: height,
        width: double.infinity,
        color: cs.surfaceContainer,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            return FractionallySizedBox(
              widthFactor: animatedValue.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                ),
              ),
            );
          },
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

/// Simplified 4-tab bottom navigation bar:
/// Home, Learn, Practice, Progress (Profile & Settings live in the top-right menu).
/// Clean Pro 5-tab bottom navigation bar from Google Stitch ("Home Dashboard
/// (Clean Pro)") featuring the centered raised Sunflower Daisy button:
/// 0: Home, 1: Learn, 2: Bloom (Center Daisy -> Progress), 3: Practice, 4: Profile.
class BloomBottomNavBar extends StatelessWidget {
  const BloomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isFilipino = false,
    this.bloomButtonTourKey,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isFilipino;
  final GlobalKey? bloomButtonTourKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const double overhang = 16;

    Widget buildNavItem({
      required int index,
      required IconData icon,
      required IconData activeIcon,
      required String label,
    }) {
      final isSelected = index == currentIndex;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: overhang + 6, bottom: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(BloomRadius.md),
            onTap: () => onTap(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cs.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      size: 21,
                      color: isSelected ? cs.secondary : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.labelMd(
                      color: isSelected ? cs.secondary : cs.onSurfaceVariant,
                    ).copyWith(
                      fontSize: 11.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final isBloomSelected = currentIndex == 2;

    return SizedBox(
      height: overhang + 68 + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main bottom bar surface starting below the raised-button overhang
          Positioned(
            top: overhang,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                border: Border(top: BorderSide(color: cs.outlineVariant)),
              ),
            ),
          ),
          // 5-column navigation row with full hit-testing over the raised button
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                left: BloomSpacing.sm,
                right: BloomSpacing.sm,
                bottom: bottomInset,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  buildNavItem(
                    index: 0,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: isFilipino ? 'Home' : 'Home',
                  ),
                  buildNavItem(
                    index: 1,
                    icon: Icons.menu_book_outlined,
                    activeIcon: Icons.menu_book_rounded,
                    label: isFilipino ? 'Mag-aral' : 'Learn',
                  ),
                  // Center Raised Daisy Flower Button ("Bloom")
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(BloomRadius.lg),
                        onTap: () => onTap(2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              key: bloomButtonTourKey,
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 120),
                              curve: Curves.easeOut,
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: BloomColors.primary,
                                border: Border.all(
                                  color: isBloomSelected
                                      ? (isDark
                                          ? BloomColors.darkOnSurface
                                          : BloomColors.secondary)
                                      : cs.surfaceContainerLowest,
                                  width: isBloomSelected ? 3 : 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: BloomColors.secondary.withValues(
                                      alpha: isDark ? 0.35 : 0.18,
                                    ),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const _BloomDaisyFlowerIcon(size: 25),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Bloom',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.labelMd(
                                color: isBloomSelected
                                    ? cs.secondary
                                    : cs.onSurfaceVariant,
                              ).copyWith(
                                fontSize: 11.5,
                                fontWeight: isBloomSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  buildNavItem(
                    index: 3,
                    icon: Icons.quiz_outlined,
                    activeIcon: Icons.quiz_rounded,
                    label: isFilipino ? 'Magsanay' : 'Practice',
                  ),
                  buildNavItem(
                    index: 4,
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: isFilipino ? 'Profile' : 'Profile',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom-painted 8-petal daisy flower matching the Clean Pro Stitch SVG emblem.
class _BloomDaisyFlowerIcon extends StatelessWidget {
  const _BloomDaisyFlowerIcon({this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BloomDaisyFlowerPainter()),
    );
  }
}

class _BloomDaisyFlowerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 24.0;

    final petalFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final petalStroke = Paint()
      ..color = BloomColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * scale;

    // 8 evenly-spaced daisy petals around center
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * (3.141592653589793 / 4));
      final rect = Rect.fromCenter(
        center: Offset(0, -6.8 * scale),
        width: 4.2 * scale,
        height: 6.8 * scale,
      );
      canvas.drawOval(rect, petalFill);
      canvas.drawOval(rect, petalStroke);
      canvas.restore();
    }

    // Espresso center disc
    final centerFill = Paint()
      ..color = BloomColors.secondary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), 3.2 * scale, centerFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Lively curved Sunflower Yellow hero header from Google Stitch ("Lively"
/// redesign). Automatically adapts to warm deep espresso in Dark Mode so it
/// stays comfortable during late-night LPT review sessions.
class BloomLivelyHeader extends StatelessWidget {
  const BloomLivelyHeader({
    super.key,
    required this.child,
    this.topPadding = BloomSpacing.md,
    this.bottomPadding = 44,
    this.useSafeArea = true,
  });

  final Widget child;
  final double topPadding;
  final double bottomPadding;
  final bool useSafeArea;

  static Color foregroundColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? BloomColors.darkOnSurface : BloomColors.secondary;
  }

  static Color subtitleColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? BloomColors.darkOnSurfaceVariant
        : BloomColors.onPrimaryContainer;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? BloomColors.darkSurfaceLow : BloomColors.primary;
    final orbPrimary = isDark
        ? BloomColors.primary.withValues(alpha: 0.12)
        : BloomColors.primaryContainer.withValues(alpha: 0.45);
    final orbSecondary = isDark
        ? BloomColors.primary.withValues(alpha: 0.08)
        : BloomColors.primaryContainer.withValues(alpha: 0.35);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(BloomRadius.xl),
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          border: isDark
              ? const Border(
                  bottom: BorderSide(color: BloomColors.darkOutlineVariant),
                )
              : null,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -32,
              right: -32,
              child: IgnorePointer(
                child: Container(
                  width: 144,
                  height: 144,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: orbPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -24,
              left: -40,
              child: IgnorePointer(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: orbSecondary,
                  ),
                ),
              ),
            ),
            SafeArea(
              top: useSafeArea,
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      BloomSpacing.pageMargin,
                      topPadding,
                      BloomSpacing.pageMargin,
                      bottomPadding,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
