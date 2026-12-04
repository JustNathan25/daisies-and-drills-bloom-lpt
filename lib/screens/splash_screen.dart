import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 1 from Google Stitch: Intro Splash Screen
/// Driven by real startup initialization progress — transitions automatically
/// once loading finishes (no manual skip/replay buttons).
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
    final clampedProgress = progress.clamp(0.0, 1.0);
    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(BloomSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (BloomSpacing.xl * 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: BloomSpacing.lg),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Official Daisies & Drills: Bloom LPT Emblem
                        Container(
                          width: 136,
                          height: 136,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: BloomColors.surfaceContainerLowest,
                            boxShadow: [
                              BoxShadow(
                                color: BloomColors.warmShadow,
                                blurRadius: 20,
                                offset: Offset(0, 8),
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
                            color: BloomColors.secondary,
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
                            color: BloomColors.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_florist,
                                size: 16,
                                color: BloomColors.onPrimaryContainer,
                              ),
                              const SizedBox(width: BloomSpacing.xs),
                              Text(
                                'Bloom LPT',
                                style: BloomTypography.labelLg(
                                  color: BloomColors.onPrimaryContainer,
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
                              color: BloomColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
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
                        Text(
                          statusText,
                          style: BloomTypography.bodyMd(
                            color: BloomColors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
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
