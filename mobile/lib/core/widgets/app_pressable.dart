import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Press feedback shared by every tappable element: scale 0.97 over 80 ms
/// (Foundations › Motion › Press). No ripple.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.isButton = true,
    this.selected,
  });

  /// Null disables the element.
  final VoidCallback? onTap;
  final Widget child;

  /// Label for icon-only controls.
  final String? semanticLabel;
  final bool isButton;

  /// Selection state for choice controls; null when not selectable.
  final bool? selected;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    // Merged so a text child becomes the button's label.
    return MergeSemantics(
      child: Semantics(
        button: widget.isButton,
        enabled: enabled,
        selected: widget.selected,
        inMutuallyExclusiveGroup: widget.selected != null ? true : null,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          child: AnimatedScale(
            scale: _pressed ? AppMotion.pressScale : 1,
            duration: AppMotion.press,
            curve: AppMotion.standardCurve,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
