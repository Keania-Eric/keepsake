import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../utils/assets.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Advisory card (Figma: Warning card / May print soft, Print warning):
/// Accent/Tint fill, terracotta alert, title, one sentence, up to two text
/// actions (primary in terracotta).
class AppWarningCard extends StatelessWidget {
  const AppWarningCard({
    super.key,
    required this.title,
    required this.body,
    this.primaryAction,
    this.onPrimary,
    this.secondaryAction,
    this.onSecondary,
  });

  final String title;
  final String body;
  final String? primaryAction;
  final VoidCallback? onPrimary;
  final String? secondaryAction;
  final VoidCallback? onSecondary;

  static const _icon = 20.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    Widget action(
      String id,
      String label,
      VoidCallback? onTap,
      TextStyle style,
    ) => AppPressable(
      key: Key('warningCard.$id'),
      onTap: onTap,
      child: Text(label, style: style),
    );
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.accentTint,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadii.lg)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s14,
            AppSpacing.s14,
            AppSpacing.s16,
            AppSpacing.s8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s2),
                child: SvgPicture.asset(
                  AppIcons.alert,
                  width: _icon,
                  height: _icon,
                  colorFilter: ColorFilter.mode(colors.accent, BlendMode.srcIn),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.buttonS),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      body,
                      style: text.label.copyWith(color: colors.textSecondary),
                    ),
                    if (primaryAction != null || secondaryAction != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: Wrap(
                          spacing: AppSpacing.s14,
                          children: [
                            if (primaryAction case final String a)
                              action(
                                'primary',
                                a,
                                onPrimary,
                                text.bodySMedium.copyWith(color: colors.accent),
                              ),
                            if (secondaryAction case final String a)
                              action(
                                'secondary',
                                a,
                                onSecondary,
                                text.bodyS.copyWith(color: colors.textMuted),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White pill on a photo with a terracotta dot (Badge / May print soft).
class AppPhotoBadge extends StatelessWidget {
  const AppPhotoBadge({super.key, required this.label});

  final String label;

  static const _dot = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: AppRadii.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s6,
          children: [
            Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
            Text(label, style: context.text.micro),
          ],
        ),
      ),
    );
  }
}
