import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Small outlined pill with a 16 pt icon and a label (Figma: Button / Pill,
/// 02 "Gift a book"). 36 high.
class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  static const height = 36.0;
  static const iconSize = 16.0;

  final String label;
  final VoidCallback? onPressed;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: height),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceGlass,
            borderRadius: AppRadii.pill,
            border: Border.all(color: colors.lineSubtle),
          ),
          child: Padding(
            // Figma (02): icon at 14, label ends ~11 from the right edge.
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s14,
              AppSpacing.s6,
              AppSpacing.s10,
              AppSpacing.s6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s6,
              children: [
                if (icon case final String asset)
                  SvgPicture.asset(
                    asset,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: ColorFilter.mode(colors.ink, BlendMode.srcIn),
                  ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySMedium,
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
