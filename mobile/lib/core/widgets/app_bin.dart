import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_shadows.dart';
import '../utils/assets.dart';
import '../utils/context_ext.dart';

enum AppBinState {
  /// White, terracotta icon (10a).
  idle,

  /// A spread is over it: 1.22×, terracotta, white icon, glow (10b).
  active,

  /// Dragging the first or last spread, which can't be removed.
  faded,
}

/// Drag-to-remove bin (Bin=Idle / Bin=Active): 64 pt circle, 26 pt icon.
class AppBin extends StatelessWidget {
  const AppBin({super.key, required this.state});

  final AppBinState state;

  static const size = 64.0;
  static const _icon = 26.0;
  static const _activeScale = 1.22;

  /// [ASSUMPTION] "Shows the bin faded": opacity not specified.
  static const _fadedOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = state == AppBinState.active;
    return Semantics(
      label: 'Remove pages',
      child: AnimatedOpacity(
        opacity: state == AppBinState.faded ? _fadedOpacity : 1,
        duration: AppMotion.dragReflow,
        child: AnimatedScale(
          scale: active ? _activeScale : 1,
          duration: AppMotion.dragReflow,
          curve: AppMotion.standardCurve,
          child: AnimatedContainer(
            duration: AppMotion.dragReflow,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? colors.accent : colors.surfaceCard,
              shape: BoxShape.circle,
              boxShadow: active
                  ? AppShadows.accentGlow(colors.accent)
                  : AppShadows.binIdle,
            ),
            child: SvgPicture.asset(
              AppIcons.bin,
              width: _icon,
              height: _icon,
              colorFilter: ColorFilter.mode(
                active ? colors.surfaceCard : colors.accent,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
