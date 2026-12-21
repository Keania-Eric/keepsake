import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_book.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/photo_image.dart';

/// A mount window and what's in it. [drop] runs 0 → 1 as the print lands.
typedef BookSlot = ({String? photo, double drop});

const BookSlot emptySlot = (photo: null, drop: 0);

enum BookSide { left, right }

/// One page of the open book (04): paper, mount windows, prints, caption
/// and the gutter shading for its [side]. Left pages hold one portrait
/// window; right pages hold two landscape windows.
class BookPage extends StatelessWidget {
  const BookPage({
    super.key,
    required this.side,
    required this.slots,
    this.caption,
  });

  final BookSide side;
  final List<BookSlot> slots;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final left = side == BookSide.left;
    final windows = left
        ? const [AppBook.portraitWindow]
        : const [AppBook.landscapeWindow, AppBook.landscapeWindow];
    return SizedBox.fromSize(
      size: AppBook.pageSize,
      child: Stack(
        children: [
          const Positioned.fill(child: _Paper()),
          for (final (i, size) in windows.indexed)
            Positioned(
              left: AppBook.windowInset.dx,
              top:
                  AppBook.windowInset.dy +
                  i * (AppBook.landscapeWindow.height + AppBook.windowGap),
              width: size.width,
              height: size.height,
              child: _Window(slot: i < slots.length ? slots[i] : emptySlot),
            ),
          if (caption case final String c)
            Positioned(
              left: AppBook.windowInset.dx,
              right: AppBook.windowInset.dx,
              top: AppBook.captionTop,
              child: Text(
                c,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: AppBook.caption,
              ),
            ),
          Positioned.fill(child: _GutterShade(side: side)),
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(color: AppBook.page),
      child: Opacity(
        opacity: AppBook.textureOpacity,
        child: Image(
          image: AssetImage(AppTextures.coverLinen),
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}

/// Figma: pages darken toward the spine (16%) and slightly at the fore edge.
class _GutterShade extends StatelessWidget {
  const _GutterShade({required this.side});

  final BookSide side;

  @override
  Widget build(BuildContext context) {
    const edge = AppBook.gutterEdge;
    const spine = AppBook.gutterSpine;
    const clear = AppBook.clear;
    final left = side == BookSide.left;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: left
                ? const [edge, clear, clear, spine]
                : const [spine, clear, clear, edge],
            stops: left ? const [0, 0.2, 0.82, 1] : const [0, 0.18, 0.8, 1],
          ),
        ),
      ),
    );
  }
}

/// Pressed mount window; a print drops into it once it has a photo.
class _Window extends StatelessWidget {
  const _Window({required this.slot});

  final BookSlot slot;

  @override
  Widget build(BuildContext context) {
    final photo = slot.photo;
    final t = AppMotion.standardCurve.transform(slot.drop.clamp(0, 1));
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          // Pressed-in look: light lip at the bottom, soft shade at the top.
          decoration: BoxDecoration(
            color: AppBook.mount,
            borderRadius: BorderRadius.all(Radius.circular(AppBook.pageRadius)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppBook.mountShade,
                AppBook.mount,
                AppBook.mount,
                AppBook.mountHighlight,
              ],
              stops: [0, 0.04, 0.98, 1],
            ),
          ),
        ),
        if (photo != null && t > 0)
          Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, -AppMotion.printDropRise * (1 - t)),
              child: Transform.scale(
                scale: 1 + (AppMotion.printDropScale - 1) * (1 - t),
                child: _Print(photo: photo),
              ),
            ),
          ),
      ],
    );
  }
}

/// Mounted print: cream mat, photo, gloss, four dark photo corners.
class _Print extends StatelessWidget {
  const _Print({required this.photo});

  final String photo;

  @override
  Widget build(BuildContext context) {
    const c = AppBook.corner;
    const out = -AppBook.cornerOut;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppBook.mat,
            boxShadow: AppBook.printShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppBook.matInset),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppBook.gloss, AppBook.glossClear],
                  stops: [0, 0.38],
                ),
                border: Border.all(color: AppBook.photoEdge, width: 0.5),
              ),
              child: Image(image: photoImage(photo), fit: BoxFit.cover),
            ),
          ),
        ),
        for (final (l, t) in const [
          (true, true),
          (false, true),
          (true, false),
          (false, false),
        ])
          Positioned(
            left: l ? out : null,
            right: l ? null : out,
            top: t ? out : null,
            bottom: t ? null : out,
            width: c,
            height: c,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppBook.cornerTop, AppBook.cornerBottom],
                ),
                boxShadow: AppBook.cornerShadow,
              ),
            ),
          ),
      ],
    );
  }
}
