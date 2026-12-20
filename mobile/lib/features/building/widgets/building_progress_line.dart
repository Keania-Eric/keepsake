import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/utils/context_ext.dart';

/// 3 pt Ink bar on Line/Strong, rounded track.
class BuildingProgressLine extends StatelessWidget {
  const BuildingProgressLine({super.key, required this.value});

  final double value;

  static const _height = 3.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Book progress',
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xxs)),
        child: SizedBox(
          height: _height,
          child: ColoredBox(
            color: colors.lineStrong,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: AppMotion.buildStep,
                widthFactor: value.clamp(0, 1),
                heightFactor: 1,
                child: ColoredBox(color: colors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
