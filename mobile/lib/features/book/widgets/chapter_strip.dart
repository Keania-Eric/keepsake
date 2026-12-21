import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/models/print_check.dart';

/// 06 chapter strip: one spread thumbnail per chapter, scrolling sideways.
/// A terracotta dot marks a spread with a photo that may print soft.
class ChapterStrip extends StatelessWidget {
  const ChapterStrip({super.key, required this.spreads, required this.onTap});

  final List<StripSpread> spreads;
  final ValueChanged<int> onTap;

  // Figma 06: 98×58 cards 12 apart from x 18, 4 pt above and below for the
  // shadow.
  static const _edge = 18.0;
  static const _shadowRoom = AppSpacing.s4;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('book.strip'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: _edge,
        vertical: _shadowRoom,
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          for (final (i, s) in spreads.indexed)
            AppPressable(
              key: Key('book.spread.$i'),
              onTap: () => onTap(i),
              child: Semantics(
                label:
                    'Chapter ${i + 1} spread'
                    '${s.flagged ? ', has a photo that may print blurry' : ''}',
                child: _SpreadThumb(spread: s),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpreadThumb extends StatelessWidget {
  const _SpreadThumb({required this.spread});

  final StripSpread spread;

  static const size = Size(98, 58);
  static const _photo = Size(43, 46);
  static const _inset = Offset(4, 6);
  static const _dot = 9.0;
  static const _dotInset = Offset(5, 3);

  /// Decode size for a 43 pt photo at 3x and up.
  static const _decodeWidth = 192;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget photo(String asset) => SizedBox.fromSize(
      size: _photo,
      child: Image(
        image: photoImage(asset, width: _decodeWidth),
        fit: BoxFit.cover,
      ),
    );
    return SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          boxShadow: AppShadows.stripSpread,
        ),
        child: Stack(
          children: [
            Positioned(
              left: _inset.dx,
              top: _inset.dy,
              child: Row(
                spacing: AppSpacing.s4,
                children: [photo(spread.left), photo(spread.right)],
              ),
            ),
            if (spread.flagged)
              Positioned(
                right: _dotInset.dx,
                top: _dotInset.dy,
                child: Container(
                  key: const Key('book.spread.flag'),
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surfaceCard),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
