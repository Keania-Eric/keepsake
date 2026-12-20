import 'package:flutter/foundation.dart';

/// Cover templates on 07, in carousel order.
enum CoverTemplate {
  linen('Linen'),
  petal('Petal'),
  boldShapes('Bold shapes'),
  pressedBloom('Pressed bloom'),
  photoWrap('Photo wrap');

  const CoverTemplate(this.label);

  final String label;
}

/// How the photo sits on a Photo wrap cover (07b / 07c).
enum PhotoWrapMode { fullPhoto, aboveTitle }

/// Cloth shades on 08, in swatch order.
enum CoverShade {
  sand('Sand'),
  terracotta('Terracotta'),
  espresso('Espresso'),
  sage('Sage'),
  charcoal('Charcoal');

  const CoverShade(this.label);

  final String label;
}

/// Title typefaces on 08.
enum CoverType {
  editorial('Editorial'),
  classic('Classic'),
  quiet('Quiet');

  const CoverType(this.label);

  final String label;
}

/// Everything that decides how a cover looks.
@immutable
class CoverDesign {
  const CoverDesign({
    this.template = CoverTemplate.linen,
    this.wrapMode = PhotoWrapMode.fullPhoto,
    this.shade = CoverShade.espresso,
    this.type = CoverType.editorial,
    this.wrapPhoto,
  });

  final CoverTemplate template;
  final PhotoWrapMode wrapMode;

  /// Cloth colour: the Linen cover itself, and the boards of printed styles.
  final CoverShade shade;
  final CoverType type;

  /// Asset path of the Photo wrap shot; falls back to the book's cover photo.
  final String? wrapPhoto;

  CoverDesign copyWith({
    CoverTemplate? template,
    PhotoWrapMode? wrapMode,
    CoverShade? shade,
    CoverType? type,
    String? wrapPhoto,
  }) => CoverDesign(
    template: template ?? this.template,
    wrapMode: wrapMode ?? this.wrapMode,
    shade: shade ?? this.shade,
    type: type ?? this.type,
    wrapPhoto: wrapPhoto ?? this.wrapPhoto,
  );

  @override
  bool operator ==(Object other) =>
      other is CoverDesign &&
      other.template == template &&
      other.wrapMode == wrapMode &&
      other.shade == shade &&
      other.type == type &&
      other.wrapPhoto == wrapPhoto;

  @override
  int get hashCode => Object.hash(template, wrapMode, shade, type, wrapPhoto);
}
