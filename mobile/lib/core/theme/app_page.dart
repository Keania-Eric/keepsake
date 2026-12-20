import 'package:material_ui/material_ui.dart';

import '../../data/models/spread.dart';
import 'app_typography.dart';

/// Printed pages in the editor (09), measured on Figma's 179×178 page of a
/// 358×178 spread (78:10615). Everything scales with the spread width.
abstract final class AppPage {
  static const size = Size(179, 178);
  static const spread = Size(358, 178);

  static const leftPaper = [
    Color(0xFFE6E1D6),
    Color(0xFFF1EDE5),
    Color(0xFFF2EEE6),
  ];
  static const leftPaperStops = [0.0, 0.12, 1.0];
  static const rightPaper = [
    Color(0xFFE2DDD2),
    Color(0xFFF2EEE6),
    Color(0xFFEEEAE1),
  ];
  static const rightPaperStops = [0.0, 0.08, 1.0];

  /// Gutter shade, 30 pt wide over the fold.
  static const gutterWidth = 30.0;
  static const gutter = [
    Color(0x003C2D1E),
    Color(0x1A3C2D1E),
    Color(0x293C2D1E),
    Color(0x003C2D1E),
  ];
  static const gutterStops = [0.0, 0.48, 0.5, 1.0];

  static const spreadShadow = [
    BoxShadow(color: Color(0x14281E14), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(
      color: Color(0x61281E14),
      offset: Offset(0, 16),
      blurRadius: 30,
      spreadRadius: -14,
    ),
  ];

  /// Spread inset from the screen edges.
  static const spreadMargin = 16.0;

  /// Thumbnail gutter (10, 10c): 12 of 172 pt, a soft fold shadow.
  static const thumbGutterFraction = 12 / 172;
  static const thumbGutter = [
    Color(0x003C2D1E),
    Color(0x243C2D1E),
    Color(0x003C2D1E),
  ];
  static const thumbRadius = 3.0;

  // Crop frame (09b, Figma 78:11020).
  static const cropInset = 2.0;
  static const cropGrid = Color(0xB3FFFFFF);
  static const cropLine = 1.0;
  static const cropSafe = Color(0xF2D65C3C);
  static const cropSafeFraction = 10 / 176;
  static const cropDash = 2.0;
  static const cropHandle = 10.0;

  /// Photo backing while it loads.
  static const photoBacking = Color(0xFFD8D2C6);

  /// Unselected slots and the other page while a slot is selected.
  static const dimOpacity = 0.55;
  static const veil = Color(0x8CF2EEE6);
  static const lift = [
    BoxShadow(
      color: Color(0x8C1C1610),
      offset: Offset(0, 10),
      blurRadius: 22,
      spreadRadius: -10,
    ),
  ];

  // Layout slots.
  static const gallery = [Rect.fromLTWH(21, 22, 137, 110)];
  static const pair = [
    Rect.fromLTWH(14, 34, 73, 96),
    Rect.fromLTWH(92, 34, 73, 96),
  ];
  static const grid = [
    Rect.fromLTWH(14, 14, 73, 72),
    Rect.fromLTWH(92, 14, 73, 72),
    Rect.fromLTWH(14, 92, 73, 72),
    Rect.fromLTWH(92, 92, 73, 72),
  ];
  static const full = [Rect.fromLTWH(0, 0, 179, 178)];

  // Caption baselines (top of the line) per layout.
  static const galleryCaptionTop = 142.0;
  static const pairCaptionTop = 143.0;
  static const gridCaptionTop = 168.0;
  static const fullCaptionTop = 148.0;
  static const captionInset = 18.0;

  /// Badge offset inside its photo.
  static const badgeInset = Offset(8, 6);

  // Title page block (top 58.9).
  static const titleBlockTop = 58.9;
  static const titleGap = 8.0;
  static const subtitleGap = 6.0;
  static const dedicationGap = 12.0;
  static const dedicationWidth = 130.0;

  // Type (page points).
  static const ink = Color(0xFF1C1C1C);
  static const muted = Color(0xFF55524C);
  static const faint = Color(0xFF6B6862);
  static const onPhoto = Color(0xFFFFFFFF);

  /// Blush mark behind the caption being edited (09c).
  static const captionMark = Color(0x8CE8BEB4);
  static const captionMarkPad = EdgeInsets.fromLTRB(3, 1, 3, 1);

  /// Caption on a page in [style] at [size] (Figma: 10/13 on Gallery).
  static TextStyle caption(CaptionStyle style, double size, Color color) =>
      switch (style) {
        CaptionStyle.serifItalic => AppTypography.instrument(
          size,
          size * 1.3,
          italic: true,
          color: color,
        ),
        CaptionStyle.cleanSans => AppTypography.dmSans(
          size * 0.9,
          size * 1.3,
          color: color,
        ),
        CaptionStyle.handwritten => AppTypography.caveat(
          size * 1.2,
          size * 1.3,
          color: color,
        ),
      };

  static double captionSize(PageLayout l) => switch (l) {
    PageLayout.pair => 9.5,
    PageLayout.grid => 7.5,
    _ => 10,
  };

  static final edition = AppTypography.dmSans(
    6.5,
    8.5,
    weight: 500,
    trackingPercent: 20,
    color: faint,
  );
  static final title = AppTypography.instrument(21, 22, color: ink);
  static final subtitle = AppTypography.dmSans(9.5, 12.4, color: muted);
  static final dedication = AppTypography.instrument(
    10.5,
    14.2,
    italic: true,
    color: muted,
  );

  /// "Handwritten" style pill label (09c): Caveat 16.2/20.4.
  static final handwrittenSample = AppTypography.caveat(16.2, 20.4, color: ink);
}
