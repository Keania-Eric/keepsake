import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../utils/context_ext.dart';
import 'app_choice_surface.dart';

enum AppSpreadLayout {
  /// Page 1 only (09j): an "Aa" sample instead of a glyph.
  title('Title'),
  fullBleed('Full bleed'),
  gallery('Gallery'),
  pair('Pair'),
  grid('Grid'),
  text('Text');

  const AppSpreadLayout(this.label);
  final String label;
}

enum AppLayoutTileSize {
  /// Four tiles (09): 76×74.
  regular(Size(76, 74)),

  /// Five tiles including Text (09h): 62×62.
  compact(Size(62, 62)),

  /// Six tiles on page 1, Title first (09j): 50×50.
  small(Size(50, 50));

  const AppLayoutTileSize(this.tile);
  final Size tile;
}

/// Layout tile (Layout tiles · *, Layout tile=Text): a glyph of the layout
/// in a sunken tile, label underneath. Selected: white with an ink outline
/// and an ink glyph.
class AppLayoutTile extends StatelessWidget {
  const AppLayoutTile({
    super.key,
    required this.layout,
    required this.selected,
    required this.onTap,
    this.size = AppLayoutTileSize.regular,
    this.label,
  });

  final AppSpreadLayout layout;

  /// Overrides the layout's label (page 1 says "Full").
  final String? label;
  final bool selected;
  final VoidCallback? onTap;
  final AppLayoutTileSize size;

  static const _labelHeight = 25.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return SizedBox(
      width: size.tile.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppChoiceSurface(
            key: Key('layoutTile.${layout.name}'),
            selected: selected,
            onTap: onTap,
            radius: AppRadii.md,
            idle: AppChoiceIdle.sunken,
            semanticLabel: label ?? layout.label,
            child: layout == AppSpreadLayout.title
                ? SizedBox.fromSize(
                    size: size.tile,
                    child: Center(
                      child: Text(
                        'Aa',
                        textScaler: TextScaler.noScaling,
                        style: text.displayL.copyWith(
                          letterSpacing: 0,
                          color: selected ? colors.ink : colors.glyphMuted,
                        ),
                      ),
                    ),
                  )
                : CustomPaint(
                    size: size.tile,
                    painter: _LayoutGlyph(
                      layout,
                      selected ? colors.ink : colors.glyphMuted,
                    ),
                  ),
          ),
          SizedBox(
            height: _labelHeight,
            child: ExcludeSemantics(
              // Scales down rather than widening the tile at large text.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // Figma: label sits on the bottom of its 25 pt slot.
                alignment: Alignment.bottomCenter,
                child: Text(
                  label ?? layout.label,
                  maxLines: 1,
                  style: text.label.copyWith(
                    color: selected ? colors.ink : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glyph rectangles measured in Figma: photo layouts on a 76×74 tile, the
/// Text layout on a 62×62 tile; both scale to the actual tile.
class _LayoutGlyph extends CustomPainter {
  _LayoutGlyph(this.layout, this.color);

  final AppSpreadLayout layout;
  final Color color;

  static const _photoRadius = 2.0;
  static const _textRadius = 1.6;

  static const Map<AppSpreadLayout, List<Rect>> _rects = {
    AppSpreadLayout.title: [],
    AppSpreadLayout.fullBleed: [Rect.fromLTWH(13, 13, 52, 50)],
    AppSpreadLayout.gallery: [
      Rect.fromLTWH(19, 17, 40, 28),
      Rect.fromLTWH(27, 53, 24, 2.5),
    ],
    AppSpreadLayout.pair: [
      Rect.fromLTWH(15, 14, 21, 48),
      Rect.fromLTWH(42, 14, 21, 48),
    ],
    AppSpreadLayout.grid: [
      Rect.fromLTWH(15, 14, 21, 21),
      Rect.fromLTWH(42, 14, 21, 21),
      Rect.fromLTWH(15, 41, 21, 21),
      Rect.fromLTWH(42, 41, 21, 21),
    ],
    AppSpreadLayout.text: [
      Rect.fromLTWH(24, 14.2, 13.1, 1.6),
      Rect.fromLTWH(12.6, 20.7, 35.9, 5.7),
      Rect.fromLTWH(19.1, 32.8, 22.8, 2.4),
      Rect.fromLTWH(22.3, 38.5, 16.3, 2.4),
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final isText = layout == AppSpreadLayout.text;
    final base = isText ? const Size(62, 62) : const Size(76, 74);
    final sx = size.width / base.width;
    final sy = size.height / base.height;
    final paint = Paint()..color = color;
    final r = Radius.circular(isText ? _textRadius : _photoRadius);
    for (final rect in _rects[layout]!) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            rect.left * sx,
            rect.top * sy,
            rect.width * sx,
            rect.height * sy,
          ),
          r,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LayoutGlyph old) =>
      old.layout != layout || old.color != color;
}
