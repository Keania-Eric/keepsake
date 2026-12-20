import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Tappable row in a sheet (Remove option=*, More menu rows): 15.5 pt title,
/// 12.5 pt helper, optional leading badge. Destructive titles are terracotta;
/// disabled rows fade to 45%.
class AppSheetOption extends StatelessWidget {
  const AppSheetOption({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.destructive = false,
    this.strongTitle = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool destructive;

  /// Medium title (remove options); false for menu rows (06a).
  final bool strongTitle;

  /// Null disables the row.
  final VoidCallback? onTap;

  static const _disabledOpacity = 0.45;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Opacity(
      opacity: onTap == null ? _disabledOpacity : 1,
      child: AppPressable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
          child: Row(
            spacing: AppSpacing.s14,
            children: [
              ?leading,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(
                      title,
                      style: (strongTitle ? text.buttonS : text.input).copyWith(
                        color: destructive ? colors.accent : colors.ink,
                      ),
                    ),
                    if (subtitle case final String s)
                      Text(
                        s,
                        style: text.label.copyWith(color: colors.textSecondary),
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
