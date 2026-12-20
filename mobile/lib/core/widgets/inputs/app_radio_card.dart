import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_radii.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/assets.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';

/// Payment method (13): radio, title and subtitle. Selected gets an ink
/// border and reveals [expanded] (the card fields).
class AppRadioCard extends StatelessWidget {
  const AppRadioCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.expanded,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? expanded;

  static const _radio = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return AnimatedContainer(
      duration: AppMotion.control,
      decoration: BoxDecoration(
        color: colors.surfaceGlass,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      // Inside stroke, as in Figma: no layout padding.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: selected ? colors.ink : colors.lineSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPressable(
            onTap: onTap,
            selected: selected,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s14,
                AppSpacing.s16,
                AppSpacing.s14,
              ),
              child: Row(
                spacing: AppSpacing.s10,
                children: [
                  SvgPicture.asset(
                    selected ? AppIcons.radioOn : AppIcons.radioOff,
                    width: _radio,
                    height: _radio,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 15.5/22 medium: Figma line is 21.7.
                        Text(
                          title,
                          style: AppTypography.weight(text.input, 500),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          subtitle,
                          style: text.label.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.control,
            curve: AppMotion.standardCurve,
            alignment: Alignment.topCenter,
            child: selected && expanded != null
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s8,
                      AppSpacing.s16,
                      AppSpacing.s16,
                    ),
                    child: expanded,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
