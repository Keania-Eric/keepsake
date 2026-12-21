import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

import 'cover_design.dart';
import 'photo.dart';

enum BookStatus { draft, ordered, delivered }

/// Print formats on 08.
enum BookFormat { softcover, hardcover }

/// How a book looks standing on the shelf (02). Sizes and colours are
/// per-book content, not design tokens.
@immutable
class SpineDesign {
  const SpineDesign({
    required this.board,
    required this.ink,
    required this.width,
    required this.height,
    this.pattern,
    this.motif,
    this.largeTitle = false,
  });

  final Color board;
  final Color ink;
  final double width;
  final double height;

  /// Asset printed across the whole board (e.g. petals).
  final String? pattern;

  /// Small pressed-flower style image near the head of the spine.
  final String? motif;

  /// Wide spines set the title at 17 pt instead of 15.
  final bool largeTitle;
}

@immutable
class Book {
  const Book({
    required this.id,
    required this.title,
    this.subtitle,
    this.spineText,
    required this.status,
    required this.coverShade,
    required this.spine,
    this.photoCount = 0,
    this.pageCount = 0,
    this.editedAt,
    this.printReady = 0,
    this.coverPhoto,
    this.edition,
    this.photos = const [],
    this.cover = const CoverDesign(),
    this.format = BookFormat.hardcover,
  });

  final String id;
  final String title;

  /// Printed under the title on the cover, e.g. "Lagos · 2026".
  final String? subtitle;

  /// Text printed down the spine (set in 08); null until added.
  final String? spineText;
  final BookStatus status;
  final Color coverShade;
  final SpineDesign spine;
  final int photoCount;
  final int pageCount;
  final DateTime? editedAt;

  /// 0–1 share of checks passed.
  final double printReady;

  /// Asset path of the cover photo, if any.
  final String? coverPhoto;

  /// The photo on the front of the cover: the wrap's own photo, else the
  /// book's cover photo.
  String? get frontPhoto => cover.wrapPhoto ?? coverPhoto;

  /// Printed edition number (1-based) once ordered.
  final int? edition;

  /// Picked photos in selection order.
  final List<Photo> photos;

  /// Template, shade and type chosen on 07–08.
  final CoverDesign cover;
  final BookFormat format;

  Book copyWith({
    String? title,
    String? subtitle,
    String? spineText,
    CoverDesign? cover,
    BookFormat? format,
    int? pageCount,
  }) => Book(
    id: id,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    spineText: spineText ?? this.spineText,
    status: status,
    coverShade: coverShade,
    spine: spine,
    photoCount: photoCount,
    pageCount: pageCount ?? this.pageCount,
    editedAt: editedAt,
    printReady: printReady,
    coverPhoto: coverPhoto,
    edition: edition,
    photos: photos,
    cover: cover ?? this.cover,
    format: format ?? this.format,
  );
}
