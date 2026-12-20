import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_radii.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';

/// Floating coach-mark card (Tour · Tip card, T1–T3): "Step n of m",
/// Skip tour, instruction and step dots. The glove pointer marks the target.
class AppTourTip extends StatelessWidget {
  const AppTourTip({
    super.key,
    required this.step,
    required this.steps,
    required this.message,
    required this.onSkip,
  });

  /// 1-based.
  final int step;
  final int steps;
  final String message;
  final VoidCallback? onSkip;

  static const width = 300.0;
  // Figma: dots sit 29 below the message, 29 above the card edge.
  static const _dotsGap = AppSpacing.s24 + AppSpacing.s4;
  static const _dotActive = 20.0;
  static const _dot = 8.0;
  static const _dotHeight = 4.0;
  static const _skipHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: width),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.surfaceCard, colors.surfaceSheet],
          ),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: AppShadows.tip,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s18,
            AppSpacing.s14,
            AppSpacing.s18,
            _dotsGap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Step $step of $steps'.toUpperCase(),
                      style: AppTypography.weight(
                        text.eyebrow,
                        600,
                      ).copyWith(color: colors.accent),
                    ),
                  ),
                  AppPressable(
                    key: const Key('tour.skip'),
                    onTap: onSkip,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _skipHeight),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          'Skip tour',
                          style: text.label.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(message, style: AppTypography.weight(text.bodyL, 500)),
              const SizedBox(height: _dotsGap),
              ExcludeSemantics(
                child: Row(
                  spacing: AppSpacing.s4,
                  children: [
                    for (var i = 1; i <= steps; i++)
                      AnimatedContainer(
                        duration: AppMotion.control,
                        width: i == step ? _dotActive : _dot,
                        height: _dotHeight,
                        decoration: BoxDecoration(
                          color: i == step
                              ? colors.accent
                              : colors.surfaceSunken,
                          borderRadius: AppRadii.pill,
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
