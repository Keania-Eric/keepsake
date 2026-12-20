import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../utils/context_ext.dart';

/// Print-ready ring (06): 58 pt, 3 pt ink arc on a hairline track, ticks at
/// 50 and 100, number in the serif. Counts up from 0 when shown and when the score changes;
/// jumps under reduced motion.
class AppScoreRing extends StatelessWidget {
  const AppScoreRing({super.key, required this.score, this.size = 58});

  /// 0–100.
  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Print-ready score $score percent',
      child: TweenAnimationBuilder<double>(
        // Counts up from 0 when first shown (handoff), then between scores.
        tween: Tween(begin: 0, end: score.clamp(0, 100).toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.scoreRingCount,
        curve: AppMotion.scoreRingCurve,
        builder: (context, value, _) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            progress: value / 100,
            track: colors.lineStrong,
            arc: colors.ink,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: ExcludeSemantics(
                child: Text('${value.round()}', style: context.text.figure),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.track,
    required this.arc,
  });

  final double progress;
  final Color track;
  final Color arc;

  static const _stroke = 3.0;

  // Ticks (handoff: "ticks at 50 and 100"): an ink dot at the bottom and a
  // light dot over the top of the arc.
  static const _tick50 = 4.0;
  static const _tick100 = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2 + 1.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = arc,
      );
    }
    final dot = Paint()..style = PaintingStyle.fill;
    canvas
      ..drawCircle(rect.bottomCenter, _tick50 / 2, dot..color = arc)
      ..drawCircle(rect.topCenter, _tick100 / 2, dot..color = track);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.arc != arc;
}
