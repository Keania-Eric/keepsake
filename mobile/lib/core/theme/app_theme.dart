import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Builds [ThemeData] from the design tokens in this folder.
///
/// Material is only the host: components in `core/widgets/` draw themselves
/// from [AppColors] and [AppTypography], and ripples are switched off because
/// Figma specifies a 0.97 press scale instead.
abstract final class AppTheme {
  static ThemeData light() {
    const colors = AppColors.light;
    final type = AppTypography.withColor(colors.ink);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'DM Sans',
      scaffoldBackgroundColor: colors.surfacePaper,
      canvasColor: colors.surfacePaper,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: ColorScheme.light(
        primary: colors.ink,
        onPrimary: colors.surfaceCard,
        secondary: colors.accent,
        onSecondary: colors.surfaceCard,
        error: colors.accent,
        surface: colors.surfacePaper,
        onSurface: colors.ink,
        outline: colors.lineStrong,
        outlineVariant: colors.lineDefault,
        scrim: colors.scrim,
      ),
      textTheme: TextTheme(
        displayLarge: type.displayXl,
        displayMedium: type.displayL,
        headlineMedium: type.title,
        headlineSmall: type.titleS,
        titleMedium: type.navTitle,
        bodyLarge: type.bodyL,
        bodyMedium: type.body,
        bodySmall: type.caption,
        labelLarge: type.button,
        labelMedium: type.label,
        labelSmall: type.eyebrow,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.ink,
        selectionColor: colors.accentTint,
        selectionHandleColor: colors.ink,
      ),
      extensions: [colors, type],
    );
  }
}
