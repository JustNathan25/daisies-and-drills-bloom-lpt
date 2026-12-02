import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 1 from Google Stitch: Intro Splash Screen
class IntroSplashScreen extends StatefulWidget {
  const IntroSplashScreen({
    super.key,
    required this.onContinue,
    this.autoAdvance = true,
  });

  final VoidCallback onContinue;
  final bool autoAdvance;

  @override
  State<IntroSplashScreen> createState() => _IntroSplashScreenState();
}

class _IntroSplashScreenState extends State<IntroSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    if (widget.autoAdvance) {
      _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onContinue();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _replay,
                        icon: const Icon(
                          Icons.replay,
                          size: 16,
                          color: BloomColors.onSurfaceVariant,
                        ),
                        label: Text(
                          'Replay',
                          style: BloomTypography.labelMd(
                            color: BloomColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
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
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return Column(
                              children: [
                                BloomProgressBar(
                                  value: _controller.value,
                                  height: 8,
                                ),
                                const SizedBox(height: BloomSpacing.md),
                                Text(
                                  'Preparing your daily drills...',
                                  style: BloomTypography.bodyMd(
                                    color: BloomColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: BloomSpacing.lg),
                        BloomPrimaryButton(
                          label: 'Enter Study Hub',
                          icon: Icons.arrow_forward,
                          onPressed: widget.onContinue,
                        ),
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
