import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Toggle (Figma: Switch · on (in card), 11). 46×28 track, 24 pt knob.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  static const width = 46.0;
  static const height = 28.0;
  static const knob = 24.0;
  static const _inset = (height - knob) / 2;

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onChanged = this.onChanged;
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: AppPressable(
        isButton: false,
        onTap: onChanged == null ? null : () => onChanged(!value),
        child: AnimatedContainer(
          duration: AppMotion.control,
          curve: AppMotion.standardCurve,
          width: width,
          height: height,
          padding: const EdgeInsets.all(_inset),
          decoration: BoxDecoration(
            // [ASSUMPTION] Off state is not designed; uses Line/Strong.
            color: value ? colors.ink : colors.lineStrong,
            borderRadius: AppRadii.pill,
          ),
          child: AnimatedAlign(
            duration: AppMotion.control,
            curve: AppMotion.standardCurve,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: knob,
              height: knob,
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                shape: BoxShape.circle,
                boxShadow: AppShadows.switchKnob,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
