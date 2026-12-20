import '../../core/utils/assets.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../models/spread.dart';
import 'mock_data.dart';

/// Lays a draft's photos out on spreads the way Figma 09 shows them: the
/// title page opposite the cover shot, Friendsmas on pages 13–14, and the
/// rest cycling through the photo layouts chapter by chapter.
abstract final class MockSpreads {
  static const dedication = 'For the crew who made December unforgettable.';
  static const openingChapter = 'OPENING SPREAD · TITLE PAGE';
  static const _openingCaption = 'When Rema came on and we lost it.';
  static const _cycle = [
    (PageLayout.fullBleed, PageLayout.gallery),
    (PageLayout.pair, PageLayout.fullBleed),
    (PageLayout.gallery, PageLayout.grid),
    (PageLayout.grid, PageLayout.fullBleed),
  ];

  static List<Spread> forBook(Book book) {
    final photos = [for (final p in book.photos) p.asset];
    if (photos.isEmpty) return const [];
    final chapters = MockData.chapters(photos.length);
    final cover = book.coverPhoto ?? photos.first;
    final rest = [...photos]..remove(cover);
    var next = 0;
    String take() => rest.isEmpty ? cover : rest[next++ % rest.length];

    BookPage fill(PageLayout l) => BookPage(
      layout: l,
      slots: [for (var i = 0; i < l.slots; i++) PlacedPhoto(take())],
    );

    final count = (book.pageCount / 2).ceil();
    return [
      for (var s = 0; s < count; s++)
        if (s == 0)
          Spread(
            number: 1,
            chapter: openingChapter,
            left: const BookPage(layout: PageLayout.title),
            right: BookPage(
              layout: PageLayout.gallery,
              slots: [PlacedPhoto(cover, soft: true)],
              caption: _openingCaption,
            ),
          )
        else if (s == count - 1 && s > 6)
          Spread(
            number: s * 2 + 1,
            chapter: _chapterFor(chapters, s),
            left: fill(PageLayout.gallery),
            right: const BookPage(
              layout: PageLayout.text,
              caption: 'Till next December.',
            ),
          )
        else if (s == 6)
          Spread(
            number: 13,
            chapter: 'FRIENDSMAS, IKOYI',
            left: BookPage(
              layout: PageLayout.grid,
              slots: [
                for (final i in const [4, 11, 12, 10])
                  PlacedPhoto(AppImages.demoPhoto(i)),
              ],
            ),
            right: BookPage(
              layout: PageLayout.fullBleed,
              slots: [PlacedPhoto(AppImages.demoPhoto(10))],
              caption: 'First sunrise of 2027',
            ),
          )
        else
          () {
            final (l, r) = _cycle[s % _cycle.length];
            return Spread(
              number: s * 2 + 1,
              chapter: _chapterFor(chapters, s),
              left: fill(l),
              right: fill(r),
            );
          }(),
    ];
  }

  /// Four spreads to a chapter, as 10 groups them.
  static String _chapterFor(List<Chapter> chapters, int spread) {
    if (chapters.isEmpty) return '';
    return chapters[(spread ~/ 4).clamp(0, chapters.length - 1)].title
        .toUpperCase();
  }
}
