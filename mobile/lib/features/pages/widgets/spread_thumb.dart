import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import '../../edit/widgets/page_canvas.dart';

/// A spread drawn small (10 grid, 10c sheet): two pages, the fold, a shadow.
/// Fills its width at a 2:1 ratio.
class SpreadThumb extends StatelessWidget {
  const SpreadThumb({
    super.key,
    required this.spread,
    required this.book,
    this.small = false,
  });

  final Spread spread;
  final Book book;

  /// The sheet's 86 pt thumbnail: rounded, tighter shadow.
  final bool small;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: small
              ? AppShadows.spreadThumbSmall
              : AppShadows.spreadThumb,
        ),
        child: ClipRRect(
          borderRadius: small
              ? BorderRadius.circular(AppPage.thumbRadius)
              : BorderRadius.zero,
          child: LayoutBuilder(
            builder: (context, c) {
              final gutter = c.maxWidth * AppPage.thumbGutterFraction;
              return Stack(
                children: [
                  Row(
                    children: [
                      for (final left in const [true, false])
                        Expanded(
                          child: PageCanvas(
                            page: spread.page(left),
                            book: book,
                            isLeft: left,
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: (c.maxWidth - gutter) / 2,
                    width: gutter,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: AppPage.thumbGutter),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
