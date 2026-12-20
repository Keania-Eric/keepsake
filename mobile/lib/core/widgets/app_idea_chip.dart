import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../utils/assets.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// White suggestion pill (05 title ideas, 09 caption ideas): 34 high,
/// 1 pt Line/Strong border, label inset 16. With [sparkle] the label is
/// led by a "✦" (11 pt), marking the top idea.
class AppIdeaChip extends StatelessWidget {
  const AppIdeaChip({
    super.key,
    required this.label,
    required this.onTap,
    this.sparkle = false,
  });

  static const height = 34.0;
  static const sparkleSize = 11.0;

  final String label;
  final VoidCallback? onTap;
  final bool sparkle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: height),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: AppRadii.pill,
            border: Border.all(color: colors.lineStrong),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s4,
              children: [
                if (sparkle)
                  SvgPicture.asset(
                    AppIcons.sparkle,
                    width: sparkleSize,
                    height: sparkleSize,
                    colorFilter: ColorFilter.mode(colors.ink, BlendMode.srcIn),
                  ),
                Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: context.text.bodyM,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
