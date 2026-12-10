import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';

/// Opens a mini brand-themed cropper modal right after picking a profile or
/// cover photo. Works identically on Web (Chrome), Android, and iOS with
/// drag-to-pan, pinch/slider zoom, Reset, Cancel, and Save.
Future<Uint8List?> showBloomImageCropper(
  BuildContext context, {
  required Uint8List imageBytes,
  required bool isCover,
  String? title,
  String? hint,
  String cancelLabel = 'Cancel',
  String saveLabel = 'Save',
}) {
  return showDialog<Uint8List>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BloomImageCropperDialog(
      imageBytes: imageBytes,
      isCover: isCover,
      title: title ?? (isCover ? 'Crop Cover Photo' : 'Crop Profile Photo'),
      hint: hint ?? 'Drag to position • Use slider or pinch to zoom',
      cancelLabel: cancelLabel,
      saveLabel: saveLabel,
    ),
  );
}

class _BloomImageCropperDialog extends StatefulWidget {
  const _BloomImageCropperDialog({
    required this.imageBytes,
    required this.isCover,
    required this.title,
    required this.hint,
    required this.cancelLabel,
    required this.saveLabel,
  });

  final Uint8List imageBytes;
  final bool isCover;
  final String title;
  final String hint;
  final String cancelLabel;
  final String saveLabel;

  @override
  State<_BloomImageCropperDialog> createState() =>
      _BloomImageCropperDialogState();
}

class _BloomImageCropperDialogState extends State<_BloomImageCropperDialog> {
  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformController =
      TransformationController();

  double _zoom = 1.0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_syncZoomFromController);
  }

  @override
  void dispose() {
    _transformController
      ..removeListener(_syncZoomFromController)
      ..dispose();
    super.dispose();
  }

  void _syncZoomFromController() {
    final currentScale =
        _transformController.value.getMaxScaleOnAxis().clamp(1.0, 4.0);
    if ((currentScale - _zoom).abs() > 0.02 && mounted) {
      setState(() => _zoom = currentScale);
    }
  }

  void _applyZoom(double targetZoom, Size viewportSize) {
    final nextZoom = targetZoom.clamp(1.0, 4.0);
    final current = _transformController.value;
    final currentScale = current.getMaxScaleOnAxis().clamp(0.01, 10.0);
    final factor = nextZoom / currentScale;

    final cx = viewportSize.width / 2;
    final cy = viewportSize.height / 2;

    final matrix = current.clone()
      ..leftTranslateByDouble(cx, cy, 0, 1)
      ..scaleByDouble(factor, factor, 1, 1)
      ..leftTranslateByDouble(-cx, -cy, 0, 1);

    _transformController.value = matrix;
    setState(() => _zoom = nextZoom);
  }

  void _resetTransform() {
    _transformController.value = Matrix4.identity();
    setState(() => _zoom = 1.0);
  }

  Future<void> _saveCropped() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 24));
      final boundary = _cropBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.of(context).pop(widget.imageBytes);
        return;
      }

      final ui.Image captured = await boundary.toImage(
        pixelRatio: widget.isCover ? 2.0 : 2.2,
      );
      final ByteData? byteData =
          await captured.toByteData(format: ui.ImageByteFormat.png);
      captured.dispose();

      if (!mounted) return;
      if (byteData != null) {
        Navigator.of(context).pop(byteData.buffer.asUint8List());
      } else {
        Navigator.of(context).pop(widget.imageBytes);
      }
    } catch (_) {
      if (mounted) Navigator.of(context).pop(widget.imageBytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mediaWidth = MediaQuery.sizeOf(context).width;
    final double dialogWidth = (mediaWidth - 32).clamp(280.0, 420.0);
    final double cropWidth = widget.isCover
        ? (dialogWidth - 40).clamp(240.0, 360.0)
        : (dialogWidth - 88).clamp(200.0, 250.0);
    final double cropHeight = widget.isCover ? cropWidth / 2.45 : cropWidth;
    final viewportSize = Size(cropWidth, cropHeight);

    return Dialog(
      backgroundColor: cs.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogWidth),
        child: Padding(
          padding: const EdgeInsets.all(BloomSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: BloomTypography.titleLg(color: cs.secondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.hint,
                          style: BloomTypography.labelSm(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reset',
                    onPressed: _saving ? null : _resetTransform,
                    icon: Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: cs.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.md),

              // Interactive Crop Stage
              Center(
                child: Container(
                  width: cropWidth,
                  height: cropHeight,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: widget.isCover ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius: widget.isCover
                        ? BorderRadius.circular(BloomRadius.lg)
                        : null,
                    border: Border.all(color: BloomColors.primary, width: 2.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x223A1D0C),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Only this RepaintBoundary is exported — guide overlay stays clean
                      RepaintBoundary(
                        key: _cropBoundaryKey,
                        child: Container(
                          color: Colors.black,
                          child: InteractiveViewer(
                            transformationController: _transformController,
                            minScale: 1.0,
                            maxScale: 4.0,
                            boundaryMargin: const EdgeInsets.all(240),
                            child: SizedBox(
                              width: cropWidth,
                              height: cropHeight,
                              child: Image.memory(
                                widget.imageBytes,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Subtle rule-of-thirds visual guide (ignored by touch & export)
                      IgnorePointer(
                        child: CustomPaint(
                          painter: _CropGridPainter(isCircle: !widget.isCover),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.md),

              // Zoom Slider
              Row(
                children: [
                  Icon(
                    Icons.zoom_out_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  Expanded(
                    child: Slider(
                      value: _zoom.clamp(1.0, 4.0),
                      min: 1.0,
                      max: 4.0,
                      activeColor: cs.secondary,
                      inactiveColor: cs.outlineVariant,
                      onChanged: _saving
                          ? null
                          : (val) => _applyZoom(val, viewportSize),
                    ),
                  ),
                  Icon(
                    Icons.zoom_in_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${_zoom.toStringAsFixed(1)}×',
                      textAlign: TextAlign.right,
                      style: BloomTypography.metricMd(color: cs.secondary)
                          .copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.sm),

              // Cancel & Save Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.secondary,
                        side: BorderSide(color: cs.outlineVariant),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                      ),
                      child: Text(
                        widget.cancelLabel,
                        style: BloomTypography.labelLg(color: cs.secondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _saveCropped,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: BloomColors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        widget.saveLabel,
                        style: BloomTypography.labelLg(
                          color: BloomColors.onPrimary,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        foregroundColor: BloomColors.onPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                          side: const BorderSide(
                            color: BloomColors.secondary,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropGridPainter extends CustomPainter {
  const _CropGridPainter({required this.isCircle});
  final bool isCircle;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Rule-of-thirds lines
    final thirdW = size.width / 3;
    final thirdH = size.height / 3;
    canvas.drawLine(Offset(thirdW, 0), Offset(thirdW, size.height), paint);
    canvas.drawLine(
      Offset(thirdW * 2, 0),
      Offset(thirdW * 2, size.height),
      paint,
    );
    canvas.drawLine(Offset(0, thirdH), Offset(size.width, thirdH), paint);
    canvas.drawLine(
      Offset(0, thirdH * 2),
      Offset(size.width, thirdH * 2),
      paint,
    );

    if (isCircle) {
      final ringPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawOval(Offset.zero & size, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CropGridPainter oldDelegate) =>
      oldDelegate.isCircle != isCircle;
}
