import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Terse token access: `context.colors.ink`, `context.text.body`.
extension AppThemeContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;

  AppTypography get text =>
      Theme.of(this).extension<AppTypography>() ??
      AppTypography.withColor(colors.ink);
}
