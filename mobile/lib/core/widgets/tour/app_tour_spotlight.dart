import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_spacing.dart';
import '../../utils/assets.dart';
import '../../utils/context_ext.dart';
import 'app_tour_tip.dart';
import 'tour_painters.dart';

/// Tour spotlight (T1–T3): a dark dim with a rounded hole around [target]
/// (taps inside reach the real control), a peach ring that turns and
/// glows, the glove pointing in, and the tip card below (or above when
/// there's no room) with a caret toward the target.
class AppTourSpotlight extends StatefulWidget {
  const AppTourSpotlight({
    super.key,
    required this.target,
    required this.step,
    required this.steps,
    required this.message,
    required this.onSkip,
  });

  /// The control's rect in this widget's coordinates.
  final Rect target;
  final int step;
  final int steps;
  final String message;
  final VoidCallback onSkip;

  static const holePad = 8.0;
  static const holeRadius = 15.0;

  @override
  State<AppTourSpotlight> createState() => _AppTourSpotlightState();
}

class _AppTourSpotlightState extends State<AppTourSpotlight>
    with TickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: AppMotion.spotlightRingTurn,
  );
  late final _glow = AnimationController(
    vsync: this,
    duration: AppMotion.spotlightGlow,
  );
  late final _bob = AnimationController(
    vsync: this,
    duration: AppMotion.gloveBob,
  );

  static const _ringWidth = 2.0;
  static const _glowBlur = 28.0;
  static const _glowLow = 0.7;
  static const _glove = Size(46, 70);
  static const _fingertip = Offset(21.7, 0.4);
  static const _fingerGap = 5.0;
  // Figma T1/T2: the card starts 91 pt under the hole, the glove between.
  static const _cardGap = 16.0;
  static const _caret = 17.0;
  static const _caretInset = 24.0;
  static const _cardEstimate = 130.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    for (final c in [_ring, _glow, _bob]) {
      if (still) {
        c
          ..stop()
          ..value = 0;
      } else if (!c.isAnimating) {
        c == _ring ? c.repeat() : c.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    _glow.dispose();
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest;
        final hole = widget.target.inflate(AppTourSpotlight.holePad);
        final rrect = RRect.fromRectAndRadius(
          hole,
          const Radius.circular(AppTourSpotlight.holeRadius),
        );
        // The glove hangs just under the hole, pointing up into it.
        final tip = Offset(hole.center.dx, hole.bottom + _fingerGap);
        final cardWidth = math.min(
          AppTourTip.width,
          size.width - AppSpacing.s16 * 2,
        );
        final cardLeft = (hole.center.dx - cardWidth / 2).clamp(
          AppSpacing.s16,
          size.width - AppSpacing.s16 - cardWidth,
        );
        final below = tip.dy - _fingertip.dy + _glove.height + _cardGap;
        final estimate = media.textScaler.scale(_cardEstimate);
        final fitsBelow =
            below + estimate <= size.height - media.padding.bottom;
        final caretX = (hole.center.dx - cardLeft - _caret / 2).clamp(
          _caretInset,
          cardWidth - _caretInset - _caret,
        );
        final card = _Card(
          width: cardWidth,
          caretX: caretX,
          caretOnTop: fitsBelow,
          child: AppTourTip(
            key: const Key('tour.tip'),
            step: widget.step,
            steps: widget.steps,
            message: widget.message,
            onSkip: widget.onSkip,
          ),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                key: const Key('tour.dim'),
                painter: TourDimPainter(hole: rrect, color: colors.tourDim),
              ),
            ),
            Positioned.fromRect(
              rect: hole,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_ring, _glow]),
                  builder: (context, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: rrect.tlRadius == Radius.zero
                          ? null
                          : BorderRadius.circular(AppTourSpotlight.holeRadius),
                      boxShadow: [
                        BoxShadow(
                          color: colors.tourGlow.withValues(
                            alpha:
                                colors.tourGlow.a *
                                (_glowLow + (1 - _glowLow) * _glow.value),
                          ),
                          blurRadius: _glowBlur,
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: TourRingPainter(
                        color: colors.peach,
                        turn: _ring.value,
                        width: _ringWidth,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: cardLeft,
              top: fitsBelow ? below : null,
              bottom: fitsBelow ? null : size.height - hole.top + _cardGap,
              child: card,
            ),
            AnimatedBuilder(
              animation: _bob,
              builder: (context, child) => Positioned(
                left: tip.dx - _fingertip.dx,
                top:
                    tip.dy -
                    _fingertip.dy +
                    AppMotion.gloveBobRise *
                        Curves.easeInOut.transform(_bob.value),
                width: _glove.width,
                height: _glove.height,
                child: child!,
              ),
              child: const IgnorePointer(
                child: Image(
                  key: Key('tour.glove'),
                  image: AssetImage(AppImages.tourGlove),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The tip card with its caret: a 17 pt white diamond half out of the
/// edge facing the target.
class _Card extends StatelessWidget {
  const _Card({
    required this.width,
    required this.caretX,
    required this.caretOnTop,
    required this.child,
  });

  final double width;
  final double caretX;
  final bool caretOnTop;
  final Widget child;

  static const _size = 17.0;
  static const _out = 7.0;
  static const _radius = 2.0;

  @override
  Widget build(BuildContext context) {
    final caret = Positioned(
      left: caretX,
      top: caretOnTop ? -_out : null,
      bottom: caretOnTop ? null : -_out,
      child: Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            color: context.colors.surfaceCard,
            borderRadius: BorderRadius.circular(_radius),
          ),
        ),
      ),
    );
    return SizedBox(
      width: width,
      child: Stack(clipBehavior: Clip.none, children: [caret, child]),
    );
  }
}
