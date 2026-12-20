import 'package:material_ui/material_ui.dart';

import 'app_typography.dart';

/// Values for drawing a physical book (04 BookAssembly): paper, mounts,
/// prints and the turning leaf. Object rendering, not UI chrome.
abstract final class AppBook {
  // Boards and paper.
  static const board = Color(0xFF8E9C82);
  static const stage = Color(0xFFF1EFEA);
  static const page = Color(0xFFFBF8F2);
  static const edgeLight = Color(0xFFF3EEE4);
  static const edgeDark = Color(0xFFE2D9C9);
  static const textureOpacity = 0.35;

  // Mounts and prints.
  static const mount = Color(0x73E2D8C6);
  static const mountHighlight = Color(0xB3FFFFFF);
  static const mountShade = Color(0x29463219);
  static const mat = Color(0xFFFFFDF9);
  static const cornerTop = Color(0xFF4A3B2E);
  static const cornerBottom = Color(0xFF2B211A);
  static const gloss = Color(0x29FFFFFF);
  static const captionInk = Color(0xFF6B665F);

  // Shading.
  static const clear = Color(0x00000000);
  static const groundTint = Color(0x1A2B1E10);
  static const groundBlurSigma = 8.0;
  static const groundRadius = 40.0;
  static const spineShade = Color(0x38000000);
  static const gutterSpine = Color(0x29000000);
  static const gutterEdge = Color(0x0A000000);
  static const photoEdge = Color(0x2E000000);
  static const glossClear = Color(0x00FFFFFF);
  static const leafShadeStrong = Color(0x8C1E140A);
  static const leafShadeSoft = Color(0x261E140A);
  static const leafShadeMid = Color(0x591E140A);
  static const leafShadeOpacity = 0.42;
  static const sheen = Color(0x59FFFFFF);
  static const castShade = Color(0xE6281C0E);
  static const castShadeClear = Color(0x00281C0E);
  static const castOpacity = 0.23;
  static const perspective = 0.0005;

  // Geometry (pt), measured on 04.
  static const boardSize = Size(318, 218);
  static const boardRadius = 3.0;
  static const pageRadius = 1.0;
  static const pagesOffset = Offset(7, 1);
  static const groundShadowLeft = 17.0;
  static const pageSize = Size(152, 200);
  static const pageTop = 1.0;
  static const edgeStep = Offset(0.55, 1.1);
  static const maxEdges = 8;
  static const gutter = 16.0;
  static const windowInset = Offset(14, 18);
  static const portraitWindow = Size(124, 128);
  static const landscapeWindow = Size(124, 78);
  static const windowGap = 8.0;
  static const matInset = 5.0;
  static const corner = 11.0;
  static const cornerOut = 3.0;
  static const captionTop = 154.0;
  static const groundShadow = Size(284, groundShadowHeight);
  static const groundShadowHeight = 18.0;
  static const groundShadowTop = 200.0;

  /// Chapter caption under a print: Instrument Serif italic 11/14.3.
  static final caption = AppTypography.instrument(
    11,
    14.3,
    italic: true,
    color: captionInk,
  );

  // Effects.
  static const boardShadow = [
    BoxShadow(color: Color(0x2E2B1E10), offset: Offset(0, 4), blurRadius: 10),
  ];
  // Negative spread keeps the shadow under the stack, off the side cover.
  static const edgeShadow = [
    BoxShadow(
      color: Color(0x2E2B1E10),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];
  static const printShadow = [
    BoxShadow(
      color: Color(0x332B1E10),
      offset: Offset(0, 3),
      blurRadius: 7,
      spreadRadius: -1,
    ),
    BoxShadow(color: Color(0x4D2B1E10), offset: Offset(0, 0.5), blurRadius: 1),
  ];
  static const cornerShadow = [
    BoxShadow(color: Color(0x4D000000), offset: Offset(0, 0.5), blurRadius: 1),
  ];

  /// Light across a front cover (05, Figma 78:9538), left to right: a
  /// faint hinge band in the first 9%, then sheen and edge shade.
  static const coverLight = [
    Color(0x38000000),
    Color(0x2E636363),
    Color(0x29A7A7A7),
    Color(0x24FFFFFF),
    Color(0x1F959595),
    Color(0x1A000000),
    Color(0x12494949),
    Color(0x0D8B8B8B),
    Color(0x0AFFFFFF),
    Color(0x1AFFFFFF),
    Color(0x178E8E8E),
    Color(0x14000000),
  ];
  static const coverLightStops = [
    0.0, 0.01, 0.02, 0.03, 0.04, 0.05, 0.07, 0.08, 0.09, 0.45, 0.73, 1.0, //
  ];
}
