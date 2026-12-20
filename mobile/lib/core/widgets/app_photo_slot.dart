import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_shadows.dart';
import '../utils/assets.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

/// Empty photo slot (Photo slot=Empty, 09d/09f): white 60% with a 1 pt
/// dashed terracotta-blush border and a 22 pt terracotta "+". Fills its parent.
class AppPhotoSlot extends StatelessWidget {
  const AppPhotoSlot({
    super.key,
    required this.onTap,
    this.semanticLabel = 'Add a photo',
  });

  final VoidCallback? onTap;
  final String semanticLabel;

  static const _plus = 22.0;
  static const _plusIcon = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: CustomPaint(
        foregroundPainter: _DashedBorder(colors.slotBorder),
        child: ColoredBox(
          color: colors.slotFill,
          child: Center(
            child: Container(
              width: _plus,
              height: _plus,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
                boxShadow: AppShadows.slotPlus(colors.accent),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                AppIcons.plus,
                width: _plusIcon,
                height: _plusIcon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);

  final Color color;

  static const _dash = 2.0;
  static const _gap = 1.0;
  static const _stroke = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _stroke;
    const h = _stroke / 2;
    void line(Offset a, Offset b) {
      final length = (b - a).distance;
      final dir = (b - a) / length;
      for (var d = 0.0; d < length; d += _dash + _gap) {
        final end = (d + _dash).clamp(0, length).toDouble();
        canvas.drawLine(a + dir * d, a + dir * end, paint);
      }
    }

    line(const Offset(0, h), Offset(size.width, h));
    line(Offset(size.width - h, 0), Offset(size.width - h, size.height));
    line(Offset(size.width, size.height - h), Offset(0, size.height - h));
    line(Offset(h, size.height), const Offset(h, 0));
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
