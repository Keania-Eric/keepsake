/// Spacing tokens: Figma `space/*` (4 pt scale) plus layout constants from
/// Design Guide › Foundations › Grid.
abstract final class AppSpacing {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s36 = 36;
  static const double s40 = 40;
  static const double s56 = 56;

  /// Screen side margin (grid margin).
  static const double screenMargin = s24;

  /// Card padding.
  static const double card = s16;

  /// Primary CTA gap above the home indicator.
  static const double ctaBottom = s40;

  /// Gap from the safe-area top to a nav bar: Figma's status bar is 54
  /// high, the iPhone inset 47.
  static const double navTop = 7;

  /// Nav bar height.
  static const double navBarHeight = 44;

  /// Minimum touch target.
  static const double minTouch = 44;

  /// Weight of a 1 pt divider rule.
  static const double rule = 1;
}
