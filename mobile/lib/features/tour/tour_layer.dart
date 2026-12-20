import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/tour/app_tour_spotlight.dart';
import 'tour_controller.dart';

/// Hosts the tour's coach marks for one screen. Controls inside mark
/// themselves with [TourTarget]; the step up on [stage] gets the
/// spotlight. Renders [child] alone when the tour isn't on this screen.
class TourLayer extends StatefulWidget {
  const TourLayer({super.key, required this.stage, required this.child});

  final TourStage stage;
  final Widget child;

  @override
  State<TourLayer> createState() => _TourLayerState();
}

class _TourLayerState extends State<TourLayer> {
  final _targets = <String, GlobalKey>{};
  final _self = GlobalKey();
  Rect? _rect;
  bool _watching = false;

  void _register(String id, GlobalKey key) => _targets[id] = key;

  void _unregister(String id, GlobalKey key) {
    if (_targets[id] == key) _targets.remove(id);
  }

  /// Re-measures after every frame (targets scroll, open and close);
  /// rebuilds only when the rect moved.
  void _watch() {
    if (_watching) return;
    _watching = true;
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      if (!mounted) return;
      SchedulerBinding.instance.addPostFrameCallback((_) => _measure());
    });
  }

  void _measure() {
    if (!mounted) return;
    final step = context.read<TourController>().stepOn(widget.stage);
    final rect = step == null ? null : _rectOf(step.target);
    if (rect != _rect) setState(() => _rect = rect);
  }

  Rect? _rectOf(String id) {
    final box = _targets[id]?.currentContext?.findRenderObject();
    final layer = _self.currentContext?.findRenderObject();
    if (box is! RenderBox || layer is! RenderBox) return null;
    if (!box.attached || !box.hasSize || !layer.hasSize) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(layer),
      Offset.zero & box.size,
    );
    // Off screen (scrolled away, or a closed sheet's control).
    return rect.overlaps(Offset.zero & layer.size) ? rect : null;
  }

  @override
  Widget build(BuildContext context) {
    final tour = context.watch<TourController>();
    final step = tour.stepOn(widget.stage);
    if (step != null) _watch();
    final rect = _rect;
    return _TourScope(
      state: this,
      child: Stack(
        key: _self,
        children: [
          widget.child,
          if (step != null && rect != null)
            Positioned.fill(
              child: AppTourSpotlight(
                key: Key('tour.${step.target}'),
                target: rect,
                step: tour.index + 1,
                steps: tour.countOn(widget.stage),
                message: step.message,
                onSkip: tour.end,
              ),
            ),
        ],
      ),
    );
  }
}

class _TourScope extends InheritedWidget {
  const _TourScope({required this.state, required super.child});

  final _TourLayerState state;

  @override
  bool updateShouldNotify(_TourScope old) => false;
}

/// Marks a control the tour can spotlight as [id]. With [advanceOnTap] a
/// tap on it completes that step; other steps call
/// `TourController.reached` where the action happens.
class TourTarget extends StatefulWidget {
  const TourTarget({
    super.key,
    required this.id,
    required this.child,
    this.advanceOnTap = true,
    this.onReached,
  });

  final String id;
  final Widget child;
  final bool advanceOnTap;

  /// Runs after a tap completed this step, once the tap itself is handled
  /// (T2: the photo step opens Adjust).
  final VoidCallback? onReached;

  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  final _key = GlobalKey();
  _TourLayerState? _layer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final layer = context.getInheritedWidgetOfExactType<_TourScope>()?.state;
    if (layer != _layer) {
      _layer?._unregister(widget.id, _key);
      _layer = layer?.._register(widget.id, _key);
    }
  }

  @override
  void didUpdateWidget(TourTarget old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      _layer
        ?.._unregister(old.id, _key)
        .._register(widget.id, _key);
    }
  }

  @override
  void dispose() {
    _layer?._unregister(widget.id, _key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _key, child: widget.child);
    if (!widget.advanceOnTap || _layer == null) return child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerUp: (_) {
        final done = context.read<TourController>().reached(widget.id);
        final then = widget.onReached;
        if (done && then != null) {
          scheduleMicrotask(then);
        }
      },
      child: child,
    );
  }
}
