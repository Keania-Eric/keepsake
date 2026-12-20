import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_system.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../tour/tour_layer.dart';
import '../picker_view_model.dart';

/// iOS picker nav bar: Cancel · "34 Photos Selected" · Add.
class PickerBar extends StatelessWidget {
  const PickerBar({
    super.key,
    required this.title,
    required this.onCancel,
    required this.onAdd,
  });

  final String title;
  final VoidCallback onCancel;

  /// Null while fewer than 20 photos are picked.
  final VoidCallback? onAdd;

  // The title keeps clear of both buttons (Cancel ends at x86, Add at 304).
  static const _titleInset = 80.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.minTouch,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _titleInset),
            child: Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppSystem.headline,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: _BarButton(
              key: const Key('picker.cancel'),
              label: 'Cancel',
              style: AppSystem.body,
              onTap: onCancel,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TourTarget(
              id: 'picker.add',
              child: _BarButton(
                key: const Key('picker.add'),
                label: 'Add',
                style: AppSystem.headline,
                onTap: onAdd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSystem.barSide),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: style.copyWith(
                color: onTap == null ? AppSystem.disabled : AppSystem.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS segmented control: Photos | Collections.
class PickerSegments extends StatelessWidget {
  const PickerSegments({super.key, required this.tab, required this.onTab});

  final PickerTab tab;
  final ValueChanged<PickerTab> onTab;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSystem.segmentHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppSystem.segmentTrack,
          borderRadius: BorderRadius.circular(AppSystem.segmentRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSystem.segmentInset),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedAlign(
                  duration: AppMotion.control,
                  curve: AppMotion.standardCurve,
                  alignment: tab == PickerTab.photos
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppSystem.segmentThumb,
                        borderRadius: BorderRadius.circular(
                          AppSystem.segmentThumbRadius,
                        ),
                        boxShadow: AppSystem.thumbShadow,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (t, label) in [
                    (PickerTab.photos, 'Photos'),
                    (PickerTab.collections, 'Collections'),
                  ])
                    Expanded(
                      child: AppPressable(
                        key: Key('picker.tab.${t.name}'),
                        selected: t == tab,
                        onTap: () => onTab(t),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s4,
                          ),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppSystem.segment,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
