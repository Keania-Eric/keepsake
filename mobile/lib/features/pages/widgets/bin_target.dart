import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_bin.dart';
import '../../tour/tour_layer.dart';

/// The bin that rises over the footer while a spread is lifted (10a/10b),
/// with its soft paper glow. Drop a spread on it to remove.
class BinTarget extends StatelessWidget {
  const BinTarget({super.key, required this.state, required this.onDrop});

  /// Idle, or faded when the lifted spread can't be removed.
  final AppBinState state;
  final ValueChanged<int> onDrop;

  static const _glow = 220.0;
  static const _lift = AppSpacing.s14;

  @override
  Widget build(BuildContext context) {
    final glow = context.colors.binGlow;
    final bottom = MediaQuery.paddingOf(context).bottom + _lift;
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom + AppBin.size / 2 - _glow / 2,
      height: _glow,
      child: Center(
        child: TourTarget(
          id: 'pages.bin',
          advanceOnTap: false,
          child: DragTarget<int>(
            onWillAcceptWithDetails: (_) => state != AppBinState.faded,
            onAcceptWithDetails: (d) => onDrop(d.data),
            builder: (context, over, _) => Container(
              key: const Key('pages.bin'),
              width: _glow,
              height: _glow,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    glow,
                    glow.withValues(alpha: glow.a * 0.45),
                    glow.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.45, 0.7],
                ),
              ),
              child: AppBin(
                state: over.isNotEmpty ? AppBinState.active : state,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
