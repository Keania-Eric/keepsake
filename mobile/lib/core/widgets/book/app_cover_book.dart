import 'package:material_ui/material_ui.dart';

import '../../../data/models/cover_design.dart';
import '../../theme/app_cover.dart';
import '../../theme/app_shadows.dart';
import '../../utils/context_ext.dart';
import 'app_cover_face.dart';

/// A closed book in a cover template (07): back board, page block and
/// [AppCoverFace]. Drawn on the 210×262 Figma cover and scaled to [width].
class AppCoverBook extends StatelessWidget {
  const AppCoverBook({
    super.key,
    required this.design,
    required this.title,
    required this.subtitle,
    required this.width,
    this.photo,
    this.small = false,
  });

  final CoverDesign design;
  final String title;
  final String subtitle;
  final double width;
  final ImageProvider? photo;

  /// Thumbnail shadow (07 strip) instead of the full book shadow.
  final bool small;

  static Color boardFor(CoverDesign d) => switch (d.template) {
    CoverTemplate.linen => Color.lerp(
      AppCover.shades[d.shade],
      AppCover.darken,
      AppCover.linenBackDarken,
    )!,
    CoverTemplate.petal || CoverTemplate.boldShapes => AppCover.printedBoard,
    CoverTemplate.pressedBloom => AppCover.bloomBoard,
    CoverTemplate.photoWrap => AppCover.photoBoard,
  };

  /// The colour of the cover's front at its lower-right corner.
  static Color clothFor(CoverDesign d) => switch (d.template) {
    CoverTemplate.linen => AppCover.shades[d.shade] ?? AppCover.printedBoard,
    CoverTemplate.petal || CoverTemplate.boldShapes => AppCover.printedBoard,
    CoverTemplate.pressedBloom => AppCover.bloomFill,
    CoverTemplate.photoWrap =>
      d.wrapMode == PhotoWrapMode.fullPhoto
          ? AppCover.photoBoard
          : AppCover.aboveFill.last,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const face = AppCover.faceSize;
    const back = AppCover.backOffset;
    const pages = AppCover.pagesOffset;
    final k = width / face.width;
    return SizedBox(
      width: width + back * k,
      height: (face.height + back) * k,
      child: FittedBox(
        child: SizedBox(
          width: face.width + back,
          height: face.height + back,
          child: Stack(
            children: [
              Positioned(
                left: back,
                top: back,
                width: face.width,
                height: face.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: boardFor(design),
                    borderRadius: BorderRadius.circular(AppCover.backRadius),
                    boxShadow: small ? AppShadows.card : AppShadows.book,
                  ),
                ),
              ),
              Positioned(
                left: pages,
                top: pages,
                width: face.width,
                height: face.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppCover.pagesRadius),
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
                width: face.width,
                height: face.height,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppCover.hingeRadius),
                    right: Radius.circular(AppCover.edgeRadius),
                  ),
                  child: AppCoverFace(
                    design: design,
                    title: title,
                    subtitle: subtitle,
                    photo: photo,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
