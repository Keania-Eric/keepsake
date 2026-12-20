import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';

/// Five spines on a plank (I1, I7).
class SignUpShelf extends StatelessWidget {
  const SignUpShelf({super.key});

  @override
  Widget build(BuildContext context) {
    const plank = AppCover.signUpPlank;
    final tallest = AppCover.signUpShelf.map((s) => s.$4).reduce(math.max);
    final last = AppCover.signUpShelf.length - 1;
    return Center(
      child: SizedBox(
        width: plank.width,
        height: tallest + plank.height,
        child: Stack(
          children: [
            for (final (i, (color, left, width, height))
                in AppCover.signUpShelf.indexed)
              Positioned(
                left: left,
                bottom: plank.height,
                width: width,
                height: height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(
                      AppCover.signUpSpineRadius,
                    ),
                    boxShadow: i == last ? AppShadows.shelfSpine : null,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: plank.height,
              child: ColoredBox(color: context.colors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Terracotta check under the shelf on I7.
class SignUpCheck extends StatelessWidget {
  const SignUpCheck({super.key});

  static const _size = 34.0;
  static const _mark = 12.0;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: AppCover.signUpShelf.last.$1,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(AppIcons.checkSmall, width: _mark),
    ),
  );
}

/// I5's loader: a faint ring with an ink arc, turning. Still under reduced
/// motion.
class SignUpSpinner extends StatefulWidget {
  const SignUpSpinner({super.key});

  @override
  State<SignUpSpinner> createState() => _SignUpSpinnerState();
}

class _SignUpSpinnerState extends State<SignUpSpinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: AppMotion.spotlightRingTurn,
  );

  static const _size = 37.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Connecting',
      child: RotationTransition(
        turns: _turn,
        child: CustomPaint(
          size: const Size.square(_size),
          painter: _RingPainter(track: colors.lineSubtle, arc: colors.ink),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.track, required this.arc});

  final Color track;
  final Color arc;

  static const _stroke = 2.0;
  static const _sweep = math.pi / 3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(rect, paint..color = track)
      ..drawArc(rect, -math.pi / 2, _sweep, false, paint..color = arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.track != track || old.arc != arc;
}
