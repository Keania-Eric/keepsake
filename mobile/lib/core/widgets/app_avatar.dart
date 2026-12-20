import 'package:material_ui/material_ui.dart';

import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Signed-in avatar (Avatar / Signed in, I8): 36 pt ink circle with initials.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    this.onTap,
    this.size = 36,
  });

  final String initials;
  final VoidCallback? onTap;
  final double size;

  /// Above this the initials grow to 16 pt (I9's 48 pt avatar).
  static const _small = 36.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onTap,
      semanticLabel: 'Account',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
        child: ExcludeSemantics(
          child: Text(
            initials,
            style: (size > _small ? context.text.bodyL : context.text.initials)
                .copyWith(color: colors.surfaceCard),
          ),
        ),
      ),
    );
  }
}
