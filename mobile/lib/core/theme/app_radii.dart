import 'package:material_ui/material_ui.dart';

/// Corner radii: Figma `radius/*` (Design Guide › Foundations › Radius).
abstract final class AppRadii {
  /// Photo thumbs, spread tiles.
  /// Book boards and spines.
  static const double xxs = 2;
  static const double xs = 3;

  /// Small thumbs, chips in grids.
  static const double sm = 6;

  /// Cards, fields.
  static const double thumb = 8;
  static const double md = 12;

  /// Layout tiles, tool buttons, toast.
  static const double lg = 14;

  /// Order status card (02).
  static const double card = 16;

  /// Score card (06).
  static const double cardLarge = 18;

  /// Tour tip card.
  static const double xl = 20;

  /// Modal card; also the top corners of most sheets in the screens.
  static const double xxl = 24;

  /// Sign-up sheets' top corners.
  static const double sheet = 28;

  /// Pills, swatches, avatars.
  static const double full = 999;

  static const BorderRadius pill = BorderRadius.all(Radius.circular(full));
  static const BorderRadius toast = BorderRadius.all(Radius.circular(lg));

  static BorderRadius top(double r) =>
      BorderRadius.vertical(top: Radius.circular(r));
}
