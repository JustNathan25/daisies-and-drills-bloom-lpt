import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 1 from Google Stitch: Intro Splash Screen
/// Driven by real startup initialization progress — transitions automatically
/// once loading finishes (no manual skip/replay buttons).
/// Theme-aware (supports both Light and Dark Mode seamlessly) and respects
/// reduced-motion accessibility settings.
class IntroSplashScreen extends StatelessWidget {
  const IntroSplashScreen({
    super.key,
    this.progress = 0.0,
    this.statusText = 'Preparing your daily drills...',
  });

  final double progress;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight =
                (constraints.maxHeight - (BloomSpacing.xl * 2)).clamp(
              0.0,
              double.infinity,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(BloomSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: BloomSpacing.lg),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: disableAnim ? 1.0 : 0.0,
                        end: 1.0,
                      ),
                      duration: disableAnim
                          ? Duration.zero
                          : const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) {
                        return Opacity(
                          opacity: t,
                          child: Transform.scale(
                            scale: 0.96 + (0.04 * t),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Official Daisies & Drills: Bloom LPT Emblem
                          Container(
                            width: 136,
                            height: 136,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cs.surfaceContainerLowest,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.black.withValues(alpha: 0.35)
                                      : BloomColors.warmShadow,
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/app_logo.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.lg),
                          Text(
                            'Daisies & Drills',
                            style: BloomTypography.displayLg(
                              color: cs.secondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: BloomSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: BloomSpacing.lg,
                              vertical: 6,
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
                                  size: 16,
                                  color: cs.onPrimaryContainer,
                                ),
                                const SizedBox(width: BloomSpacing.xs),
                                Text(
                                  'Bloom LPT',
                                  style: BloomTypography.labelLg(
                                    color: cs.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: BloomSpacing.lg),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: Text(
                              'Grow your confidence and master every LPT drill, one question at a time.',
                              style: BloomTypography.bodyLg(
                                color: cs.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: BloomSpacing.lg),
                        BloomProgressBar(
                          value: clampedProgress,
                          height: 8,
                        ),
                        const SizedBox(height: BloomSpacing.md),
                        AnimatedSwitcher(
                          duration: disableAnim
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          child: Text(
                            statusText,
                            key: ValueKey<String>(statusText),
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.md),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
