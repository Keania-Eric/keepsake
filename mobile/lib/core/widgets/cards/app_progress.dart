import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';

const _barHeight = 3.0;
const _barRadius = BorderRadius.all(Radius.circular(2));

/// Print-ready bar (02 draft card): 3 pt track with ink fill and tick marks
/// at 50% (ink once passed) and 100%.
class AppPrintReadyBar extends StatelessWidget {
  const AppPrintReadyBar({super.key, required this.value, this.width = 110});

  /// 0–1.
  final double value;
  final double width;

  static const _tickWidth = 2.0;
  static const _tickHeight = 9.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final v = value.clamp(0.0, 1.0);
    Widget tick(double at, Color color) => Positioned(
      left: width * at - _tickWidth / 2,
      top: 0,
      width: _tickWidth,
      height: _tickHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(1)),
        ),
      ),
    );
    return SizedBox(
      width: width,
      height: _tickHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: (_tickHeight - _barHeight) / 2,
            height: _barHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.lineStrong,
                borderRadius: _barRadius,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: (_tickHeight - _barHeight) / 2,
            height: _barHeight,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: v),
              duration: AppMotion.scoreRingCount,
              curve: AppMotion.scoreRingCurve,
              builder: (context, t, _) => Container(
                width: width * t,
                decoration: BoxDecoration(
                  color: colors.ink,
                  borderRadius: _barRadius,
                ),
              ),
            ),
          ),
          tick(0.5, v >= 0.5 ? colors.ink : colors.tilePlaceholder),
          tick(1, v >= 1 ? colors.ink : colors.tilePlaceholder),
        ],
      ),
    );
  }
}

/// Segmented step bar (02 order status card): equal 3 pt segments, 4 pt gaps,
/// ink when done.
class AppStepBar extends StatelessWidget {
  const AppStepBar({super.key, required this.steps, required this.done});

  final int steps;
  final int done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      spacing: AppSpacing.s4,
      children: [
        for (var i = 0; i < steps; i++)
          Expanded(
            child: Container(
              height: _barHeight,
              decoration: BoxDecoration(
                color: i < done ? colors.ink : colors.lineStrong,
                borderRadius: _barRadius,
              ),
            ),
          ),
      ],
    );
  }
}
