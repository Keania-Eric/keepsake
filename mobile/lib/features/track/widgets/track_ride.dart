import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/utils/context_ext.dart';

/// TrackRide (15): a mini book riding down the line into the current step,
/// on a loop. Holds still halfway when motion is reduced.
class TrackRide extends StatefulWidget {
  const TrackRide({super.key});

  @override
  State<TrackRide> createState() => _TrackRideState();
}

class _TrackRideState extends State<TrackRide>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.trackRide,
  );

  static const _book = Size(10, 14);
  static const _pages = 1.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, c) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: (c.maxHeight - _book.height) * t,
                left: (c.maxWidth - _book.width) / 2,
                child: child!,
              ),
            ],
          );
        },
        child: Semantics(
          label: 'Your book is on its way',
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: _pages,
                top: _pages * 2,
                child: Container(
                  width: _book.width,
                  height: _book.height,
                  color: colors.photoMount,
                ),
              ),
              Container(
                key: const Key('track.ride'),
                width: _book.width,
                height: _book.height,
                decoration: BoxDecoration(
                  color: colors.coverEspresso,
                  boxShadow: AppShadows.stripSpread,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
