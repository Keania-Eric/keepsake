import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/widgets/book/app_cover_face.dart';
import '../../../data/models/book.dart';
import '../../../data/models/cover_design.dart';

/// 08's live book: cover, page block and (hardcover) spine board, updating
/// with format, shade, type, title and spine text.
class FormatBookRender extends StatelessWidget {
  const FormatBookRender({
    super.key,
    required this.book,
    required this.spine,
    this.photo,
  });

  final Book book;

  /// Text down the spine board (hardcover).
  final String spine;
  final ImageProvider? photo;

  /// The spine board sticks out this far left of the cover.
  static const _spineOut = 22.0;
  static double get width => AppCover.renderCover.width + _spineOut + 4;
  static double get height =>
      AppCover.renderCover.height + AppCover.renderPagesOffset.dy;

  @override
  Widget build(BuildContext context) {
    final design = book.cover;
    final shade = AppCover.shades[design.shade] ?? AppCover.printedBoard;
    final hard = book.format == BookFormat.hardcover;
    final light = shade.computeLuminance() > _lightCloth;
    final ink = light ? AppCover.aboveInk : AppCover.renderInk;
    const cover = AppCover.renderCover;
    const pages = AppCover.renderPagesOffset;
    return Semantics(
      label: '${design.template.label} ${hard ? 'hardcover' : 'softcover'}',
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned(
              left: _spineOut + pages.dx,
              top: pages.dy,
              width: cover.width,
              height: cover.height,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                  gradient: LinearGradient(colors: AppCover.renderPages),
                  boxShadow: AppCover.renderPagesShadow,
                ),
              ),
            ),
            if (hard)
              Positioned(
                left: 0,
                top: AppCover.renderSpineTop,
                width: AppCover.renderSpine.width,
                height: AppCover.renderSpine.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: shade,
                    borderRadius: AppCover.renderSpineRadius,
                    boxShadow: AppCover.renderSpineShade,
                  ),
                  child: Center(
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Text(
                        spine,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        textScaler: TextScaler.noScaling,
                        style: AppCover.title(
                          design.type,
                          AppCover.renderSpineType.$1,
                          AppCover.renderSpineType.$2,
                          ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: _spineOut,
              top: 0,
              width: cover.width,
              height: cover.height,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: AppCover.renderCoverRadius,
                  boxShadow: AppCover.renderCoverShadow,
                ),
                child: ClipRRect(
                  borderRadius: AppCover.renderCoverRadius,
                  child: design.template == CoverTemplate.linen
                      ? _Cloth(book: book, shade: shade, ink: ink)
                      : AppCoverFace(
                          design: design,
                          title: book.title,
                          subtitle: book.subtitle ?? '',
                          photo: photo,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _lightCloth = 0.35;
}

/// Plain cloth cover with the title and subtitle stamped on (Linen).
class _Cloth extends StatelessWidget {
  const _Cloth({required this.book, required this.shade, required this.ink});

  final Book book;
  final Color shade;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final type = book.cover.type;
    return ColoredBox(
      color: shade,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppCover.renderGloss,
                stops: AppCover.renderGlossStops,
              ),
            ),
          ),
          const Positioned(
            left: AppCover.renderHingeLeft,
            top: 0,
            bottom: 0,
            width: AppCover.renderHinge,
            child: ColoredBox(color: AppCover.renderHingeShade),
          ),
          _Stamp(
            text: book.title,
            top: AppCover.renderTitleTop,
            style: AppCover.title(
              type,
              AppCover.renderTitleType.$1,
              AppCover.renderTitleType.$2,
              ink,
            ),
          ),
          _Stamp(
            text: (book.subtitle ?? '').toUpperCase(),
            top: AppCover.renderMetaTop,
            style: AppCover.meta(
              AppCover.renderMetaType.$1,
              AppCover.renderMetaType.$2,
              ink.withValues(alpha: AppCover.renderMetaAlpha),
              weight: 400,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.text, required this.top, required this.style});

  final String text;
  final double top;
  final TextStyle style;

  static const _inset = 12.0;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _inset,
      right: _inset,
      top: top,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: style,
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}
