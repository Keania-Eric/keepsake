import 'package:material_ui/material_ui.dart';

import '../../data/models/cover_design.dart';
import 'app_typography.dart';

/// Cover templates (07) and format render (08), measured on the 210×262
/// front cover of Figma 78:9952 / 78:10179 / 78:10371. Faces at other sizes
/// scale from this one.
abstract final class AppCover {
  static const faceSize = Size(210, 262);

  /// Back board and page block peek out by these offsets.
  static const backOffset = 5.0;
  static const pagesOffset = 2.5;
  static const backRadius = 3.0;
  static const pagesRadius = 2.0;
  static const hingeRadius = 2.0;
  static const edgeRadius = 4.0;

  /// Neighbour covers in the carousel: 70% size, 92% opacity.
  static const neighbourScale = 0.703;
  static const neighbourOpacity = 0.92;

  // Cloth shades (08 swatches).
  static const shades = {
    CoverShade.sand: Color(0xFFD9CFBD),
    CoverShade.terracotta: Color(0xFFC2512F),
    CoverShade.espresso: Color(0xFF4A2E22),
    CoverShade.sage: Color(0xFF8A9B78),
    CoverShade.charcoal: Color(0xFF3A3A3A),
  };

  /// Back boards of printed templates.
  static const printedBoard = Color(0xFFC9BBA8);
  static const bloomBoard = Color(0xFF66734F);
  static const bloomFill = Color(0xFF8C9C78);
  static const photoBoard = Color(0xFF5A4A3A);

  /// Linen back board: the shade darkened.
  static const linenBackDarken = 0.38;
  static const darken = Color(0xFF000000);
  static const linenTextureOpacity = 0.45;

  // Ink.
  static const linenInk = Color(0xFFE9DCC4);
  static const linenMetaAlpha = 0.7;
  static const plateInk = Color(0xFF2E2420);
  static const plateMeta = Color(0xFF6B6862);
  static const bloomInk = Color(0xFFF1ECDF);
  static const bloomMetaAlpha = 0.75;
  static const photoInk = Color(0xFFF4F1E8);
  static const photoMetaAlpha = 0.8;
  static const aboveInk = Color(0xFF2E2A24);
  static const plate = Color(0xE6FFFFFF);

  /// Full-photo scrim, bottom 122 pt: clear to 45% black.
  static const scrim = [Color(0x00000000), Color(0x73000000)];
  static const scrimHeight = 122.0;

  /// Above-title cover paper and photo mat.
  static const aboveFill = [Color(0xFFF3EFE6), Color(0xFFE6E0D3)];
  static const aboveMatShadow = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 1), blurRadius: 3),
  ];

  // Layout, in face points.
  static const linenTitleTop = 97.4;
  static const linenMetaTop = 133.5;
  static const plateRect = Rect.fromLTWH(35, 95, 140, 72);
  static const plateTitleTop = 16.0;
  static const plateMetaTop = 47.0;
  static const bloomTitleTop = 196.0;
  static const bloomMetaTop = 227.0;
  static const photoTextLeft = 24.1;
  static const photoTitleTop = 195.9;
  static const photoMetaTop = 234.4;
  static const aboveMatRect = Rect.fromLTWH(52, 58, 118, 88);
  static const aboveMatInset = 3.0;
  static const aboveTitleTop = 159.8;
  static const aboveMetaTop = 195.3;

  // 08 format render (Figma 78:10507–10516), in render points.
  static const renderCover = Size(152, 172);
  static const renderSpine = Size(24, 168);
  static const renderSpineTop = 2.0;
  static const renderPagesOffset = Offset(4, 6);
  static const renderHinge = 2.0;
  static const renderHingeLeft = 4.0;
  static const renderTitleTop = 50.0;
  static const renderMetaTop = 104.0;
  static const renderCoverRadius = BorderRadius.horizontal(
    left: Radius.circular(2),
    right: Radius.circular(5),
  );
  static const renderSpineRadius = BorderRadius.horizontal(
    left: Radius.circular(3),
  );
  static const renderPages = [Color(0xFFE4DDCF), Color(0xFFF4F0E8)];
  static const renderPagesShadow = [
    BoxShadow(
      color: Color(0x73281E14),
      offset: Offset(0, 18),
      blurRadius: 30,
      spreadRadius: -12,
    ),
  ];
  static const renderCoverShadow = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 2), blurRadius: 4),
  ];
  static const renderSpineShade = [
    BoxShadow(color: Color(0x40000000), offset: Offset(-3, 0), blurRadius: 6),
  ];
  static const renderGloss = [
    Color(0x24FFFFFF),
    Color(0x00FFFFFF),
    Color(0x00000000),
    Color(0x1F000000),
  ];
  static const renderGlossStops = [0.0, 0.45, 0.45, 1.0];
  static const renderHingeShade = Color(0x24000000);
  static const renderInk = Color(0xFFF0E4D2);
  static const renderMetaAlpha = 0.75;
  static const renderTitleType = (20.0, 22.0);
  static const renderMetaType = (6.5, 8.5);
  static const renderSpineType = (8.5, 11.0);

  // Type: title families for each 08 type choice.
  static TextStyle title(CoverType type, double size, double line, Color c) =>
      switch (type) {
        CoverType.editorial => AppTypography.instrument(
          size,
          line,
          trackingPercent: -1.5,
          color: c,
        ),
        CoverType.classic => AppTypography.classic(size, line, color: c),
        CoverType.quiet => AppTypography.dmSans(
          size,
          line,
          weight: 300,
          trackingPercent: 2,
          color: c,
        ),
      };

  static TextStyle meta(
    double size,
    double line,
    Color c, {
    double weight = 500,
  }) => AppTypography.dmSans(
    size,
    line,
    weight: weight,
    trackingPercent: 22,
    color: c,
  );

  static const linenTitleType = (23.0, 24.1);
  static const linenMetaType = (8.28, 10.8);
  static const plateTitleType = (20.0, 21.0);
  static const plateMetaType = (7.2, 9.4);
  static const bloomTitleType = (20.0, 21.0);
  static const bloomMetaType = (7.2, 9.2);
  static const photoTitleType = (25.0, 26.2);
  static const photoMetaType = (9.0, 11.7);
  static const aboveTitleType = (23.0, 24.1);
  static const aboveMetaType = (8.28, 10.8);

  /// Lifted corner on the closed book (11): the board colour, its flap
  /// lightened this much toward white.
  /// Figma 11 fold: the cloth darkened (#7E8C6E → #6E7F60) under a
  /// lighter turn (#8B9B79).
  static const curlDarken = 0.12;
  static const curlLighten = 0.1;
  static const curlShadow = Color(0x1F000000);

  /// Figma 11 fold shadow: (-2.3, -2.3), blur 6.8.
  static const curlShadowOffset = Offset(-2.3, -2.3);
  static const curlShadowBlur = 6.8;

  /// Mini shelf on Order placed (14): earlier editions' spines as
  /// (colour, width, height), then the new one.
  static const miniShelf = [
    (Color(0xFF4A3428), 14.0, 60.0),
    (Color(0xFFD8CCB4), 12.0, 52.0),
    (Color(0xFF8C9C78), 16.0, 64.0),
    (Color(0xFF3A3A3A), 11.0, 50.0),
  ];
  static const miniShelfNew = Size(15, 66);

  /// Sign-up shelf (I1, I7): spines as (colour, left, width, height) on a
  /// 120×2 ink plank; the last one casts a shadow.
  static const signUpShelf = [
    (Color(0xFF4A3428), 27.0, 12.0, 46.0),
    (Color(0xFFD9C4A8), 41.0, 10.0, 40.0),
    (Color(0xFF7E8C6E), 55.0, 13.0, 50.0),
    (Color(0xFF8E9A79), 71.0, 9.0, 38.0),
    (Color(0xFFB65A3C), 83.0, 11.0, 44.0),
  ];
  static const signUpPlank = Size(120, 2);
  static const signUpSpineRadius = 1.5;

  /// Edition seal (14): paper disc, terracotta ring, tilted −8°.
  static const sealPaper = Color(0xFFFBF7F0);
  static const sealInk = Color(0xFFC2552F);
  static const sealTilt = -0.1396;
  static const sealInner = 93.0;
  static const sealRing = 2.0;
  static const sealInnerAlpha = 0.6;
  static final sealEyebrow = AppTypography.dmSans(
    7,
    9.8,
    weight: 500,
    trackingPercent: 20,
    color: sealInk,
  );
  static final sealNumber = AppTypography.instrument(
    22,
    23.1,
    trackingPercent: -1.5,
    color: sealInk,
  );
  static final sealMark = AppTypography.dmSans(
    6,
    8.4,
    weight: 500,
    trackingPercent: 20,
    color: sealInk,
  );
  static const sealShadow = [
    BoxShadow(color: Color(0x1F281E14), offset: Offset(0, 4), blurRadius: 10),
  ];
}
