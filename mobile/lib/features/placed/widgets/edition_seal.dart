import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_cover.dart';
import '../../../core/theme/app_motion.dart';

/// Wax-seal stamp "EDITION · No. 005 · KEEPSAKE" (14). Pops in.
class EditionSeal extends StatelessWidget {
  const EditionSeal({super.key, required this.edition});

  final String edition;

  static const size = 108.0;
  static const _from = 1.6;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    const ink = AppCover.sealInk;
    final seal = Transform.rotate(
      angle: AppCover.sealTilt,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppCover.sealPaper,
          shape: BoxShape.circle,
          border: Border.all(color: ink, width: AppCover.sealRing),
          boxShadow: AppCover.sealShadow,
        ),
        alignment: Alignment.center,
        child: Container(
          width: AppCover.sealInner,
          height: AppCover.sealInner,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ink.withValues(alpha: AppCover.sealInnerAlpha),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('EDITION', style: AppCover.sealEyebrow),
              Text(
                edition,
                key: const Key('placed.edition'),
                style: AppCover.sealNumber,
              ),
              Text('KEEPSAKE', style: AppCover.sealMark),
            ],
          ),
        ),
      ),
    );
    if (reduce) return seal;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.badgePop,
      curve: AppMotion.badgePopCurve,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: _from - (_from - 1) * t, child: child),
      ),
      child: seal,
    );
  }
}
