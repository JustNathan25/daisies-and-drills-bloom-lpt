import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';

class SpotlightStep {
  const SpotlightStep({
    required this.targetKey,
    required this.title,
    required this.description,
    required this.icon,
    this.padding = 8,
    this.borderRadius = 20,
  });

  final GlobalKey targetKey;
  final String title;
  final String description;
  final IconData icon;
  final double padding;
  final double borderRadius;
}

/// Interactive darkened spotlight overlay that highlights core app features
/// one-by-one with a rounded cutout, Sunflower Yellow focus ring, guide card,
/// and an optional "Skip Guide" button in the top-right corner.
class BloomFeatureSpotlightOverlay extends StatefulWidget {
  const BloomFeatureSpotlightOverlay({
    super.key,
    required this.steps,
    required this.onFinish,
  });

  final List<SpotlightStep> steps;
  final VoidCallback onFinish;

  @override
  State<BloomFeatureSpotlightOverlay> createState() =>
      _BloomFeatureSpotlightOverlayState();
}

class _BloomFeatureSpotlightOverlayState
    extends State<BloomFeatureSpotlightOverlay> with WidgetsBindingObserver {
  int _index = 0;
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureCurrent());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureCurrent());
  }

  void _measureCurrent() {
    if (!mounted || widget.steps.isEmpty) return;
    final step = widget.steps[_index];
    final ctx = step.targetKey.currentContext;
    if (ctx == null) {
      setState(() => _targetRect = null);
      return;
    }
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      setState(() => _targetRect = null);
      return;
    }
    final offset = box.localToGlobal(Offset.zero);
    final raw = offset & box.size;
    setState(() {
      _targetRect = raw.inflate(step.padding);
    });
  }

  void _next() {
    if (_index + 1 < widget.steps.length) {
      setState(() => _index++);
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureCurrent());
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final step = widget.steps[_index];
    final isLast = _index == widget.steps.length - 1;

    final rect = _targetRect;
    final showCardAbove = rect != null && rect.center.dy > size.height * 0.52;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Darkened backdrop with crisp cutout around the highlighted widget
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _next,
              child: CustomPaint(
                painter: _SpotlightCutoutPainter(
                  holeRect: rect,
                  borderRadius: step.borderRadius,
                ),
              ),
            ),
          ),

          // Top-Right "Skip Guide" Button
          Positioned(
            top: safeTop + 12,
            right: 16,
            child: TextButton.icon(
              onPressed: widget.onFinish,
              style: TextButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.45),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
              ),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(
                'Skip Guide',
                style: BloomTypography.labelMd(color: Colors.white),
              ),
            ),
          ),

          // Floating Guide Tooltip Card (positioned safely away from spotlight)
          Positioned(
            left: 16,
            right: 16,
            top: showCardAbove
                ? null
                : ((rect?.bottom ?? size.height * 0.35) + 16)
                    .clamp(safeTop + 68, size.height - 230),
            bottom: showCardAbove
                ? ((size.height - rect.top) + 16)
                    .clamp(safeBottom + 24, size.height - 230)
                : null,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(BloomSpacing.lg),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: BloomColors.primary, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.md),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              step.icon,
                              size: 18,
                              color: cs.secondary,
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: Text(
                              step.title,
                              style: BloomTypography.titleMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              '${_index + 1} / ${widget.steps.length}',
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      Text(
                        step.description,
                        style: BloomTypography.bodyMd(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _next,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BloomColors.primary,
                              foregroundColor: BloomColors.onPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.md),
                              ),
                            ),
                            icon: Icon(
                              isLast
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            label: Text(
                              isLast ? 'Start Reviewing' : 'Next',
                              style: BloomTypography.labelMd(
                                color: BloomColors.onPrimary,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightCutoutPainter extends CustomPainter {
  const _SpotlightCutoutPainter({
    required this.holeRect,
    required this.borderRadius,
  });

  final Rect? holeRect;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = const Color(0xC2171411);
    final fullPath = Path()..addRect(Offset.zero & size);

    if (holeRect == null) {
      canvas.drawPath(fullPath, overlayPaint);
      return;
    }

    final holeRRect = RRect.fromRectAndRadius(
      holeRect!,
      Radius.circular(borderRadius),
    );
    final holePath = Path()..addRRect(holeRRect);
    final combined = Path.combine(PathOperation.difference, fullPath, holePath);
    canvas.drawPath(combined, overlayPaint);

    // Crisp Sunflower Yellow spotlight border ring
    final ringPaint = Paint()
      ..color = BloomColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(holeRRect, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightCutoutPainter oldDelegate) =>
      oldDelegate.holeRect != holeRect ||
      oldDelegate.borderRadius != borderRadius;
}
