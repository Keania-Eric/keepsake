import 'package:material_ui/material_ui.dart';

import '../../theme/app_book.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import 'book_light.dart';

/// Measurements of a closed book seen from the front, in pt at [width].
@immutable
class BookFrontGeometry {
  const BookFrontGeometry({
    required this.width,
    required this.height,
    required this.windowInset,
    required this.window,
    required this.mount,
    required this.backDarken,
    this.figmaLight = false,
    this.titleTop = 0,
    this.subtitleTop = 0,
    this.titleScale = 1,
    this.metaScale = 1,
  });

  /// 02 Home draft card (74×96).
  static const thumb = BookFrontGeometry(
    width: 74,
    height: 96,
    windowInset: 9,
    window: Size(56, 48),
    mount: 2,
    backDarken: 0.19,
  );

  /// 05 Name your book (150×186), with a title and subtitle.
  static const hero = BookFrontGeometry(
    width: 150,
    height: 186,
    windowInset: 15,
    window: Size(120, 100),
    mount: 3,
    backDarken: 0.4,
    figmaLight: true,
    titleTop: 134,
    subtitleTop: 155,
  );

  /// 06 Your book (160×204): title 18, subtitle 6.5.
  static const large = BookFrontGeometry(
    width: 160,
    height: 204,
    windowInset: 14,
    window: Size(132, 126),
    mount: 3,
    backDarken: 0.27,
    figmaLight: true,
    titleTop: 152,
    subtitleTop: 177,
    titleScale: 1.2,
    metaScale: 6.5 / 6,
  );

  final double width;
  final double height;
  final double windowInset;

  /// Photo window including its [mount] border.
  final Size window;
  final double mount;

  /// How far the back board darkens towards ink.
  final double backDarken;

  /// Uses 05's measured cover light ([AppBook.coverLight]) instead of the
  /// generic [BookLight] and [BookHinge].
  final bool figmaLight;

  /// Tops of the cover title and subtitle lines.
  final double titleTop;
  final double subtitleTop;

  /// Cover title and subtitle sizes relative to `bookSpine` (15) and
  /// `coverMeta` (6) at this geometry's width.
  final double titleScale;
  final double metaScale;

  static const backOffset = 5.0;
  static const pagesOffset = 3.0;

  // Corner radii at the geometry's width: back board, page block, cover
  // (square-ish at the hinge, rounder at the fore-edge).
  static const backRadius = 3.0;
  static const pagesRadius = 2.0;
  static const coverHingeRadius = 2.0;
  static const coverEdgeRadius = 4.0;

  /// Cloth lighter than this takes dark ink (06 sand); darker takes pale
  /// ink (05 sage).
  static const lightClothLuminance = 0.35;
  static const paleMetaAlpha = 0.75;
  static const deepMetaAlpha = 0.7;
}

/// A closed book seen from the front: back board, page block, cover with a
/// mounted photo window, light and hinge, and optionally a title and
/// subtitle. Proportions come from [geometry]; every part scales with
/// [width].
class AppBookThumb extends StatelessWidget {
  const AppBookThumb({
    super.key,
    required this.shade,
    this.photo,
    this.width,
    this.geometry = BookFrontGeometry.thumb,
    this.title,
    this.subtitle,
  });

  final Color shade;
  final ImageProvider? photo;

  /// Cover width; defaults to the geometry's own width.
  final double? width;
  final BookFrontGeometry geometry;

  /// Cover title; scales down to fit on one line.
  final String? title;

  /// Printed under the title in spaced capitals.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final g = geometry;
    final w = width ?? g.width;
    final k = w / g.width;
    final h = g.height * k;
    final lightCloth =
        shade.computeLuminance() > BookFrontGeometry.lightClothLuminance;
    final ink = lightCloth ? colors.coverInkDeep : colors.coverInkPale;
    final metaAlpha = lightCloth
        ? BookFrontGeometry.deepMetaAlpha
        : BookFrontGeometry.paleMetaAlpha;
    const back = BookFrontGeometry.backOffset;
    const pages = BookFrontGeometry.pagesOffset;
    final coverRadius = BorderRadius.horizontal(
      left: Radius.circular(BookFrontGeometry.coverHingeRadius * k),
      right: Radius.circular(BookFrontGeometry.coverEdgeRadius * k),
    );
    return SizedBox(
      width: w + back * k,
      height: h + back * k,
      child: Stack(
        children: [
          Positioned(
            left: back * k,
            top: back * k,
            width: w,
            height: h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.lerp(shade, colors.ink, g.backDarken),
                borderRadius: BorderRadius.circular(
                  BookFrontGeometry.backRadius * k,
                ),
                boxShadow: g == BookFrontGeometry.thumb
                    ? AppShadows.bookBack
                    : AppShadows.book,
              ),
            ),
          ),
          Positioned(
            left: pages * k,
            top: pages * k,
            width: w,
            height: h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  BookFrontGeometry.pagesRadius * k,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.pageEdgeLight, colors.pageEdgeDark],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: w,
            height: h,
            child: ClipRRect(
              borderRadius: coverRadius,
              child: ColoredBox(
                color: shade,
                child: Stack(
                  children: [
                    if (photo != null)
                      Positioned(
                        left: g.windowInset * k,
                        top: g.windowInset * k,
                        width: g.window.width * k,
                        height: g.window.height * k,
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colors.photoMount,
                              width: g.mount * k,
                            ),
                          ),
                          child: Image(image: photo!, fit: BoxFit.cover),
                        ),
                      ),
                    if (g.figmaLight)
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: AppBook.coverLight,
                                stops: AppBook.coverLightStops,
                              ),
                            ),
                          ),
                        ),
                      )
                    else ...const [
                      Positioned.fill(child: BookLight()),
                      Positioned.fill(child: BookHinge()),
                    ],
                    if (title case final String t)
                      _CoverLine(
                        top: g.titleTop * k,
                        scale: k * g.titleScale,
                        child: Text(
                          t,
                          key: const Key('book.coverTitle'),
                          maxLines: 1,
                          style: context.text.bookSpine.copyWith(color: ink),
                        ),
                      ),
                    if (subtitle case final String s)
                      _CoverLine(
                        top: g.subtitleTop * k,
                        scale: k * g.metaScale,
                        child: Text(
                          s.toUpperCase(),
                          maxLines: 1,
                          style: context.text.coverMeta.copyWith(
                            color: ink.withValues(alpha: metaAlpha),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One centred line of cover type at [top]. Printed type scales with the
/// book, not the device text size, and shrinks to fit the cover.
class _CoverLine extends StatelessWidget {
  const _CoverLine({
    required this.top,
    required this.scale,
    required this.child,
  });

  final double top;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppSpacing.s12 * scale,
      right: AppSpacing.s12 * scale,
      top: top,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    );
  }
}
