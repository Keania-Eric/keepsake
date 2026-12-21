import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

/// How a page lays out its photos (09 layout tiles). [title] is page 1's
/// title page; [text] holds words only.
enum PageLayout {
  title(0),
  fullBleed(1),
  gallery(1),
  pair(2),
  grid(4),
  text(0);

  const PageLayout(this.slots);

  /// Photo slots the layout holds.
  final int slots;
}

/// Where a caption sits (09c Place).
enum CaptionPlace { below, beside, onPhoto }

/// Caption typeface (09c Style).
enum CaptionStyle { serifItalic, cleanSans, handwritten }

/// Photo adjustments in the crop frame (09b).
@immutable
class PhotoAdjust {
  const PhotoAdjust({
    this.zoom = 1,
    this.offset = Offset.zero,
    this.quarterTurns = 0,
    this.flipped = false,
    this.fit = false,
  });

  /// 1.0–3.0×.
  final double zoom;

  /// Pan inside the frame, as a fraction of the frame size.
  final Offset offset;
  final int quarterTurns;
  final bool flipped;

  /// Fit the whole photo instead of filling the slot.
  final bool fit;

  static const minZoom = 1.0;
  static const maxZoom = 3.0;

  PhotoAdjust copyWith({
    double? zoom,
    Offset? offset,
    int? quarterTurns,
    bool? flipped,
    bool? fit,
  }) => PhotoAdjust(
    zoom: zoom ?? this.zoom,
    offset: offset ?? this.offset,
    quarterTurns: quarterTurns ?? this.quarterTurns,
    flipped: flipped ?? this.flipped,
    fit: fit ?? this.fit,
  );

  @override
  bool operator ==(Object other) =>
      other is PhotoAdjust &&
      other.zoom == zoom &&
      other.offset == offset &&
      other.quarterTurns == quarterTurns &&
      other.flipped == flipped &&
      other.fit == fit;

  @override
  int get hashCode => Object.hash(zoom, offset, quarterTurns, flipped, fit);
}

/// A photo placed in a slot.
@immutable
class PlacedPhoto {
  const PlacedPhoto(
    this.asset, {
    this.soft = false,
    this.adjust = const PhotoAdjust(),
  });

  final String asset;

  /// Low resolution: may print soft (09 badge, 09g card).
  final bool soft;
  final PhotoAdjust adjust;

  PlacedPhoto copyWith({String? asset, bool? soft, PhotoAdjust? adjust}) =>
      PlacedPhoto(
        asset ?? this.asset,
        soft: soft ?? this.soft,
        adjust: adjust ?? this.adjust,
      );

  @override
  bool operator ==(Object other) =>
      other is PlacedPhoto &&
      other.asset == asset &&
      other.soft == soft &&
      other.adjust == adjust;

  @override
  int get hashCode => Object.hash(asset, soft, adjust);
}

/// One printed page.
@immutable
class BookPage {
  const BookPage({
    required this.layout,
    this.slots = const [],
    this.caption = '',
    this.place = CaptionPlace.below,
    this.style = CaptionStyle.serifItalic,
    this.heading = '',
    this.softAccepted = false,
  });

  final PageLayout layout;

  /// One entry per layout slot; null is an empty "+" slot.
  final List<PlacedPhoto?> slots;
  final String caption;
  final CaptionPlace place;
  final CaptionStyle style;

  /// Text layout: the large line above the caption.
  final String heading;

  /// "Keep anyway" was tapped on this page's print warning.
  final bool softAccepted;

  bool get hasSoftPhoto =>
      !softAccepted && slots.any((p) => p != null && p.soft);

  /// Same photos in a new layout: extra photos are kept off-page, missing
  /// slots become empty.
  BookPage withLayout(PageLayout l) {
    final photos = slots.whereType<PlacedPhoto>().toList();
    return copyWith(
      layout: l,
      slots: [
        for (var i = 0; i < l.slots; i++) i < photos.length ? photos[i] : null,
      ],
    );
  }

  BookPage copyWith({
    PageLayout? layout,
    List<PlacedPhoto?>? slots,
    String? caption,
    CaptionPlace? place,
    CaptionStyle? style,
    String? heading,
    bool? softAccepted,
  }) => BookPage(
    layout: layout ?? this.layout,
    slots: slots ?? this.slots,
    caption: caption ?? this.caption,
    place: place ?? this.place,
    style: style ?? this.style,
    heading: heading ?? this.heading,
    softAccepted: softAccepted ?? this.softAccepted,
  );
}

/// Two facing pages, numbered [number]–[number]+1.
@immutable
class Spread {
  const Spread({
    required this.number,
    required this.chapter,
    required this.left,
    required this.right,
  });

  /// Left page number (odd, 1-based).
  final int number;

  /// Eyebrow above the spread, e.g. "FRIENDSMAS, IKOYI".
  final String chapter;
  final BookPage left;
  final BookPage right;

  BookPage page(bool isLeft) => isLeft ? left : right;

  /// Photo frames on either page with no photo yet.
  int get emptySlots =>
      left.slots.where((s) => s == null).length +
      right.slots.where((s) => s == null).length;

  Spread renumbered(int index) =>
      Spread(number: index * 2 + 1, chapter: chapter, left: left, right: right);

  Spread withPage(bool isLeft, BookPage p) => Spread(
    number: number,
    chapter: chapter,
    left: isLeft ? p : left,
    right: isLeft ? right : p,
  );
}
