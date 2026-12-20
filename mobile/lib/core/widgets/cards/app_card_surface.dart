import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../utils/context_ext.dart';

/// Card on paper (Design Guide › Cards): white 35% over the paper, 1 pt
/// Line/Default border, radius 16 (18 for the score card).
class AppCardSurface extends StatelessWidget {
  const AppCardSurface({
    super.key,
    required this.child,
    this.radius = AppRadii.card,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceGlass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.lineDefault),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
