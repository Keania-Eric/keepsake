import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';

enum AppChoiceIdle {
  /// Surface/Sunken fill, no border (layout tiles).
  sunken,

  /// White 35% with a Line/Strong border (format card, type choice).
  outlined,
}

/// Choice container (Design Guide › Choices): selected is white with a 1 pt
/// ink border; idle is sunken or outlined.
class AppChoiceSurface extends StatelessWidget {
  const AppChoiceSurface({
    super.key,
    required this.selected,
    required this.onTap,
    required this.radius,
    required this.child,
    this.idle = AppChoiceIdle.outlined,
    this.semanticLabel,
  });

  final bool selected;
  final VoidCallback? onTap;
  final double radius;
  final AppChoiceIdle idle;
  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Color fill;
    final Color border;
    if (selected) {
      fill = colors.surfaceCard;
      border = colors.ink;
    } else if (idle == AppChoiceIdle.sunken) {
      fill = colors.surfaceSunken;
      border = colors.surfaceSunken;
    } else {
      fill = colors.surfaceGlass;
      border = colors.lineStrong;
    }
    return AppPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: semanticLabel,
      child: AnimatedContainer(
        duration: AppMotion.control,
        curve: AppMotion.standardCurve,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
        ),
        // Figma strokes are inside; a foreground border adds no padding.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border),
        ),
        child: child,
      ),
    );
  }
}
