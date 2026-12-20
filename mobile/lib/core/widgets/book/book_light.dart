import 'package:material_ui/material_ui.dart';

import '../../utils/context_ext.dart';

/// Light on a cover or spine (Rendering books › Light): left-to-right
/// sheen → clear → shade.
class BookLight extends StatelessWidget {
  const BookLight({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.bookSheen,
              colors.bookSheen.withValues(alpha: 0),
              colors.bookShade.withValues(alpha: 0),
              colors.bookShade,
            ],
            stops: const [0, 0.35, 0.65, 1],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Hinge on a cover (Rendering books › Light): a 1 pt dark line at 7.5% of
/// the width with a 1 pt light line beside it.
class BookHinge extends StatelessWidget {
  const BookHinge({super.key});

  static const position = 0.075;
  static const _line = 1.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, c) {
          final x = c.maxWidth * position;
          return Stack(
            children: [
              Positioned(
                left: x,
                top: 0,
                bottom: 0,
                width: _line,
                child: ColoredBox(color: colors.hingeDark),
              ),
              Positioned(
                left: x + _line,
                top: 0,
                bottom: 0,
                width: _line,
                child: ColoredBox(color: colors.hingeLight),
              ),
            ],
          );
        },
      ),
    );
  }
}
