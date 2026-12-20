import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_tour_spotlight.dart';

/// Dims everything but [hole], and swallows taps outside it.
class TourDimPainter extends CustomPainter {
  const TourDimPainter({required this.hole, required this.color});

  final RRect hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(hole);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool hitTest(Offset position) => !hole.contains(position);

  @override
  bool shouldRepaint(TourDimPainter old) =>
      old.hole != hole || old.color != color;
}

/// Peach ring with a brighter sweep that turns once per spotlightRingTurn.
class TourRingPainter extends CustomPainter {
  const TourRingPainter({
    required this.color,
    required this.turn,
    required this.width,
  });

  final Color color;
  final double turn;
  final double width;

  static const _dim = 0.45;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = SweepGradient(
        colors: [
          color,
          color.withValues(alpha: _dim),
          color,
        ],
        transform: GradientRotation(turn * 2 * math.pi),
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        const Radius.circular(AppTourSpotlight.holeRadius),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(TourRingPainter old) =>
      old.turn != turn || old.color != color;
}
