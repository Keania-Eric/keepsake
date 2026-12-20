import 'package:material_ui/material_ui.dart';

import '../../../data/models/cover_design.dart';
import '../../theme/app_book.dart';
import '../../theme/app_cover.dart';
import '../../theme/app_shadows.dart';
import '../../utils/assets.dart';

/// The front of a cover in one of the 07 templates, laid out on the
/// 210×262 Figma face and scaled to fill its box.
class AppCoverFace extends StatelessWidget {
  const AppCoverFace({
    super.key,
    required this.design,
    required this.title,
    required this.subtitle,
    this.photo,
  });

  final CoverDesign design;
  final String title;
  final String subtitle;

  /// Cover photo for Photo wrap.
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox.fromSize(
        size: AppCover.faceSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ..._layers(),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppBook.coverLight,
                    stops: AppBook.coverLightStops,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _layers() {
    final type = design.type;
    final meta = subtitle.toUpperCase();
    switch (design.template) {
      case CoverTemplate.linen:
        final shade = AppCover.shades[design.shade] ?? AppCover.printedBoard;
        return [
          ColoredBox(color: shade),
          // Design guide: linen texture, Multiply 45%.
          Opacity(
            opacity: AppCover.linenTextureOpacity,
            child: Image(
              image: const AssetImage(AppTextures.coverLinen),
              fit: BoxFit.cover,
              color: shade,
              colorBlendMode: BlendMode.multiply,
            ),
          ),
          _Line(
            title,
            top: AppCover.linenTitleTop,
            style: AppCover.title(
              type,
              AppCover.linenTitleType.$1,
              AppCover.linenTitleType.$2,
              AppCover.linenInk,
            ),
          ),
          _Line(
            meta,
            top: AppCover.linenMetaTop,
            style: AppCover.meta(
              AppCover.linenMetaType.$1,
              AppCover.linenMetaType.$2,
              AppCover.linenInk.withValues(alpha: AppCover.linenMetaAlpha),
            ),
          ),
        ];
      case CoverTemplate.petal:
      case CoverTemplate.boldShapes:
        return [
          Image(
            image: AssetImage(
              design.template == CoverTemplate.petal
                  ? AppImages.coverPetal
                  : AppImages.coverBoldShapes,
            ),
            fit: BoxFit.cover,
          ),
          Positioned.fromRect(
            rect: AppCover.plateRect,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppCover.plate,
                boxShadow: AppShadows.hairline,
              ),
              child: Stack(
                children: [
                  _Line(
                    title,
                    top: AppCover.plateTitleTop,
                    style: AppCover.title(
                      type,
                      AppCover.plateTitleType.$1,
                      AppCover.plateTitleType.$2,
                      AppCover.plateInk,
                    ),
                  ),
                  _Line(
                    meta,
                    top: AppCover.plateMetaTop,
                    style: AppCover.meta(
                      AppCover.plateMetaType.$1,
                      AppCover.plateMetaType.$2,
                      AppCover.plateMeta,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ];
      case CoverTemplate.pressedBloom:
        return [
          const ColoredBox(color: AppCover.bloomFill),
          const Image(
            image: AssetImage(AppImages.coverPressedBloom),
            fit: BoxFit.cover,
          ),
          _Line(
            title,
            top: AppCover.bloomTitleTop,
            style: AppCover.title(
              type,
              AppCover.bloomTitleType.$1,
              AppCover.bloomTitleType.$2,
              AppCover.bloomInk,
            ),
          ),
          _Line(
            meta,
            top: AppCover.bloomMetaTop,
            style: AppCover.meta(
              AppCover.bloomMetaType.$1,
              AppCover.bloomMetaType.$2,
              AppCover.bloomInk.withValues(alpha: AppCover.bloomMetaAlpha),
            ),
          ),
        ];
      case CoverTemplate.photoWrap:
        return design.wrapMode == PhotoWrapMode.fullPhoto
            ? _fullPhoto(type, meta)
            : _aboveTitle(type, meta);
    }
  }

  List<Widget> _fullPhoto(CoverType type, String meta) {
    final p = photo;
    return [
      const ColoredBox(color: AppCover.photoBoard),
      if (p != null) Image(image: p, fit: BoxFit.cover),
      const Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: AppCover.scrimHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: AppCover.scrim,
            ),
          ),
        ),
      ),
      _Line(
        title,
        top: AppCover.photoTitleTop,
        left: AppCover.photoTextLeft,
        style: AppCover.title(
          type,
          AppCover.photoTitleType.$1,
          AppCover.photoTitleType.$2,
          AppCover.photoInk,
        ),
      ),
      _Line(
        meta,
        top: AppCover.photoMetaTop,
        left: AppCover.photoTextLeft,
        style: AppCover.meta(
          AppCover.photoMetaType.$1,
          AppCover.photoMetaType.$2,
          AppCover.photoInk.withValues(alpha: AppCover.photoMetaAlpha),
        ),
      ),
    ];
  }

  List<Widget> _aboveTitle(CoverType type, String meta) {
    final p = photo;
    return [
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppCover.aboveFill,
          ),
        ),
      ),
      Positioned.fromRect(
        rect: AppCover.aboveMatRect,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppCover.plate,
            boxShadow: AppCover.aboveMatShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppCover.aboveMatInset),
            child: p == null
                ? const SizedBox.expand()
                : Image(image: p, fit: BoxFit.cover),
          ),
        ),
      ),
      _Line(
        title,
        top: AppCover.aboveTitleTop,
        style: AppCover.title(
          type,
          AppCover.aboveTitleType.$1,
          AppCover.aboveTitleType.$2,
          AppCover.aboveInk,
        ),
      ),
      _Line(
        meta,
        top: AppCover.aboveMetaTop,
        style: AppCover.meta(
          AppCover.aboveMetaType.$1,
          AppCover.aboveMetaType.$2,
          AppCover.plateMeta,
        ),
      ),
    ];
  }
}

/// One line of cover type: centred (or left-aligned from [left]), shrunk to
/// fit, never wrapped. Ignores the system text scale, like printed type.
class _Line extends StatelessWidget {
  const _Line(this.text, {required this.top, required this.style, this.left});

  final String text;
  final double top;
  final double? left;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final inset = left ?? AppCover.photoTextLeft;
    return Positioned(
      top: top,
      left: inset,
      right: inset,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: left == null ? Alignment.center : Alignment.centerLeft,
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
