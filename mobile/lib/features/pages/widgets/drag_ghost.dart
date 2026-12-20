import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import 'spread_thumb.dart';

/// The lifted spread (10a/10b): follows the finger, slightly enlarged and
/// tilted. Drawn in the screen's own stack, under the bin, so the bin stays
/// visible while the spread is over it.
class DragGhost extends StatelessWidget {
  const DragGhost({
    super.key,
    required this.spread,
    required this.book,
    required this.width,
    required this.pointer,
  });

  final Spread spread;
  final Book book;

  /// The resting tile's width.
  final double width;

  /// Finger position in the enclosing stack's coordinates.
  final Offset pointer;

  /// Figma 10a/10b: 183 pt wide from a 172 pt tile, turned 1.5°.
  static const scale = 1.06;
  static const tilt = 0.026;

  /// The finger sits this far below the ghost's top edge, centred.
  static const grip = AppSpacing.s12;

  @override
  Widget build(BuildContext context) {
    final w = width * scale;
    return Positioned(
      left: pointer.dx - w / 2,
      top: pointer.dy - grip,
      width: w,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: tilt,
          child: DecoratedBox(
            decoration: const BoxDecoration(boxShadow: AppPage.lift),
            child: SpreadThumb(spread: spread, book: book),
          ),
        ),
      ),
    );
  }
}
