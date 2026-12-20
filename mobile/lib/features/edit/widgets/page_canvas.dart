import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/widgets/app_photo_slot.dart';
import '../../../core/widgets/app_warning_card.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import '../../tour/tour_layer.dart';
import 'page_blocks.dart';

/// One printed page laid out on Figma's 179×178 page and scaled to fill its
/// box. Slots are tappable; the selected one stays lifted while the others
/// dim.
class PageCanvas extends StatelessWidget {
  const PageCanvas({
    super.key,
    required this.page,
    required this.book,
    required this.isLeft,
    this.selectedSlot,
    this.veiled = false,
    this.onSlot,
    this.onEmpty,
    this.onPage,
    this.hideSlot,
    this.tourPhoto = false,
    this.markCaption = false,
    this.onTourPhoto,
  });

  /// T2 step 1 spotlights this page's first photo.
  final bool tourPhoto;

  /// Highlights the caption while the Caption tab edits it (09c).
  final bool markCaption;

  /// Runs once that step is done (opens Adjust).
  final VoidCallback? onTourPhoto;

  final BookPage page;
  final Book book;
  final bool isLeft;

  /// Slot being edited; others dim to 55% when the page has several.
  final int? selectedSlot;

  /// Paper veil while a slot on the other page is selected.
  final bool veiled;
  final ValueChanged<int>? onSlot;
  final ValueChanged<int>? onEmpty;
  final VoidCallback? onPage;

  /// Slot drawn by the crop overlay instead (09b).
  final int? hideSlot;

  Widget _tour(int slot, Widget child) => tourPhoto && slot == 0
      ? TourTarget(id: 'edit.photo', onReached: onTourPhoto, child: child)
      : child;

  static List<Rect> slotsFor(PageLayout l) => switch (l) {
    PageLayout.fullBleed => AppPage.full,
    PageLayout.gallery => AppPage.gallery,
    PageLayout.pair => AppPage.pair,
    PageLayout.grid => AppPage.grid,
    PageLayout.title || PageLayout.text => const [],
  };

  @override
  Widget build(BuildContext context) {
    final rects = slotsFor(page.layout);
    final multi = rects.length > 1;
    final sel = selectedSlot;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPage,
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox.fromSize(
          size: AppPage.size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isLeft ? AppPage.leftPaper : AppPage.rightPaper,
                      stops: isLeft
                          ? AppPage.leftPaperStops
                          : AppPage.rightPaperStops,
                    ),
                  ),
                ),
              ),
              if (page.layout == PageLayout.title) PageTitleBlock(book: book),
              if (page.layout == PageLayout.text) PageTextBlock(page: page),
              // Selected slot last so its lift shadow sits on top.
              for (final i in [
                for (var i = 0; i < rects.length; i++)
                  if (i != sel) i,
                if (sel != null && sel < rects.length) sel,
              ])
                Positioned.fromRect(
                  rect: rects[i],
                  child: Opacity(
                    opacity: multi && sel != null && sel != i
                        ? AppPage.dimOpacity
                        : 1,
                    child: _tour(
                      i,
                      _Slot(
                        key: Key('edit.slot.${isLeft ? 'l' : 'r'}$i'),
                        photo: i < page.slots.length ? page.slots[i] : null,
                        lifted: multi && sel == i,
                        hidden: hideSlot == i,
                        onTap: () => onSlot?.call(i),
                        onEmpty: () => onEmpty?.call(i),
                      ),
                    ),
                  ),
                ),
              // The chip marks a lone photo (09g, T2); grids leave it off (09e).
              if (page.hasSoftPhoto && rects.length == 1 && hideSlot == null)
                Positioned(
                  left: rects.first.left + AppPage.badgeInset.dx,
                  top: rects.first.top + AppPage.badgeInset.dy,
                  child: const AppPhotoBadge(label: 'May print soft'),
                ),
              if (page.caption.isNotEmpty && rects.isNotEmpty) _caption(),
              if (veiled)
                const Positioned.fill(
                  child: IgnorePointer(child: ColoredBox(color: AppPage.veil)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _caption() {
    final l = page.layout;
    final onPhoto =
        l == PageLayout.fullBleed || page.place == CaptionPlace.onPhoto;
    final top = switch (l) {
      PageLayout.fullBleed => AppPage.fullCaptionTop,
      PageLayout.pair => AppPage.pairCaptionTop,
      PageLayout.grid => AppPage.gridCaptionTop,
      _ =>
        page.place == CaptionPlace.onPhoto
            ? AppPage.gallery.first.bottom - AppPage.captionInset
            : AppPage.galleryCaptionTop,
    };
    final beside = page.place == CaptionPlace.beside;
    return Positioned(
      left: AppPage.captionInset,
      right: AppPage.captionInset,
      top: top,
      child: IgnorePointer(
        child: Align(
          alignment: beside ? Alignment.centerRight : Alignment.center,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: markCaption ? AppPage.captionMark : null,
            ),
            child: Padding(
              padding: markCaption ? AppPage.captionMarkPad : EdgeInsets.zero,
              child: Text(
                page.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: beside ? TextAlign.right : TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: AppPage.caption(
                  page.style,
                  AppPage.captionSize(l),
                  onPhoto ? AppPage.onPhoto : AppPage.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    super.key,
    required this.photo,
    required this.lifted,
    required this.hidden,
    required this.onTap,
    required this.onEmpty,
  });

  final PlacedPhoto? photo;
  final bool lifted;
  final bool hidden;
  final VoidCallback onTap;
  final VoidCallback onEmpty;

  @override
  Widget build(BuildContext context) {
    final p = photo;
    if (p == null) {
      return DecoratedBox(
        decoration: BoxDecoration(boxShadow: lifted ? AppPage.lift : null),
        child: AppPhotoSlot(onTap: onEmpty),
      );
    }
    return Semantics(
      button: true,
      label: 'Photo',
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppPage.photoBacking,
            boxShadow: lifted ? AppPage.lift : null,
          ),
          child: hidden ? const SizedBox.expand() : AdjustedPhoto(photo: p),
        ),
      ),
    );
  }
}

/// A photo cropped to its slot with zoom, pan, rotation and flip applied.
