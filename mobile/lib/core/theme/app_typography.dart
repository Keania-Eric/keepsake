import 'package:material_ui/material_ui.dart';

/// Text styles from Design Guide › 01 · Foundations › Type (see `design/tokens.md`).
///
/// DM Sans is a variable font: weight and optical size are set through
/// [FontVariation], because `fontWeight` alone does not move the axis.
/// Optical size follows the font size, as browsers and Figma do ("auto").
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.displayXl,
    required this.displayL,
    required this.title,
    required this.titleS,
    required this.wordmark,
    required this.figure,
    required this.titleM,
    required this.displayS,
    required this.displayM,
    required this.captionSerif,
    required this.button,
    required this.buttonS,
    required this.bodyL,
    required this.navTitle,
    required this.body,
    required this.bodyM,
    required this.control,
    required this.bodyS,
    required this.bodySMedium,
    required this.label,
    required this.caption,
    required this.eyebrow,
    required this.input,
    required this.fieldLabel,
    required this.initials,
    required this.micro,
    required this.titleXs,
    required this.bookMark,
    required this.bookSpineSmall,
    required this.bookSpine,
    required this.bookSpineLarge,
    required this.titleInput,
    required this.counter,
    required this.chip,
    required this.captionInput,
    required this.rowValue,
    required this.bodyXs,
    required this.priceL,
    required this.labelLoose,
    required this.displayXs,
    required this.coverMeta,
    required this.titleL,
    required this.footnote,
    required this.codeDigit,
    required this.bodyRelaxed,
    required this.signUpTitle,
    required this.peekTitle,
    required this.helpTitle,
    required this.timelineBody,
    required this.displayPlaced,
    required this.displayAmountS,
    required this.displayAmount,
    required this.giftNote,
    required this.tag,
    required this.brandMark,
    required this.sheetTitle,
    required this.bodyLoose,
    required this.displayPeek,
    required this.displayCount,
  });

  final TextStyle displayXl;
  final TextStyle displayL;
  final TextStyle title;
  final TextStyle titleS;

  /// "KEEPSAKE" letterspaced wordmark (01): 500 11/15.4, +22%.
  final TextStyle wordmark;

  /// Numbers and prices (score ring, ₦ price): 21/27.3, no tracking.
  final TextStyle figure;

  /// Section titles ("Your shelf"): 22/23.1.
  final TextStyle titleM;

  /// "Keepsake" header wordmark (02, I8, I9): 28/29.4.
  final TextStyle displayS;

  /// Greeting on Home ("Good morning."): 34/35.7.
  final TextStyle displayM;
  final TextStyle captionSerif;

  /// Corrected from the handoff (600 16.5): every live button is 500 16.
  final TextStyle button;

  /// 52 pt buttons (sign-up sheets): 500 15.5/20.
  final TextStyle buttonS;
  final TextStyle bodyL;

  /// Tabs and editor headers (Nav title in Figma).
  final TextStyle navTitle;
  final TextStyle body;

  /// Sheet body copy and toast text (14 pt in the screens).
  final TextStyle bodyM;

  /// Segmented control labels (14.5 pt in 12/12a).
  final TextStyle control;
  final TextStyle bodyS;

  /// Nav bar titles and pill buttons (500 13.5 in 02, 06, 15).
  final TextStyle bodySMedium;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle eyebrow;

  /// Entered values in fields (13 card number, I2 phone): 15.5/22.
  final TextStyle input;

  /// Field and section labels (08 "Cover shade", "Type"): 13/17.
  final TextStyle fieldLabel;

  /// Avatar initials (I8): 500 13/17, +2%.
  final TextStyle initials;

  /// Badges on photos (09 "May print soft"): 10.5/14.
  final TextStyle micro;

  /// Chapter names (04 building, 06): Instrument Serif 19/20.
  final TextStyle titleXs;

  /// The "K" Keepsake mark on spines.
  final TextStyle bookMark;

  /// Spine title on small spines (01 Welcome).
  final TextStyle bookSpineSmall;

  /// Spine title on the shelf (02).
  final TextStyle bookSpine;

  /// Title on wide shelf spines (02 "Bestie’s 21st"): 17/17.9.
  final TextStyle bookSpineLarge;

  /// Book title being typed (05): Instrument Serif 27/35.1.
  final TextStyle titleInput;

  /// Character counter beside a field (05 "14/30"): 11/14.3.
  final TextStyle counter;

  /// Choice pills and idea chips (09c): 13.5/17.6.
  final TextStyle chip;

  /// Caption field and row (09): Instrument Serif italic 19/24.7.
  final TextStyle captionInput;

  /// Editable row value (08): 16/20.8.
  final TextStyle rowValue;

  /// Footer meta (08 "32 pages · ships in 5–7 days"): 12/15.6.
  final TextStyle bodyXs;

  /// Footer price (08): Instrument Serif 23/29.9.
  final TextStyle priceL;

  /// Centred blurbs (07 template copy): 12.5/18.1.
  final TextStyle labelLoose;

  /// Template name (07): Instrument Serif 26/27.3.
  final TextStyle displayXs;

  /// Place and year under a cover title (05 "LAGOS · 2026"): 500 6/8.4,
  /// tracking 25%, set in capitals.
  final TextStyle coverMeta;

  /// Remove sheet title (10c): Instrument Serif 24/26.4.
  final TextStyle titleL;

  /// Fine print under the sign-up options (I1): DM Sans 11.5/16.7.
  final TextStyle footnote;

  /// Code boxes (I4): DM Sans 24/31.2.
  final TextStyle codeDigit;

  /// Sign-up sheet copy (I1–I7): DM Sans 14/21.
  final TextStyle bodyRelaxed;

  /// Sign-up sheet titles (I1–I7): Instrument Serif 31/32.5, −1%.
  final TextStyle signUpTitle;

  /// Photo viewer caption title (15c): Instrument Serif 22/28.6.
  final TextStyle peekTitle;

  /// Help sheet title (15b): Instrument Serif 26/33.8.
  final TextStyle helpTitle;

  /// Tracker step body (15): DM Sans 14.5/21.
  final TextStyle timelineBody;

  /// Order placed headline (14): Instrument Serif 37/38.8, −1.5%.
  final TextStyle displayPlaced;

  /// USD total in the abroad sheet (13a): Instrument Serif 40/52.
  final TextStyle displayAmountS;

  /// Order total (13): Instrument Serif 44/44, −2%.
  final TextStyle displayAmount;

  /// Gift note (12): Instrument Serif italic 16.5/22.3.
  final TextStyle giftNote;

  /// Small capital tag (11b "SNEAK PEEK"): DM Sans 600 11/14.3, 9%.
  final TextStyle tag;

  /// "Keepsake" in the sneak-peek header (11b): Instrument Serif 20/26.
  final TextStyle brandMark;

  /// Leave sheet title (11a): Instrument Serif 28/36.4.
  final TextStyle sheetTitle;

  /// Sneak-peek blurb (11b): DM Sans 14.5/21.8.
  final TextStyle bodyLoose;

  /// Book name on the sneak peek (11b): Instrument Serif 32/33.6.
  final TextStyle displayPeek;

  /// Page count headline (10 "32 pages"): Instrument Serif 31/40.3.
  final TextStyle displayCount;

  static const _serif = 'Instrument Serif';
  static const _sans = 'DM Sans';

  // Glyphs the brand fonts lack (₦, ″), bundled so goldens and offline match.
  static const _sansFallback = ['Noto Sans'];
  static const _serifFallback = ['Noto Serif'];

  /// DM Sans at Figma size/line height; weight via the variable axis.
  static TextStyle dmSans(
    double size,
    double lineHeight, {
    double weight = 400,
    double trackingPercent = 0,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: _sans,
      fontFamilyFallback: _sansFallback,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: FontWeight.values.firstWhere(
        (w) => w.value == weight,
        orElse: () => FontWeight.normal,
      ),
      fontVariations: [
        FontVariation.weight(weight),
        FontVariation.opticalSize(size.clamp(9, 40).toDouble()),
      ],
      letterSpacing: size * trackingPercent / 100,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Instrument Serif at Figma size/line height.
  static TextStyle instrument(
    double size,
    double lineHeight, {
    double trackingPercent = 0,
    bool italic = false,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: _serif,
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      height: lineHeight / size,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: size * trackingPercent / 100,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Liberation Serif (metric twin of Times New Roman): the Classic cover
  /// type on 08.
  static TextStyle classic(
    double size,
    double lineHeight, {
    required Color color,
  }) {
    return TextStyle(
      fontFamily: 'Liberation Serif',
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      height: lineHeight / size,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Caveat (Handwritten captions, 09c).
  static TextStyle caveat(
    double size,
    double lineHeight, {
    required Color color,
  }) {
    return TextStyle(
      fontFamily: 'Caveat',
      fontSize: size,
      height: lineHeight / size,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Builds every style in [ink]; screens recolour with `copyWith`.
  factory AppTypography.withColor(Color ink) {
    return AppTypography(
      displayXl: instrument(41, 41.8, trackingPercent: -1.5, color: ink),
      displayL: instrument(30, 31.5, trackingPercent: -1.5, color: ink),
      title: instrument(23, 28, trackingPercent: -1.5, color: ink),
      titleS: instrument(21, 22, trackingPercent: -1.5, color: ink),
      wordmark: dmSans(11, 15.4, weight: 500, trackingPercent: 22, color: ink),
      figure: instrument(21, 27.3, color: ink),
      titleM: instrument(22, 23.1, trackingPercent: -1.5, color: ink),
      displayS: instrument(28, 29.4, trackingPercent: -1.5, color: ink),
      displayM: instrument(34, 35.7, trackingPercent: -1.5, color: ink),
      captionSerif: instrument(17, 22, italic: true, color: ink),
      button: dmSans(16, 20, weight: 500, color: ink),
      buttonS: dmSans(15.5, 20, weight: 500, color: ink),
      bodyL: dmSans(16, 22, color: ink),
      navTitle: dmSans(15, 20, weight: 500, color: ink),
      body: dmSans(15, 22, color: ink),
      bodyM: dmSans(14, 19, color: ink),
      control: dmSans(14.5, 19, color: ink),
      bodyS: dmSans(13.5, 19, color: ink),
      bodySMedium: dmSans(13.5, 19, weight: 500, color: ink),
      label: dmSans(12.5, 17, color: ink),
      caption: dmSans(11.5, 16, color: ink),
      eyebrow: dmSans(11, 14, weight: 500, trackingPercent: 12, color: ink),
      input: dmSans(15.5, 22, color: ink),
      fieldLabel: dmSans(13, 17, color: ink),
      initials: dmSans(13, 17, weight: 500, trackingPercent: 2, color: ink),
      micro: dmSans(10.5, 14, color: ink),
      titleXs: instrument(19, 20, trackingPercent: -1.5, color: ink),
      bookMark: instrument(10, 10, color: ink),
      bookSpineSmall: instrument(12.5, 12.5, color: ink),
      bookSpine: instrument(15, 16, trackingPercent: -1.5, color: ink),
      bookSpineLarge: instrument(17, 17.9, trackingPercent: -1.5, color: ink),
      titleInput: instrument(27, 35.1, trackingPercent: -1.5, color: ink),
      counter: dmSans(11, 14.3, color: ink),
      chip: dmSans(13.5, 17.6, color: ink),
      captionInput: instrument(19, 24.7, italic: true, color: ink),
      rowValue: dmSans(16, 20.8, color: ink),
      bodyXs: dmSans(12, 15.6, color: ink),
      priceL: instrument(23, 29.9, color: ink),
      labelLoose: dmSans(12.5, 18.1, color: ink),
      displayXs: instrument(26, 27.3, trackingPercent: -1.5, color: ink),
      coverMeta: dmSans(6, 8.4, weight: 500, trackingPercent: 25, color: ink),
      titleL: instrument(24, 26.4, color: ink),
      footnote: dmSans(11.5, 16.7, color: ink),
      codeDigit: dmSans(24, 31.2, color: ink),
      bodyRelaxed: dmSans(14, 21, color: ink),
      signUpTitle: instrument(31, 32.5, trackingPercent: -1, color: ink),
      peekTitle: instrument(22, 28.6, color: ink),
      helpTitle: instrument(26, 33.8, color: ink),
      timelineBody: dmSans(14.5, 21, color: ink),
      displayPlaced: instrument(37, 38.8, trackingPercent: -1.5, color: ink),
      displayAmountS: instrument(40, 52, color: ink),
      displayAmount: instrument(44, 44, trackingPercent: -2, color: ink),
      giftNote: instrument(16.5, 22.3, italic: true, color: ink),
      tag: dmSans(11, 14.3, weight: 600, trackingPercent: 9, color: ink),
      brandMark: instrument(20, 26, color: ink),
      sheetTitle: instrument(28, 36.4, color: ink),
      bodyLoose: dmSans(14.5, 21.8, color: ink),
      displayPeek: instrument(32, 33.6, color: ink),
      displayCount: instrument(31, 40.3, trackingPercent: -1.5, color: ink),
    );
  }

  /// Same style at another DM Sans weight, keeping the variable axis in sync.
  static TextStyle weight(TextStyle style, double weight) {
    final size = style.fontSize ?? 14;
    return style.copyWith(
      fontWeight: FontWeight.values.firstWhere(
        (w) => w.value == weight,
        orElse: () => FontWeight.normal,
      ),
      fontVariations: [
        FontVariation.weight(weight),
        FontVariation.opticalSize(size.clamp(9, 40).toDouble()),
      ],
    );
  }

  @override
  AppTypography copyWith() => this;

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t) ?? a;
    return AppTypography(
      displayXl: l(displayXl, other.displayXl),
      displayL: l(displayL, other.displayL),
      title: l(title, other.title),
      titleS: l(titleS, other.titleS),
      wordmark: l(wordmark, other.wordmark),
      figure: l(figure, other.figure),
      titleM: l(titleM, other.titleM),
      displayS: l(displayS, other.displayS),
      displayM: l(displayM, other.displayM),
      captionSerif: l(captionSerif, other.captionSerif),
      button: l(button, other.button),
      buttonS: l(buttonS, other.buttonS),
      bodyL: l(bodyL, other.bodyL),
      navTitle: l(navTitle, other.navTitle),
      body: l(body, other.body),
      bodyM: l(bodyM, other.bodyM),
      control: l(control, other.control),
      bodyS: l(bodyS, other.bodyS),
      bodySMedium: l(bodySMedium, other.bodySMedium),
      label: l(label, other.label),
      caption: l(caption, other.caption),
      eyebrow: l(eyebrow, other.eyebrow),
      input: l(input, other.input),
      fieldLabel: l(fieldLabel, other.fieldLabel),
      initials: l(initials, other.initials),
      micro: l(micro, other.micro),
      titleXs: l(titleXs, other.titleXs),
      bookMark: l(bookMark, other.bookMark),
      bookSpineSmall: l(bookSpineSmall, other.bookSpineSmall),
      bookSpine: l(bookSpine, other.bookSpine),
      bookSpineLarge: l(bookSpineLarge, other.bookSpineLarge),
      titleInput: l(titleInput, other.titleInput),
      counter: l(counter, other.counter),
      chip: l(chip, other.chip),
      captionInput: l(captionInput, other.captionInput),
      rowValue: l(rowValue, other.rowValue),
      bodyXs: l(bodyXs, other.bodyXs),
      priceL: l(priceL, other.priceL),
      labelLoose: l(labelLoose, other.labelLoose),
      displayXs: l(displayXs, other.displayXs),
      coverMeta: l(coverMeta, other.coverMeta),
      titleL: l(titleL, other.titleL),
      footnote: l(footnote, other.footnote),
      codeDigit: l(codeDigit, other.codeDigit),
      bodyRelaxed: l(bodyRelaxed, other.bodyRelaxed),
      signUpTitle: l(signUpTitle, other.signUpTitle),
      peekTitle: l(peekTitle, other.peekTitle),
      helpTitle: l(helpTitle, other.helpTitle),
      timelineBody: l(timelineBody, other.timelineBody),
      displayPlaced: l(displayPlaced, other.displayPlaced),
      displayAmountS: l(displayAmountS, other.displayAmountS),
      displayAmount: l(displayAmount, other.displayAmount),
      giftNote: l(giftNote, other.giftNote),
      tag: l(tag, other.tag),
      brandMark: l(brandMark, other.brandMark),
      sheetTitle: l(sheetTitle, other.sheetTitle),
      bodyLoose: l(bodyLoose, other.bodyLoose),
      displayPeek: l(displayPeek, other.displayPeek),
      displayCount: l(displayCount, other.displayCount),
    );
  }
}
