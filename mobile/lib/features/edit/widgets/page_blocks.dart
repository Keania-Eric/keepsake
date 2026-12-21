import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/utils/photo_image.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';

// Page contents drawn by PageCanvas: adjusted photos, title and text pages.
class AdjustedPhoto extends StatelessWidget {
  const AdjustedPhoto({super.key, required this.photo});

  final PlacedPhoto photo;

  @override
  Widget build(BuildContext context) {
    final a = photo.adjust;
    final image = LayoutBuilder(
      builder: (context, c) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(
            a.offset.dx * c.maxWidth,
            a.offset.dy * c.maxHeight,
            0,
            1,
          )
          ..scaleByDouble(a.zoom * (a.flipped ? -1 : 1), a.zoom, 1, 1)
          ..rotateZ(a.quarterTurns * math.pi / 2),
        child: Image(
          image: photoImage(photo.asset),
          fit: a.fit ? BoxFit.contain : BoxFit.cover,
          width: c.maxWidth,
          height: c.maxHeight,
          gaplessPlayback: true,
        ),
      ),
    );
    // Zoom and pan stay inside the slot: what you see is what prints.
    return ClipRect(child: image);
  }
}

class PageTitleBlock extends StatelessWidget {
  const PageTitleBlock({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: AppPage.titleBlockTop,
      child: IgnorePointer(
        child: Column(
          children: [
            Text(
              'A KEEPSAKE EDITION',
              style: AppPage.edition,
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(height: AppPage.titleGap),
            Text(
              book.title,
              maxLines: 1,
              style: AppPage.title,
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(height: AppPage.subtitleGap),
            Text(
              book.subtitle ?? '',
              style: AppPage.subtitle,
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(height: AppPage.dedicationGap),
            SizedBox(
              width: AppPage.dedicationWidth,
              child: Text(
                'For the crew who made December unforgettable.',
                textAlign: TextAlign.center,
                style: AppPage.dedication,
                textScaler: TextScaler.noScaling,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text layout: a heading and a short line, centred [ASSUMPTION: Figma
/// shows the tile, not a filled text page].
class PageTextBlock extends StatelessWidget {
  const PageTextBlock({super.key, required this.page});

  final BookPage page;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.all(AppPage.captionInset),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (page.heading.isNotEmpty)
                Text(
                  page.heading,
                  textAlign: TextAlign.center,
                  style: AppPage.title,
                  textScaler: TextScaler.noScaling,
                ),
              const SizedBox(height: AppPage.subtitleGap),
              Text(
                page.caption,
                textAlign: TextAlign.center,
                style: AppPage.caption(page.style, 10.5, AppPage.muted),
                textScaler: TextScaler.noScaling,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
