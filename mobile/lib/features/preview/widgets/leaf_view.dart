import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/book/app_cover_book.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import '../../pages/widgets/spread_thumb.dart';
import '../preview_view_model.dart';

/// One leaf of the flip-book, bottom-aligned on the stage (11).
class LeafView extends StatelessWidget {
  const LeafView({super.key, required this.leaf, required this.book});

  final Leaf leaf;
  final Book book;

  /// Closed book width: Figma's 177 pt face plus the 5 pt back board.
  static const coverWidth = 182.0;

  @override
  Widget build(BuildContext context) {
    final photo = book.cover.wrapPhoto ?? book.coverPhoto;
    final image = photo == null ? null : photoImage(photo);
    return LayoutBuilder(
      builder: (context, c) {
        final spreadWidth = (c.maxWidth - AppPage.spreadMargin * 2).clamp(
          0.0,
          AppPage.spread.width,
        );
        final Widget child = switch (leaf) {
          FrontCover() => _Closed(
            curl: AppCoverBook.clothFor(book.cover),
            child: AppCoverBook(
              design: book.cover,
              title: book.title,
              subtitle: book.subtitle ?? '',
              width: coverWidth,
              photo: image,
            ),
          ),
          BackCover() => _Closed(
            child: _Back(color: AppCoverBook.boardFor(book.cover)),
          ),
          Endpaper() => _Open(
            width: spreadWidth,
            spread: Spread(
              number: 0,
              chapter: '',
              left: const BookPage(layout: PageLayout.text),
              right: BookPage(layout: PageLayout.text, heading: book.title),
            ),
            book: book,
          ),
          SpreadLeaf(:final spread) => _Open(
            width: spreadWidth,
            spread: spread,
            book: book,
          ),
          Colophon() => _Open(
            width: spreadWidth,
            spread: Spread(
              number: 0,
              chapter: '',
              left: BookPage(
                layout: PageLayout.text,
                caption: 'Made with Keepsake · ${book.subtitle ?? ''}',
              ),
              right: const BookPage(layout: PageLayout.text),
            ),
            book: book,
          ),
        };
        return Align(
          alignment: Alignment.bottomCenter,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
      },
    );
  }
}

class _Open extends StatelessWidget {
  const _Open({required this.width, required this.spread, required this.book});

  final double width;
  final Spread spread;
  final Book book;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: DecoratedBox(
      decoration: const BoxDecoration(boxShadow: AppPage.spreadShadow),
      child: SpreadThumb(spread: spread, book: book),
    ),
  );
}

class _Closed extends StatelessWidget {
  const _Closed({required this.child, this.curl});

  final Widget child;

  /// Cloth colour for a lifted corner hinting the cover opens.
  final Color? curl;

  static const _curl = 45.5;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (curl case final Color cloth)
            Positioned(
              right: 0,
              bottom: 0,
              width: _curl,
              height: _curl,
              child: CustomPaint(painter: _Curl(cloth)),
            ),
        ],
      ),
    );
  }
}

/// Lower-right fold: the turned-up corner, shaded so it reads on any cover.
class _Curl extends CustomPainter {
  const _Curl(this.cloth);

  final Color cloth;

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        fold.shift(AppCover.curlShadowOffset),
        Paint()
          ..color = AppCover.curlShadow
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            AppCover.curlShadowBlur / 2,
          ),
      )
      ..drawPath(
        fold,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ?Color.lerp(cloth, AppCover.darken, AppCover.curlDarken),
              ?Color.lerp(cloth, AppCover.darken, AppCover.curlDarken),
              ?Color.lerp(cloth, AppCover.photoInk, AppCover.curlLighten),
            ],
            stops: const [0.48, 0.5, 0.75],
          ).createShader(Offset.zero & size),
      );
  }

  @override
  bool shouldRepaint(_Curl old) => old.cloth != cloth;
}

class _Back extends StatelessWidget {
  const _Back({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final face =
        AppCover.faceSize * (LeafView.coverWidth / AppCover.faceSize.width);
    return Container(
      width: face.width,
      height: face.height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppCover.renderCoverRadius,
        boxShadow: AppShadows.book,
      ),
      alignment: const Alignment(0, 0.8),
      child: Text(
        'Keepsake',
        style: AppPage.title.copyWith(
          color: AppCover.photoInk.withValues(alpha: AppCover.photoMetaAlpha),
        ),
      ),
    );
  }
}
