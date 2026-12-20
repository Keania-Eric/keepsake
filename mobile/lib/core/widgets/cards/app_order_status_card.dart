import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';
import 'app_card_surface.dart';
import 'app_progress.dart';

/// Order status card (02 Home): "Edition No. 004 · Being bound", arrival on
/// the right, and a 4-step bar. Tapping opens the tracker.
class AppOrderStatusCard extends StatelessWidget {
  const AppOrderStatusCard({
    super.key,
    required this.title,
    required this.arrival,
    required this.stepsDone,
    required this.onTap,
    this.steps = 4,
  });

  final String title;
  final String arrival;
  final int stepsDone;
  final int steps;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AppPressable(
      key: const Key('orderStatusCard'),
      onTap: onTap,
      child: AppCardSurface(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s14,
          AppSpacing.s16,
          AppSpacing.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                Expanded(child: Text(title, style: text.bodySMedium)),
                Text(
                  arrival,
                  textAlign: TextAlign.end,
                  style: text.bodyS.copyWith(
                    color: context.colors.textTertiary,
                  ),
                ),
              ],
            ),
            AppStepBar(steps: steps, done: stepsDone),
          ],
        ),
      ),
    );
  }
}
