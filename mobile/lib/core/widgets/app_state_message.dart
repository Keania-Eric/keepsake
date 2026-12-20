import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/context_ext.dart';
import 'app_button.dart';

/// Centred message for a screen's empty or failed state, with an optional
/// secondary action. Figma draws neither state; copy is per screen.
class AppStateMessage extends StatelessWidget {
  const AppStateMessage({
    super.key,
    required this.text,
    this.action,
    this.onAction,
    this.actionKey,
  });

  final String text;
  final String? action;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.s16,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.text.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (action case final String a)
            AppButton(
              key: actionKey,
              label: a,
              variant: AppButtonVariant.secondary,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
