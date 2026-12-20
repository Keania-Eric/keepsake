import 'package:material_ui/material_ui.dart';

import '../utils/assets.dart';
import '../utils/context_ext.dart';

/// Surface/Paper: the linen paper behind every screen. Welcome (01) passes
/// its own heavier [texture].
class AppPaperBackground extends StatelessWidget {
  const AppPaperBackground({
    super.key,
    required this.child,
    this.texture = AppTextures.paper,
  });

  final Widget child;

  /// Asset drawn over the paper colour, cover-fit.
  final String texture;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfacePaper,
        image: DecorationImage(image: AssetImage(texture), fit: BoxFit.cover),
      ),
      child: child,
    );
  }
}
