import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A column whose [flex] child takes the spare height, never less than
/// [minFlexHeight]. When even that does not fit (small phones, large text)
/// the whole column scrolls instead of overflowing.
class AppFillOrScroll extends StatelessWidget {
  const AppFillOrScroll({
    super.key,
    required this.above,
    required this.flex,
    required this.below,
    required this.minFlexHeight,
  });

  final List<Widget> above;
  final Widget flex;
  final List<Widget> below;
  final double minFlexHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...above,
                Expanded(
                  child: _FixedIntrinsic(height: minFlexHeight, child: flex),
                ),
                ...below,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reports [height] as its intrinsic height so scrollables (which cannot
/// answer intrinsics) can sit inside [IntrinsicHeight].
class _FixedIntrinsic extends SingleChildRenderObjectWidget {
  const _FixedIntrinsic({required this.height, super.child});

  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFixedIntrinsic(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFixedIntrinsic renderObject,
  ) => renderObject.height = height;
}

class _RenderFixedIntrinsic extends RenderProxyBox {
  _RenderFixedIntrinsic(this._height);

  double _height;
  set height(double v) {
    if (v == _height) return;
    _height = v;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;
  @override
  double computeMaxIntrinsicHeight(double width) => _height;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  void performLayout() {
    final c = constraints;
    child?.layout(c.copyWith(minHeight: c.maxHeight));
    size = c.biggest;
  }
}
