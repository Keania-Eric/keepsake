import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/utils/context_ext.dart';

/// Earlier editions on a 200 pt ink shelf, the new one dropping in last
/// (14).
class MiniShelf extends StatelessWidget {
  const MiniShelf({super.key, required this.newSpine});

  /// The new edition's board colour.
  final Color newSpine;

  static const _width = 200.0;
  static const _rule = 2.0;
  static const _gap = 4.0;
  static const _radius = 1.0;
  static const _dropFrom = -24.0;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    Widget spine(Color c, double w, double h, {bool shadow = false}) =>
        Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: shadow ? AppShadows.shelfSpine : null,
          ),
        );
    const n = AppCover.miniShelfNew;
    final fresh = spine(newSpine, n.width, n.height, shadow: true);
    return SizedBox(
      width: _width,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: _gap,
            children: [
              for (final (c, w, h) in AppCover.miniShelf) spine(c, w, h),
              if (reduce)
                fresh
              else
                TweenAnimationBuilder<double>(
                  key: const Key('placed.newSpine'),
                  tween: Tween(begin: 0, end: 1),
                  duration: AppMotion.printDrop,
                  curve: AppMotion.standardCurve,
                  builder: (context, t, child) => Transform.translate(
                    offset: Offset(0, _dropFrom * (1 - t)),
                    child: Opacity(opacity: t, child: child),
                  ),
                  child: fresh,
                ),
            ],
          ),
          Container(height: _rule, color: context.colors.ink),
        ],
      ),
    );
  }
}
