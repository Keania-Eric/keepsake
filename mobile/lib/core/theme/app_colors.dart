import 'package:material_ui/material_ui.dart';

/// Colour tokens from Figma "Keepsake Color" (Design Guide › 01 · Foundations).
/// Field names follow the Figma variable names; see `design/tokens.md`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.inkDisabled,
    required this.textSecondary,
    required this.textMuted,
    required this.textTertiary,
    required this.textDisabled,
    required this.accent,
    required this.accentTint,
    required this.accentOnInk,
    required this.peach,
    required this.surfacePaper,
    required this.surfaceSheet,
    required this.surfaceCard,
    required this.surfaceSunken,
    required this.lineStrong,
    required this.lineDefault,
    required this.lineSubtle,
    required this.tilePlaceholder,
    required this.trackFill,
    required this.surfaceFrost,
    required this.surfaceGlass,
    required this.scrim,
    required this.dim,
    required this.systemBlue,
    required this.coverSand,
    required this.coverTerracotta,
    required this.coverEspresso,
    required this.coverSage,
    required this.coverCharcoal,
    required this.photoMount,
    required this.textFaint,
    required this.lineSoft,
    required this.photoScrim,
    required this.lineDashed,
    required this.binGlow,
    required this.notePaper,
    required this.shareTarget,
    required this.tourGlow,
    required this.tourDim,
    required this.onDark,
    required this.peekBackdrop,
    required this.whatsapp,
    required this.meterTrack,
    required this.shelfShade,
    required this.shelfShadow,
    required this.shelfFrontDeep,
    required this.shelfFront,
    required this.shelfTop,
    required this.gilt,
    required this.swatchEdge,
    required this.glyphMuted,
    required this.slotBorder,
    required this.slotFill,
    required this.pageEdgeDark,
    required this.pageEdgeLight,
    required this.coverUnstyled,
    required this.hingeLight,
    required this.hingeDark,
    required this.bookShade,
    required this.bookSheen,
    required this.pageTaupe,
    required this.pageCream,
    required this.coverInkDark,
    required this.coverInkLight,
    required this.coverInkPale,
    required this.coverInkDeep,
  });

  /// Ink: primary text, primary buttons, selected borders.
  final Color ink;

  /// Primary button fill while disabled (I2 "Send code" before 10 digits).
  final Color inkDisabled;
  final Color textSecondary;
  final Color textMuted;
  final Color textTertiary;
  final Color textDisabled;

  /// Terracotta: status labels, issues, tour labels, destructive.
  final Color accent;
  final Color accentTint;

  /// Action text on an ink surface (Undo on the toast).
  final Color accentOnInk;
  final Color peach;
  final Color surfacePaper;
  final Color surfaceSheet;
  final Color surfaceCard;
  final Color surfaceSunken;
  final Color lineStrong;
  final Color lineDefault;

  /// Ink at 14–16%: outline of pill and light buttons.
  final Color lineSubtle;
  final Color tilePlaceholder;

  /// Ink 6%: segmented control track (12, 12a).
  final Color trackFill;

  /// White 70%: light 52 pt buttons (I1 Apple / Google, I9 Sign out).
  final Color surfaceFrost;

  /// White 35%: pill button fill on paper (02 "Gift a book").
  final Color surfaceGlass;

  /// Backdrop behind sheets and modal cards.
  final Color scrim;

  /// Dim behind modal cards (02a), 62.5%.
  final Color dim;
  final Color systemBlue;
  final Color coverSand;
  final Color coverTerracotta;
  final Color coverEspresso;
  final Color coverSage;
  final Color coverCharcoal;

  /// 2 pt mount around a cover photo window.
  final Color photoMount;

  /// Footnotes ("No sign-up needed until checkout", 01).
  final Color textFaint;

  /// Row dividers and the 08 footer edge (#E2DDD4).
  final Color lineSoft;

  /// Label plate on a photo (09e On page): black 50%.
  final Color photoScrim;

  /// Dashed "+ Add 2 pages" tile outline (10).
  final Color lineDashed;

  /// Paper glow behind the drag bin (10a): FAF8F4 at 55%.
  final Color binGlow;

  /// Gift note card (12): warm white.
  final Color notePaper;

  /// Share target circles (14a).
  final Color shareTarget;

  /// Tour ring glow (T1–T3): #FFAA82 at 50%.
  final Color tourGlow;

  /// Tour spotlight dim (T1–T3): #120E0A at 62%.
  final Color tourDim;

  /// Text on the dark photo backdrop (15c).
  final Color onDark;

  /// Full-screen photo backdrop (15c): near-black 92%.
  final Color peekBackdrop;

  /// WhatsApp share target (14a).
  final Color whatsapp;

  /// Page meter track (10 footer).
  final Color meterTrack;

  /// Shade where books meet the shelf, 10% (01).
  final Color shelfShade;

  /// Cast shadow under the shelf, 18% (01).
  final Color shelfShadow;

  /// Shelf plank front, bottom of gradient (01).
  final Color shelfFrontDeep;

  /// Shelf plank front, top of gradient (01).
  final Color shelfFront;

  /// Shelf plank top face (01).
  final Color shelfTop;

  /// Gold foil rules on shelf spines (02), 80%.
  final Color gilt;

  /// Black 8%: outline of a colour swatch (08).
  final Color swatchEdge;

  /// Layout glyphs on unselected tiles (09).
  final Color glyphMuted;

  /// Dashed border of an empty photo slot (09d).
  final Color slotBorder;

  /// White 60%: empty photo slot fill (09d).
  final Color slotFill;

  /// Page block gradient, dark end.
  final Color pageEdgeDark;

  /// Page block gradient, light end.
  final Color pageEdgeLight;

  /// Cover of a draft before a style is chosen (02 draft card).
  final Color coverUnstyled;

  /// White 14%: highlight beside the hinge.
  final Color hingeLight;

  /// Black 18%: cover hinge line.
  final Color hingeDark;

  /// Black 16%: shaded edge of the book light gradient.
  final Color bookShade;

  /// White 16%: lit edge of the book light gradient.
  final Color bookSheen;

  /// Page-block edge, taupe (Rendering books).
  final Color pageTaupe;

  /// Page-block edge, cream (Rendering books).
  final Color pageCream;

  /// Dark ink for titles on light covers (Abuja Roadtrip).
  final Color coverInkDark;

  /// Cream ink for titles and rules on dark covers and spines.
  final Color coverInkLight;

  /// Title and subtitle ink on mid-tone cloth covers (05).
  final Color coverInkPale;

  /// Title and subtitle ink on light cloth covers (06 sand).
  final Color coverInkDeep;

  static const light = AppColors(
    ink: Color(0xFF1C1C1C),
    inkDisabled: Color(0xFFBDB8B0),
    textSecondary: Color(0xFF6B6862),
    textMuted: Color(0xFF55524C),
    textTertiary: Color(0xFF8C8880),
    textDisabled: Color(0xFFA9A59D),
    accent: Color(0xFFC4532F),
    accentTint: Color(0xFFF6DCD0),
    accentOnInk: Color(0xFFF2B8A2),
    peach: Color(0xFFFFB892),
    surfacePaper: Color(0xFFF2F1ED),
    surfaceSheet: Color(0xFFF6F4F0),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEEEBE5),
    lineStrong: Color(0xFFD8D2C6),
    lineDefault: Color(0x1F000000),
    lineSubtle: Color(0x241C1C1C),
    tilePlaceholder: Color(0xFFCFCAC0),
    trackFill: Color(0x0F1C1C1C),
    surfaceFrost: Color(0xB3FFFFFF),
    surfaceGlass: Color(0x59FFFFFF),
    scrim: Color(0x6114100C),
    dim: Color(0xA014100C),
    systemBlue: Color(0xFF2F7CF6),
    coverSand: Color(0xFFD9CFBD),
    coverTerracotta: Color(0xFFC2512F),
    coverEspresso: Color(0xFF4A2E22),
    coverSage: Color(0xFF8A9B78),
    coverCharcoal: Color(0xFF3A3A3A),
    photoMount: Color(0xFFE9E4D8),
    textFaint: Color(0xFFA09D95),
    lineSoft: Color(0xFFE2DDD4),
    photoScrim: Color(0x80000000),
    lineDashed: Color(0xFFC9C3B8),
    binGlow: Color(0x8CFAF8F4),
    notePaper: Color(0xFFFFFDF8),
    shareTarget: Color(0xFFECE7DF),
    tourGlow: Color(0x80FFAA82),
    tourDim: Color(0x9E120E0A),
    onDark: Color(0xFFF4F1E8),
    peekBackdrop: Color(0xEB0A0806),
    whatsapp: Color(0xFF25D366),
    meterTrack: Color(0xFFDDD8CE),
    shelfShade: Color(0x1A281E14),
    shelfShadow: Color(0x2E281E14),
    shelfFrontDeep: Color(0xFFBFAF92),
    shelfFront: Color(0xFFCDBFA5),
    shelfTop: Color(0xFFE6DCC8),
    gilt: Color(0xCCD4B46E),
    swatchEdge: Color(0x14000000),
    glyphMuted: Color(0xFFA8A29A),
    slotBorder: Color(0xFFD9A28C),
    slotFill: Color(0x99FFFFFF),
    pageEdgeDark: Color(0xFFE2DCCF),
    pageEdgeLight: Color(0xFFF6F2EA),
    coverUnstyled: Color(0xFFBDB49F),
    hingeLight: Color(0x24FFFFFF),
    hingeDark: Color(0x2E000000),
    bookShade: Color(0x29000000),
    bookSheen: Color(0x29FFFFFF),
    pageTaupe: Color(0xFFC9BFAE),
    pageCream: Color(0xFFEDE6D8),
    coverInkDark: Color(0xFF4A2E2A),
    coverInkLight: Color(0xFFE9DCC4),
    coverInkPale: Color(0xFFF4F1E8),
    coverInkDeep: Color(0xFF3B3730),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppColors(
      ink: l(ink, other.ink),
      inkDisabled: l(inkDisabled, other.inkDisabled),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      textTertiary: l(textTertiary, other.textTertiary),
      textDisabled: l(textDisabled, other.textDisabled),
      accent: l(accent, other.accent),
      accentTint: l(accentTint, other.accentTint),
      accentOnInk: l(accentOnInk, other.accentOnInk),
      peach: l(peach, other.peach),
      surfacePaper: l(surfacePaper, other.surfacePaper),
      surfaceSheet: l(surfaceSheet, other.surfaceSheet),
      surfaceCard: l(surfaceCard, other.surfaceCard),
      surfaceSunken: l(surfaceSunken, other.surfaceSunken),
      lineStrong: l(lineStrong, other.lineStrong),
      lineDefault: l(lineDefault, other.lineDefault),
      lineSubtle: l(lineSubtle, other.lineSubtle),
      tilePlaceholder: l(tilePlaceholder, other.tilePlaceholder),
      trackFill: l(trackFill, other.trackFill),
      surfaceFrost: l(surfaceFrost, other.surfaceFrost),
      surfaceGlass: l(surfaceGlass, other.surfaceGlass),
      scrim: l(scrim, other.scrim),
      dim: l(dim, other.dim),
      systemBlue: l(systemBlue, other.systemBlue),
      coverSand: l(coverSand, other.coverSand),
      coverTerracotta: l(coverTerracotta, other.coverTerracotta),
      coverEspresso: l(coverEspresso, other.coverEspresso),
      coverSage: l(coverSage, other.coverSage),
      coverCharcoal: l(coverCharcoal, other.coverCharcoal),
      photoMount: l(photoMount, other.photoMount),
      textFaint: l(textFaint, other.textFaint),
      lineSoft: l(lineSoft, other.lineSoft),
      photoScrim: l(photoScrim, other.photoScrim),
      lineDashed: l(lineDashed, other.lineDashed),
      binGlow: l(binGlow, other.binGlow),
      notePaper: l(notePaper, other.notePaper),
      shareTarget: l(shareTarget, other.shareTarget),
      tourGlow: l(tourGlow, other.tourGlow),
      tourDim: l(tourDim, other.tourDim),
      onDark: l(onDark, other.onDark),
      peekBackdrop: l(peekBackdrop, other.peekBackdrop),
      whatsapp: l(whatsapp, other.whatsapp),
      meterTrack: l(meterTrack, other.meterTrack),
      shelfShade: l(shelfShade, other.shelfShade),
      shelfShadow: l(shelfShadow, other.shelfShadow),
      shelfFrontDeep: l(shelfFrontDeep, other.shelfFrontDeep),
      shelfFront: l(shelfFront, other.shelfFront),
      shelfTop: l(shelfTop, other.shelfTop),
      gilt: l(gilt, other.gilt),
      swatchEdge: l(swatchEdge, other.swatchEdge),
      glyphMuted: l(glyphMuted, other.glyphMuted),
      slotBorder: l(slotBorder, other.slotBorder),
      slotFill: l(slotFill, other.slotFill),
      pageEdgeDark: l(pageEdgeDark, other.pageEdgeDark),
      pageEdgeLight: l(pageEdgeLight, other.pageEdgeLight),
      coverUnstyled: l(coverUnstyled, other.coverUnstyled),
      hingeLight: l(hingeLight, other.hingeLight),
      hingeDark: l(hingeDark, other.hingeDark),
      bookShade: l(bookShade, other.bookShade),
      bookSheen: l(bookSheen, other.bookSheen),
      pageTaupe: l(pageTaupe, other.pageTaupe),
      pageCream: l(pageCream, other.pageCream),
      coverInkDark: l(coverInkDark, other.coverInkDark),
      coverInkLight: l(coverInkLight, other.coverInkLight),
      coverInkPale: l(coverInkPale, other.coverInkPale),
      coverInkDeep: l(coverInkDeep, other.coverInkDeep),
    );
  }
}
