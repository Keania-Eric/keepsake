import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';

/// The hero shelf on 01: Detty December face-out, six spines, the plank.
/// Laid out at its Figma size (350×227) and scaled down to fit.
class WelcomeShelf extends StatelessWidget {
  const WelcomeShelf({super.key});

  static const size = Size(350, 227);

  // Book renders include their drop shadow, so each sits 2–3 pt up and left
  // of its Figma box. Offsets are within the 350×227 scene (origin x20 y219).
  static const _books = [
    ('detty_december', Offset(6, 0), true),
    ('uni_final_year', Offset(161, 23), false),
    ('besties_21st', Offset(191, 11), false),
    ('abuja_roadtrip', Offset(223, 33), false),
    ('eko_bridge_nights', Offset(253, 15), false),
    ('flytime_fest', Offset(285, 29), false),
    ('owambe_season', Offset(315, 41), false),
  ];
  static const _plankTop = 193.0;
  static const _plankFaceHeight = 4.0;
  static const _plankFrontHeight = 8.0;
  static const _shadeInset = 4.0;
  static const _shadeHeight = 6.0;
  static const _castInset = 8.0;
  static const _castHeight = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Soft elliptical cast shadow under the plank: a radial
              // gradient stretched to the 334×22 box, as Figma draws it.
              Positioned(
                left: _castInset,
                right: _castInset,
                top: _plankTop + _plankFaceHeight + _plankFrontHeight,
                height: _castHeight,
                child: Transform.scale(
                  scaleX: (size.width - 2 * _castInset) / _castHeight,
                  child: Center(
                    child: SizedBox.square(
                      dimension: _castHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              colors.shelfShadow,
                              colors.shelfShadow.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              for (final (book, offset, faceOut) in _books)
                Positioned(
                  left: offset.dx,
                  top: offset.dy,
                  child: Image.asset(
                    faceOut ? AppImages.cover(book) : AppImages.spine(book),
                  ),
                ),
              // Where books meet the shelf.
              Positioned(
                left: _shadeInset,
                right: _shadeInset,
                top: _plankTop - _shadeHeight,
                height: _shadeHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colors.shelfShade.withValues(alpha: 0),
                        colors.shelfShade,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _plankTop,
                height: _plankFaceHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.shelfTop,
                    borderRadius: AppRadii.top(AppRadii.xxs),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _plankTop + _plankFaceHeight,
                height: _plankFrontHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppRadii.xxs),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [colors.shelfFront, colors.shelfFrontDeep],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reports [floor] as its intrinsic height so a fill-remaining layout can
/// shrink the shelf down to it (then scroll) instead of overflowing.
class ShelfHeightFloor extends SingleChildRenderObjectWidget {
  const ShelfHeightFloor({super.key, required this.floor, super.child});

  final double floor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightFloor(floor);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHeightFloor).floor = floor;
  }
}

class _RenderHeightFloor extends RenderProxyBox {
  _RenderHeightFloor(this._floor);

  double _floor;
  set floor(double value) {
    if (value == _floor) return;
    _floor = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _floor;

  @override
  double computeMaxIntrinsicHeight(double width) => _floor;
}
