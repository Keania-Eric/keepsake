import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../utils/context_ext.dart';

/// Bottom sheet surface (Figma: Sheet · *). Surface/Sheet fill, 24 pt top
/// radius (28 for the sign-up sheets), 40×4 grabber, shadow 0 −10 30.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.child,
    this.radius = AppRadii.xxl,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenMargin,
      AppSpacing.s16,
      AppSpacing.screenMargin,
      AppSpacing.s16,
    ),
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  static const _grabberWidth = 40.0;
  static const _grabberHeight = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSheet,
        borderRadius: AppRadii.top(radius),
        boxShadow: AppShadows.sheet,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.s10),
            Center(
              child: Container(
                key: const Key('sheet.grabber'),
                width: _grabberWidth,
                height: _grabberHeight,
                decoration: BoxDecoration(
                  color: colors.tilePlaceholder,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(_grabberHeight / 2),
                  ),
                ),
              ),
            ),
            Flexible(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [builder] as a modal [AppSheet]: slides up in 300 ms over the scrim;
/// tap outside or drag down to close.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double radius = AppRadii.xxl,
  EdgeInsets? padding,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: context.colors.scrim,
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.sheet,
      reverseDuration: AppMotion.sheet,
    ),
    builder: (context) => padding == null
        ? AppSheet(radius: radius, child: builder(context))
        : AppSheet(radius: radius, padding: padding, child: builder(context)),
  );
}
