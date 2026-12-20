import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../data/models/spread.dart';
import 'page_blocks.dart';

/// 09b crop frame: the photo at its zoom, kept inside its slot so it shows
/// exactly what prints, with rule-of-thirds lines, a dashed safe line and
/// corner handles. Drag to move, pinch to zoom.
class CropOverlay extends StatefulWidget {
  const CropOverlay({
    super.key,
    required this.photo,
    required this.slot,
    required this.onPan,
    required this.onZoom,
  });

  final PlacedPhoto photo;

  /// The slot in spread coordinates (already scaled).
  final Rect slot;

  /// Pan as a fraction of the frame size.
  final ValueChanged<Offset> onPan;
  final ValueChanged<double> onZoom;

  @override
  State<CropOverlay> createState() => _CropOverlayState();
}

class _CropOverlayState extends State<CropOverlay> {
  double _startZoom = 1;

  @override
  Widget build(BuildContext context) {
    final f = widget.slot.deflate(AppPage.cropInset);
    final a = widget.photo.adjust;
    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: widget.slot,
            child: AdjustedPhoto(photo: widget.photo),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _CropPainter(frame: f)),
            ),
          ),
          Positioned.fromRect(
            rect: f,
            child: GestureDetector(
              key: const Key('edit.crop'),
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => _startZoom = a.zoom,
              onScaleUpdate: (d) {
                if (d.pointerCount > 1) {
                  widget.onZoom(_startZoom * d.scale);
                } else {
                  widget.onPan(
                    Offset(
                      d.focalPointDelta.dx / f.width,
                      d.focalPointDelta.dy / f.height,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter({required this.frame});

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppPage.cropGrid
      ..strokeWidth = AppPage.cropLine;
    for (var i = 1; i < 3; i++) {
      final x = frame.left + frame.width * i / 3;
      final y = frame.top + frame.height * i / 3;
      canvas
        ..drawLine(Offset(x, frame.top), Offset(x, frame.bottom), line)
        ..drawLine(Offset(frame.left, y), Offset(frame.right, y), line);
    }
    canvas.drawRect(
      frame.deflate(AppPage.cropLine / 2),
      Paint()
        ..color = AppPage.onPhoto
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppPage.cropLine,
    );
    // Dashed safe line, 10 pt inside the frame.
    final safe = frame.deflate(frame.width * AppPage.cropSafeFraction);
    final dash = Paint()
      ..color = AppPage.cropSafe
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppPage.cropLine;
    for (final (a, b) in [
      (safe.topLeft, safe.topRight),
      (safe.topRight, safe.bottomRight),
      (safe.bottomRight, safe.bottomLeft),
      (safe.bottomLeft, safe.topLeft),
    ]) {
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var d = 0.0; d < len; d += AppPage.cropDash * 1.5) {
        final end = (d + AppPage.cropDash).clamp(0.0, len);
        canvas.drawLine(a + dir * d, a + dir * end, dash);
      }
    }
    final fill = Paint()..color = AppPage.onPhoto;
    final edge = Paint()
      ..color = AppPage.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppPage.cropLine;
    for (final c in [
      frame.topLeft,
      frame.topRight,
      frame.bottomLeft,
      frame.bottomRight,
    ]) {
      final r = Rect.fromCenter(
        center: c,
        width: AppPage.cropHandle,
        height: AppPage.cropHandle,
      );
      canvas
        ..drawRect(r, fill)
        ..drawRect(r.deflate(AppPage.cropLine / 2), edge);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.frame != frame;
}
