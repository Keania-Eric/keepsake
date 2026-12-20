import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import 'app_choice_surface.dart';

/// Format card (08): name, one-line description, price in the serif.
class AppFormatCard extends StatelessWidget {
  const AppFormatCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String price;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AppChoiceSurface(
      selected: selected,
      onTap: onTap,
      radius: AppRadii.card,
      child: Padding(
        // Text tops at 15 / 37 / 57 in Figma (08).
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s14,
          AppSpacing.s16,
          AppSpacing.s14,
          AppSpacing.s8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.navTitle),
            const SizedBox(height: AppSpacing.s2),
            Text(
              subtitle,
              style: text.label.copyWith(color: context.colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(price, style: text.figure),
          ],
        ),
      ),
    );
  }
}
