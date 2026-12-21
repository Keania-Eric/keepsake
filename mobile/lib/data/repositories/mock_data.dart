import 'dart:ui' show Color;

import '../../core/utils/assets.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../models/checkout.dart';
import '../models/cover_design.dart';
import '../models/name_ideas.dart';
import '../models/order.dart';
import '../models/photo.dart';
import '../models/print_check.dart';
import '../models/spread.dart';
import '../models/user.dart';

/// Demo content taken from the Figma screens (02 Home). Colours here are
/// book content (each book's own cloth), not UI tokens.
abstract final class MockData {
  static List<Book> books(DateTime now) => [
    const Book(
      id: 'uni-final-year',
      title: 'Uni Final Year',
      status: BookStatus.delivered,
      edition: 1,
      coverShade: Color(0xFF4A3428),
      spine: SpineDesign(
        board: Color(0xFF4A3428),
        ink: Color(0xFFE9DCC4),
        width: 34,
        height: 150,
      ),
    ),
    const Book(
      id: 'abuja-roadtrip',
      title: 'Abuja Roadtrip',
      status: BookStatus.delivered,
      edition: 2,
      coverShade: Color(0xFFD9CFBD),
      spine: SpineDesign(
        board: Color(0xFFD9CFBD),
        ink: Color(0xFF4A2E2A),
        width: 30,
        height: 133,
        pattern: AppImages.petalPattern,
      ),
    ),
    const Book(
      id: 'besties-21st',
      title: 'Bestie’s 21st',
      status: BookStatus.delivered,
      edition: 3,
      coverShade: Color(0xFF7E8C6E),
      spine: SpineDesign(
        board: Color(0xFF7E8C6E),
        ink: Color(0xFFF1ECDF),
        width: 40,
        height: 159,
        largeTitle: true,
      ),
    ),
    const Book(
      id: 'owambe-szn',
      title: 'Owambe Szn',
      status: BookStatus.ordered,
      edition: 4,
      coverShade: Color(0xFF8E9A79),
      spine: SpineDesign(
        board: Color(0xFF8E9A79),
        ink: Color(0xFFF1ECDF),
        width: 26,
        height: 125,
        motif: AppImages.pressedBloom,
      ),
    ),
    Book(
      id: 'detty-december',
      title: 'Detty December',
      status: BookStatus.draft,
      coverShade: const Color(0xFFBDB49F),
      photoCount: 34,
      pageCount: 32,
      editedAt: now.subtract(const Duration(hours: 2)),
      printReady: 0.92,
      coverPhoto: 'assets/images/photos/detty_december_cover.jpg',
      spine: const SpineDesign(
        board: Color(0xFFB65A3C),
        ink: Color(0xEBFAF0E4),
        width: 30,
        height: 142,
      ),
    ),
  ];

  /// Read-only sneak-peek link (14a). **[ASSUMPTION]** Figma shows its
  /// prototype host; the app's own domain isn't decided.
  static const peekLink = 'keepsake.app/preview?peek=1';

  /// Time on the latest bindery photo (15). **[ASSUMPTION]** fixed mock.
  static const binderyPeekTime = '9:12 AM';

  /// The person using the app (12a, 13).
  static const contact = 'dami@example.com';

  /// The account from I8/I9. **[ASSUMPTION]** No step asks for a name, so
  /// every sign-in lands on Figma's Tolu Adeyemi.
  static User account({String? contact}) =>
      User(name: 'Tolu Adeyemi', contact: contact ?? '+234 812 000 1122');

  /// Figma's prefilled delivery forms (12 gift, 12a for me).
  static DeliveryDetails delivery(DeliveryFor forWhom) => switch (forWhom) {
    DeliveryFor.me => const DeliveryDetails(
      forWhom: DeliveryFor.me,
      name: 'Dami Okafor',
      phone: '+234 812 000 1122',
      address: '7 Admiralty Way, Lekki Phase 1',
      city: 'Lagos, Lagos State',
    ),
    DeliveryFor.gift => const DeliveryDetails(
      forWhom: DeliveryFor.gift,
      name: 'Tolu Adeyemi',
      phone: '+234 803 555 0142',
      address: '14 Bourdillon Road, Ikoyi',
      city: 'Lagos, Lagos State',
      note:
          'For Tolu, every December in one place. Thanks for dragging me to '
          'every single party. — Dami',
      hidePrice: true,
    ),
  };

  /// Edition 004 is at the bindery and arrives on the next Tuesday.
  static Order activeOrder(DateTime now) {
    final daysToTuesday = (DateTime.tuesday - now.weekday) % 7;
    final arrival = now.add(
      Duration(days: daysToTuesday == 0 ? 7 : daysToTuesday),
    );
    return Order(
      id: 'order-004',
      bookId: 'owambe-szn',
      edition: 4,
      stage: OrderStage.binding,
      arrival: DateTime(arrival.year, arrival.month, arrival.day),
      deliverTo: 'To you, Lekki Phase 1',
      delivery: delivery(DeliveryFor.me),
    );
  }

  /// Figma 03 repeats ten demo photos in this order across its grid.
  static const _libraryOrder = [
    0, 1, 2, 3, 4, 5, 6, 0, 7, 8, 9, 4, 1, 2, 3, 7, 5, 6, 0, 4, 8, 9, 1, 3, //
    2, 5, 7, 6,
  ];

  /// 48 library photos: Figma's 28-tile pattern, then all fourteen in turn.
  /// Each stands in for a 12 MP phone original taken on one of Figma 04's
  /// four days, so the server's chapters and print check read like 04 and 06.
  static final List<Photo> library = List.unmodifiable([
    for (var i = 0; i < 48; i++)
      Photo(
        id: 'photo-${i + 1}',
        asset: AppImages.demoPhoto(
          i < _libraryOrder.length ? _libraryOrder[i] : i % 14,
        ),
        takenAt: _takenAt(i),
        width: 4032,
        height: 3024,
      ),
  ]);

  /// Landmark Beach (20 Dec), Friendsmas (24 Dec), Flytime (27 Dec), New
  /// Year's Day: library positions 0–10, 11–24, 25–31 and 32–47; the Figma
  /// selection falls 8 · 11 · 6 · 9 across them, as on 04.
  static DateTime _takenAt(int i) {
    final (day, first) = switch (i) {
      < 11 => (DateTime(2025, 12, 20), 0),
      < 25 => (DateTime(2025, 12, 24), 11),
      < 32 => (DateTime(2025, 12, 27), 25),
      _ => (DateTime(2026), 32),
    };
    return day.add(Duration(hours: 10, minutes: 40 * (i - first)));
  }

  /// Selection on Figma 03: 34 photos, all but these grid positions (the
  /// first six are visible in the frame).
  static const _figmaUnselected = {
    3, 7, 10, 15, 17, 21, 29, 33, 36, 40, 41, 44, 46, 47, //
  };

  static List<Photo> figmaSelection() => [
    for (var i = 0; i < library.length; i++)
      if (!_figmaUnselected.contains(i)) library[i],
  ];

  /// Figma 05's cover shot (the dancing group), used when it was picked;
  /// otherwise the first pick. A real repo would choose the strongest photo.
  static String? _coverFor(List<Photo> photos) {
    if (photos.isEmpty) return null;
    final figma = AppImages.demoPhoto(2);
    return photos.any((p) => p.asset == figma) ? figma : photos.first.asset;
  }

  /// Figma's Photo wrap shot (07b) when picked, else the cover photo.
  static String? _wrapFor(List<Photo> photos) {
    final figma = AppImages.demoPhoto(9);
    return photos.any((p) => p.asset == figma) ? figma : _coverFor(photos);
  }

  /// Printed pages for [photos] photos: Figma lays 34 photos on 32 pages
  /// (some pages hold two). Even, 24 at least (the print minimum, 10f).
  static int pagesFor(int photos) {
    final pages = (photos * 32 / 34).round();
    return (pages + pages % 2).clamp(24, 200);
  }

  /// Demo photos on Figma 06's chapter strip, one pair per chapter (the
  /// fourth card's right photo is off-frame; demo 7 stands in).
  static const _figmaSpreads = [(0, 3), (6, 2), (5, 1), (4, 7)];

  /// 06's check for Figma's draft: 92, two soft photos (both in the third
  /// chapter's spread), spine text missing.
  static PrintCheck printCheck(
    Book book,
    List<Chapter> chapters, {
    List<Spread> laid = const [],
  }) {
    final empty = laid.fold(0, (n, s) => n + s.emptySlots);
    final photos = book.photos;
    final assets = {for (final p in photos) p.asset};
    var start = 0;
    final spreads = <StripSpread>[];
    for (final (i, c) in chapters.indexed) {
      if (c.photoCount >= 2) {
        final (a, b) = i < _figmaSpreads.length ? _figmaSpreads[i] : (-1, -1);
        final left = AppImages.demoPhoto(a.clamp(0, 9));
        final right = AppImages.demoPhoto(b.clamp(0, 9));
        final figma = a >= 0 && assets.contains(left) && assets.contains(right);
        spreads.add(
          StripSpread(
            left: figma ? left : photos[start].asset,
            right: figma ? right : photos[start + 1].asset,
            flagged: i == 2,
          ),
        );
      }
      start += c.photoCount;
    }
    final blurry = spreads.any((s) => s.flagged) ? 2 : 0;
    final spineMissing = book.spineText?.trim().isEmpty ?? true;
    return PrintCheck(
      score: 100 - blurry * 2 - empty * 2 - (spineMissing ? 4 : 0),
      photoCount: photos.length,
      pageCount: book.pageCount,
      chapterCount: chapters.length,
      blurryCount: blurry,
      emptySlots: empty,
      needsSpineText: spineMissing,
      spreads: spreads,
    );
  }

  /// "Start a new book from this one" (06a).
  static Book copyOf(Book book, DateTime now) => Book(
    id: 'draft-${now.microsecondsSinceEpoch}',
    title: '${book.title} (copy)',
    subtitle: book.subtitle,
    spineText: book.spineText,
    status: BookStatus.draft,
    coverShade: book.coverShade,
    spine: book.spine,
    photoCount: book.photoCount,
    pageCount: book.pageCount,
    editedAt: now,
    coverPhoto: book.coverPhoto,
    photos: book.photos,
    cover: book.cover,
    format: book.format,
  );

  /// 05's suggestions for Figma's December photos.
  static const nameIdeas = NameIdeas(
    title: 'Detty December',
    ideas: ['Lagos, Loud', "December '26", 'The Crew', 'Eko Nights'],
    subtitle: 'Lagos · 2026',
  );

  /// A new draft from freshly picked photos, in the unstyled sand cloth of
  /// 02 and 06 (05's sage is the odd frame out).
  static Book newDraft(List<Photo> photos, DateTime now) => Book(
    id: 'draft-${now.microsecondsSinceEpoch}',
    title: 'Untitled book',
    status: BookStatus.draft,
    coverShade: const Color(0xFFBFB59F),
    photoCount: photos.length,
    pageCount: pagesFor(photos.length),
    editedAt: now,
    photos: List.unmodifiable(photos),
    coverPhoto: _coverFor(photos),
    cover: CoverDesign(wrapPhoto: _wrapFor(photos)),
    spine: const SpineDesign(
      board: Color(0xFFBFB59F),
      ink: Color(0xFF3B3730),
      width: 30,
      height: 142,
    ),
  );

  /// Chapters on Figma 04 for 34 photos: 8 · 11 · 6 · 9.
  static const _chapters = [
    ('Landmark Beach, 20 Dec', 8),
    ('Friendsmas, Ikoyi', 11),
    ('Flytime Fest night', 6),
    ('New Year’s Day', 9),
  ];

  /// Splits [photoCount] photos across Figma's four chapters in the same
  /// proportions; the last chapter takes the remainder.
  static List<Chapter> chapters(int photoCount) {
    const total = 34;
    final out = <Chapter>[];
    var used = 0;
    for (final (i, (title, n)) in _chapters.indexed) {
      final count = i == _chapters.length - 1
          ? photoCount - used
          : (photoCount * n / total).round();
      if (count <= 0) continue;
      out.add(Chapter(title: title, photoCount: count));
      used += count;
    }
    return out;
  }
}
