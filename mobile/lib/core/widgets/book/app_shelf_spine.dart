import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_shadows.dart';
import '../../utils/context_ext.dart';

/// A spine standing on the Home shelf (02, I8, I9): cloth board, gilt rules
/// near head and foot, a rotated serif title reading upwards, side shading.
class AppShelfSpine extends StatelessWidget {
  const AppShelfSpine({
    super.key,
    required this.title,
    required this.board,
    required this.ink,
    required this.width,
    required this.height,
    this.pattern,
    this.motif,
    this.largeTitle = false,
  });

  final String title;
  final Color board;
  final Color ink;
  final double width;
  final double height;
  final String? pattern;
  final String? motif;
  final bool largeTitle;

  // Measured on 02: rules 12 from the head and 13 from the foot, title foot
  // 22 above the board's foot, motif 20×30 inset 3 from the side, 10 down.
  static const _ruleTop = 12.0;
  static const _ruleBottom = 13.0;
  static const _titleFoot = 22.0;
  static const _titleHead = 18.0;
  static const _motif = Size(20, 30);
  static const _motifTop = 10.0;
  static const _edge = 3.0;
  static const _shadeWidth = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final rule = SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: colors.gilt),
    );
    return Semantics(
      label: title,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: board,
          borderRadius: BorderRadius.circular(AppRadii.xxs),
          boxShadow: AppShadows.shelfSpine,
          image: pattern == null
              ? null
              : DecorationImage(image: AssetImage(pattern!), fit: BoxFit.cover),
        ),
        child: Stack(
          children: [
            if (motif case final String m)
              Positioned(
                top: _motifTop,
                left: _edge,
                right: _edge,
                height: _motif.height,
                child: Image.asset(m, fit: BoxFit.cover),
              ),
            Positioned(left: 0, right: 0, top: _ruleTop, child: rule),
            Positioned(left: 0, right: 0, bottom: _ruleBottom, child: rule),
            Positioned(
              left: 0,
              right: 0,
              top: _titleHead,
              bottom: _titleFoot,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: ExcludeSemantics(
                    child: Text(
                      title,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: (largeTitle ? text.bookSpineLarge : text.bookSpine)
                          .copyWith(color: ink),
                    ),
                  ),
                ),
              ),
            ),
            // Inner shading: a lit left edge, a shadowed right edge.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    stops: [0, _edge / width, 1 - _shadeWidth / width, 1],
                    colors: [
                      colors.bookSheen,
                      colors.bookSheen.withValues(alpha: 0),
                      colors.bookShade.withValues(alpha: 0),
                      colors.bookShade,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
