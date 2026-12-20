import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import '../app_button.dart';
import '../app_pressable.dart';

/// Centred tour card (Tour · Prompt 02a, Tour · End card T4): serif title,
/// body, a 48 pt primary button and a quiet text action.
class AppTourDialog extends StatelessWidget {
  const AppTourDialog({
    super.key,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String secondaryLabel;
  final VoidCallback? onSecondary;

  static const maxWidth = 316.0;
  static const _secondaryHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.xxl),
          boxShadow: AppShadows.dialog,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20 + AppSpacing.s2,
            AppSpacing.s24 + AppSpacing.s2,
            AppSpacing.s20 + AppSpacing.s2,
            AppSpacing.s14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: text.displayL,
                ),
              ),
              const SizedBox(height: AppSpacing.s10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: AppSpacing.s20),
              AppButton(
                key: const Key('tour.primary'),
                label: primaryLabel,
                onPressed: onPrimary,
                size: AppButtonSize.small,
              ),
              AppPressable(
                key: const Key('tour.secondary'),
                onTap: onSecondary,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _secondaryHeight,
                  ),
                  child: Center(
                    child: Text(
                      secondaryLabel,
                      textAlign: TextAlign.center,
                      style: text.control.copyWith(color: colors.textTertiary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
