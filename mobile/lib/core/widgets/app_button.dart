import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

enum AppButtonVariant {
  /// Ink fill, white label. One per screen.
  primary,

  /// 1 pt ink outline, transparent (11a "Continue").
  secondary,

  /// White 70% fill with a subtle outline (I1 Apple / Google, I9 Sign out).
  light,
}

enum AppButtonSize {
  /// 56 high (most screens).
  regular(56),

  /// 52 high (sign-up sheets).
  compact(52),

  /// 48 high (tour dialogs, T4).
  small(48);

  const AppButtonSize(this.height);
  final double height;
}

/// Full-width pill button (Figma: Button / Primary, Secondary, Phone/Apple/Google).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.tintIcon = true,
  });

  final String label;

  /// Null shows the disabled state.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Optional leading SVG asset (e.g. the phone icon on sign-up).
  final String? icon;

  /// False keeps the icon's own colours (Google "G").
  final bool tintIcon;

  static const _iconSize = 17.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final (Color fill, Color fg, Color? border) = switch (variant) {
      AppButtonVariant.primary => (
        enabled ? colors.ink : colors.inkDisabled,
        colors.surfaceCard,
        null,
      ),
      AppButtonVariant.secondary => (
        Colors.transparent,
        enabled ? colors.ink : colors.textDisabled,
        enabled ? colors.ink : colors.textDisabled,
      ),
      AppButtonVariant.light => (
        colors.surfaceFrost,
        enabled ? colors.ink : colors.textDisabled,
        colors.lineSubtle,
      ),
    };

    return AppPressable(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: size.height),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: AppRadii.pill,
            border: border == null ? null : Border.all(color: border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s24,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s10,
              children: [
                if (icon case final String asset)
                  SvgPicture.asset(
                    asset,
                    width: _iconSize,
                    height: _iconSize,
                    colorFilter: tintIcon
                        ? ColorFilter.mode(fg, BlendMode.srcIn)
                        : null,
                  ),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style:
                        (size != AppButtonSize.regular
                                ? context.text.buttonS
                                : context.text.button)
                            .copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
