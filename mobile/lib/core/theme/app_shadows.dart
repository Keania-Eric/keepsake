import 'package:material_ui/material_ui.dart';

/// Elevation tokens: Figma `elev/*` plus component shadows measured in the
/// screens. Shadow tint is rgb(40,30,20) unless noted.
abstract final class AppShadows {
  static const _tint = Color(0xFF281E14);

  /// elev/hairline: pills, small cards.
  static const hairline = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// elev/card: raised cards, tip card.
  static final card = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.18),
      offset: const Offset(0, 2),
      blurRadius: 3,
    ),
    BoxShadow(
      color: _tint.withValues(alpha: 0.12),
      offset: const Offset(0, 6),
      blurRadius: 12,
    ),
  ];

  /// elev/book: books and covers.
  static final book = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.16),
      offset: const Offset(0, 2),
      blurRadius: 3,
    ),
    BoxShadow(
      color: _tint.withValues(alpha: 0.13),
      offset: const Offset(0, 12),
      blurRadius: 22,
    ),
    BoxShadow(
      color: _tint.withValues(alpha: 0.08),
      offset: const Offset(0, 26),
      blurRadius: 44,
    ),
  ];

  /// elev/print: spines, mounted prints.
  static final print = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.35),
      offset: const Offset(0, 6),
      blurRadius: 14,
      spreadRadius: -8,
    ),
  ];

  /// Active tab pill (09).
  static const tabThumb = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 10),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// Segmented thumb (12) and switch knob.
  static const segmentThumb = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
  ];
  static const switchKnob = [
    BoxShadow(color: Color(0x33000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  /// Bottom sheet (06a, 11a).
  static const sheet = [
    BoxShadow(color: Color(0x26000000), offset: Offset(0, -10), blurRadius: 30),
  ];

  /// Undo toast (10d, 10e).
  static const toast = [
    BoxShadow(color: Color(0x2E000000), offset: Offset(0, 8), blurRadius: 24),
  ];

  /// Spine on a shelf (Welcome, Home).
  static final spine = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.22),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// Back board of a small book (Home draft card).
  static final bookBack = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.16),
      offset: const Offset(0, 3),
      blurRadius: 6,
    ),
  ];

  /// Bin while a spread is dragged (10a).
  static final binIdle = [
    BoxShadow(
      color: _tint.withValues(alpha: 0.40),
      offset: const Offset(0, 8),
      blurRadius: 22,
      spreadRadius: -8,
    ),
  ];

  /// Terracotta glow under the active bin (10b) and the slot "+" (09d).
  static List<BoxShadow> accentGlow(
    Color accent, {
    double alpha = 0.65,
    double y = 10,
    double blur = 26,
  }) => [
    BoxShadow(
      color: accent.withValues(alpha: alpha),
      offset: Offset(0, y),
      blurRadius: blur,
      spreadRadius: -8,
    ),
  ];

  /// Centred dialog cards (tour prompt and end card, 02a / T4).
  static const dialog = [
    BoxShadow(
      color: Color(0x73000000),
      offset: Offset(0, 20),
      blurRadius: 50,
      spreadRadius: -14,
    ),
  ];

  /// Floating tour tip card (T1–T3), tint rgb(20,12,6).
  static const tip = [
    BoxShadow(color: Color(0x1F140C06), offset: Offset(0, 2), blurRadius: 8),
    BoxShadow(
      color: Color(0x8C140C06),
      offset: Offset(0, 22),
      blurRadius: 48,
      spreadRadius: -18,
    ),
  ];

  /// Terracotta "+" on an empty photo slot (Photo slot=Empty).
  static List<BoxShadow> slotPlus(Color accent) =>
      accentGlow(accent, alpha: 0.6, y: 4, blur: 10);

  /// Shelf spines (02): soft cast to the right.
  static const shelfSpine = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(2, 0), blurRadius: 3),
  ];

  /// Spread thumbnail in the chapter strip (06).
  static const stripSpread = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 6),
  ];

  /// Zoom slider thumb (09b): hairline ring plus a soft drop.
  static const sliderThumb = [
    BoxShadow(color: Color(0x1A000000), spreadRadius: 0.5),
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 1), blurRadius: 4),
  ];

  /// Spread thumbnail in All pages (10).
  static const spreadThumb = [
    BoxShadow(
      color: Color(0x59281E14),
      offset: Offset(0, 6),
      blurRadius: 14,
      spreadRadius: -8,
    ),
  ];

  /// Small spread thumbnail in the remove sheet (10c).
  static const spreadThumbSmall = [
    BoxShadow(
      color: Color(0x80281E14),
      offset: Offset(0, 4),
      blurRadius: 10,
      spreadRadius: -6,
    ),
  ];

  /// Gift note card lying on the page (12).
  static const giftNote = [
    BoxShadow(
      color: Color(0x40281E14),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -8,
    ),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 1), blurRadius: 2),
  ];
}
