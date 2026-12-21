import 'dart:ui' show Offset;

import '../../core/theme/app_cover.dart';
import '../../core/utils/assets.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../models/cover_design.dart';
import '../models/name_ideas.dart';
import '../models/photo.dart';
import '../models/print_check.dart';
import '../models/spread.dart';

/// A book's photos as the server numbers them, matched to this device's
/// library by `client_ref`. A photo this device doesn't have (picked on
/// another phone) is drawn from its signed `url`; see photo_image.dart.
class BookPhotos {
  BookPhotos(List<(String, Photo)> photos)
    : _photos = List.unmodifiable(photos);

  /// From `GET /books/{id}/photos` or a new draft's `photos`.
  factory BookPhotos.fromJson(List<dynamic> json, List<Photo> library) {
    final byRef = {for (final p in library) p.id: p};
    return BookPhotos([
      for (final j in json.cast<Map<String, dynamic>>())
        (
          j['id'] as String,
          byRef[j['client_ref']] ??
              Photo(
                id: j['client_ref'] as String,
                asset: j['url'] as String? ?? '',
              ),
        ),
    ]);
  }

  final List<(String, Photo)> _photos;

  List<Photo> get local => [for (final (_, p) in _photos) p];

  String? assetOf(String? serverId) {
    for (final (id, p) in _photos) {
      if (id == serverId) return p.asset;
    }
    return null;
  }

  /// The server id for an asset. Demo stand-ins share assets, so the first
  /// photo showing it wins; real library photos are unique.
  String? idOf(String? asset) {
    for (final (id, p) in _photos) {
      if (p.asset == asset) return id;
    }
    return null;
  }
}

/// JSON ⇄ models for openapi/components/books.yaml. Enum values are the Dart
/// names in snake_case.
abstract final class BookJson {
  static String snake(Enum e) => e.name.replaceAllMapped(
    RegExp('[A-Z]'),
    (m) => '_${m[0]!.toLowerCase()}',
  );

  static T _enum<T extends Enum>(List<T> values, Object? json) =>
      values.firstWhere((v) => snake(v) == json, orElse: () => values.first);

  static Book book(Map<String, dynamic> j, BookPhotos photos) {
    final cover = coverDesign(j['cover'] as Map<String, dynamic>, photos);
    final pages = j['page_count'] as int;
    return Book(
      id: j['id'] as String,
      title: j['title'] as String,
      subtitle: j['subtitle'] as String?,
      spineText: j['spine_text'] as String?,
      status: _enum(BookStatus.values, j['status']),
      coverShade: AppCover.shades[cover.shade]!,
      spine: spine(cover, pages),
      photoCount: j['photo_count'] as int,
      pageCount: pages,
      editedAt: DateTime.parse(j['edited_at'] as String).toLocal(),
      printReady: (j['print_ready'] as num).toDouble(),
      coverPhoto: photos.assetOf(j['cover_photo_id'] as String?),
      edition: j['edition'] as int?,
      photos: photos.local,
      cover: cover,
      format: _enum(BookFormat.values, j['format']),
    );
  }

  /// The shelf spine (02) is drawn from the cover: its cloth and print,
  /// thicker with more pages (the mock's 32 pages → 30 pt).
  static SpineDesign spine(CoverDesign cover, int pages) => SpineDesign(
    board: AppCover.shades[cover.shade]!,
    ink: cover.shade == CoverShade.sand ? AppCover.plateInk : AppCover.linenInk,
    width: (18 + pages * 0.375).clamp(26, 40),
    height: 142,
    pattern: cover.template == CoverTemplate.petal
        ? AppImages.petalPattern
        : null,
    motif: cover.template == CoverTemplate.pressedBloom
        ? AppImages.pressedBloom
        : null,
  );

  static CoverDesign coverDesign(Map<String, dynamic> j, BookPhotos photos) =>
      CoverDesign(
        template: _enum(CoverTemplate.values, j['template']),
        wrapMode: _enum(PhotoWrapMode.values, j['wrap_mode']),
        shade: _enum(CoverShade.values, j['shade']),
        type: _enum(CoverType.values, j['type']),
        wrapPhoto: photos.assetOf(j['wrap_photo_id'] as String?),
      );

  static Map<String, dynamic> cover(CoverDesign c, BookPhotos photos) => {
    'template': snake(c.template),
    'wrap_mode': snake(c.wrapMode),
    'shade': snake(c.shade),
    'type': snake(c.type),
    'wrap_photo_id': photos.idOf(c.wrapPhoto),
  };

  static Map<String, dynamic> photoInput(Photo p) => {
    'client_ref': p.id,
    'taken_at': switch (p.takenAt) {
      final t? => dateTime(t),
      null => null,
    },
    'width': p.width > 0 ? p.width : 1,
    'height': p.height > 0 ? p.height : 1,
    if ((p.lat, p.lng) case (final lat?, final lng?))
      'location': {'lat': lat, 'lng': lng},
  };

  /// RFC 3339 with the device's UTC offset, so the server knows the local day.
  static String dateTime(DateTime t) {
    final o = t.timeZoneOffset;
    String two(int n) => n.toString().padLeft(2, '0');
    final sign = o.isNegative ? '-' : '+';
    final mins = o.inMinutes.abs();
    final local = t.toIso8601String().split('.').first;
    return '$local$sign${two(mins ~/ 60)}:${two(mins % 60)}';
  }

  static List<Chapter> chapters(Map<String, dynamic> j) => [
    for (final c in (j['chapters'] as List).cast<Map<String, dynamic>>())
      Chapter(title: c['title'] as String, photoCount: c['photo_count'] as int),
  ];

  static NameIdeas nameIdeas(Map<String, dynamic> j) => NameIdeas(
    title: j['title'] as String,
    ideas: (j['ideas'] as List).cast<String>(),
    subtitle: j['subtitle'] as String,
  );

  static PrintCheck printCheck(Map<String, dynamic> j, BookPhotos photos) =>
      PrintCheck(
        score: j['score'] as int,
        photoCount: j['photo_count'] as int,
        pageCount: j['page_count'] as int,
        chapterCount: j['chapter_count'] as int,
        blurryCount: j['blurry_count'] as int,
        emptySlots: j['empty_slots'] as int? ?? 0,
        needsSpineText: j['needs_spine_text'] as bool,
        spreads: [
          for (final s in (j['spreads'] as List).cast<Map<String, dynamic>>())
            StripSpread(
              left: photos.assetOf(s['left_photo_id'] as String) ?? '',
              right: photos.assetOf(s['right_photo_id'] as String) ?? '',
              flagged: s['flagged'] as bool,
            ),
        ],
      );

  static List<Spread> spreads(Map<String, dynamic> j, BookPhotos photos) => [
    for (final s in (j['spreads'] as List).cast<Map<String, dynamic>>())
      Spread(
        number: s['number'] as int,
        chapter: s['chapter'] as String,
        left: _page(s['left'] as Map<String, dynamic>, photos),
        right: _page(s['right'] as Map<String, dynamic>, photos),
      ),
  ];

  static BookPage _page(Map<String, dynamic> j, BookPhotos photos) => BookPage(
    layout: _enum(PageLayout.values, j['layout']),
    slots: [
      for (final s in (j['slots'] as List).cast<Map<String, dynamic>?>())
        switch (s) {
          null => null,
          _ => PlacedPhoto(
            photos.assetOf(s['photo_id'] as String) ?? '',
            soft: s['soft'] as bool? ?? false,
            adjust: _adjust(s['adjust'] as Map<String, dynamic>),
          ),
        },
    ],
    caption: j['caption'] as String,
    place: _enum(CaptionPlace.values, j['place']),
    style: _enum(CaptionStyle.values, j['style']),
    heading: j['heading'] as String,
    softAccepted: j['soft_accepted'] as bool,
  );

  static PhotoAdjust _adjust(Map<String, dynamic> j) => PhotoAdjust(
    zoom: (j['zoom'] as num).toDouble(),
    offset: Offset(
      (j['offset_x'] as num).toDouble(),
      (j['offset_y'] as num).toDouble(),
    ),
    quarterTurns: j['quarter_turns'] as int,
    flipped: j['flipped'] as bool,
    fit: j['fit'] as bool,
  );

  static Map<String, dynamic> spreadsBody(
    int revision,
    List<Spread> spreads,
    BookPhotos photos,
  ) => {
    'revision': revision,
    'spreads': [
      for (final s in spreads)
        {
          'number': s.number,
          'chapter': s.chapter,
          'left': _pageJson(s.left, photos),
          'right': _pageJson(s.right, photos),
        },
    ],
  };

  static Map<String, dynamic> _pageJson(BookPage p, BookPhotos photos) => {
    'layout': snake(p.layout),
    'slots': [
      for (final s in p.slots)
        switch (s) {
          null => null,
          final s => {
            'photo_id': photos.idOf(s.asset),
            'adjust': {
              'zoom': s.adjust.zoom,
              'offset_x': s.adjust.offset.dx,
              'offset_y': s.adjust.offset.dy,
              'quarter_turns': s.adjust.quarterTurns,
              'flipped': s.adjust.flipped,
              'fit': s.adjust.fit,
            },
          },
        },
    ],
    'caption': p.caption,
    'place': snake(p.place),
    'style': snake(p.style),
    'heading': p.heading,
    'soft_accepted': p.softAccepted,
  };
}
