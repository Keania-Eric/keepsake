import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/models/spread.dart';
import '../../tour/tour_layer.dart';
import '../edit_view_model.dart';

/// Adjust tab (09b): zoom, tools, swap row and Done.
class AdjustPanel extends StatelessWidget {
  const AdjustPanel({super.key, required this.vm});

  final EditViewModel vm;

  static const _toolsTop = AppSpacing.s14;
  static const _swapTop = AppSpacing.s20;
  static const _thumbsTop = AppSpacing.s8;
  static const _helperTop = AppSpacing.s10;
  static const _doneTop = AppSpacing.s20;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final photo = vm.photo;
    if (photo == null) return const SizedBox.shrink();
    final zoom = photo.adjust.zoom;
    final left = vm.unusedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Zoom', style: text.bodyM),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: _ZoomSlider(value: zoom, onChanged: vm.setZoom),
            ),
            const SizedBox(width: AppSpacing.s14),
            Text(
              '${zoom.toStringAsFixed(1)}×',
              style: text.fieldLabel.copyWith(color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: _toolsTop),
        Row(
          children: [
            for (final (i, (icon, label, onTap)) in [
              (AppIcons.toolRotate, 'Rotate', vm.rotate),
              (AppIcons.toolFit, 'Fit / Fill', vm.toggleFit),
              (AppIcons.toolFlip, 'Flip', vm.flip),
              (AppIcons.toolReset, 'Reset', vm.resetAdjust),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: _Tool(icon: icon, label: label, onTap: onTap),
              ),
            ],
          ],
        ),
        const SizedBox(height: _swapTop),
        Text('Swap with another photo', style: text.bodyS),
        const SizedBox(height: _thumbsTop),
        SizedBox(
          height: _SwapThumb.size + AppSpacing.s4 * 2,
          child: ListView(
            key: const Key('edit.swapRow'),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              _SwapThumb(asset: photo.asset, selected: true, onTap: null),
              for (final a in vm.pickable)
                if (a != photo.asset)
                  _SwapThumb(
                    asset: a,
                    selected: false,
                    onTap: () => vm.place(a),
                  ),
            ],
          ),
        ),
        const SizedBox(height: _helperTop),
        Text(
          'Unused photos appear first · $left left',
          style: text.bodyXs.copyWith(color: colors.textFaint),
        ),
        const SizedBox(height: _doneTop),
        TourTarget(
          id: 'edit.adjustDone',
          child: AppButton(
            key: const Key('edit.adjustDone'),
            label: 'Done',
            size: AppButtonSize.compact,
            onPressed: () => vm.setTab(EditTab.layout),
          ),
        ),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  static const _height = 72.0;
  static const _icon = 18.0;

  /// Figma 09b: the 18 pt icon sits in a 22 pt box.
  static const _iconBox = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      key: Key('edit.tool.$label'),
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: _height),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          border: Border.all(color: colors.lineSoft),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: _iconBox,
              child: Align(
                alignment: Alignment.topCenter,
                child: SvgPicture.asset(icon, width: _icon, height: _icon),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: context.text.label.copyWith(color: colors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwapThumb extends StatelessWidget {
  const _SwapThumb({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String asset;
  final bool selected;
  final VoidCallback? onTap;

  static const size = 56.0;
  static const _radius = 10.0;
  static const _ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s2,
        AppSpacing.s4,
        AppSpacing.s10,
        AppSpacing.s4,
      ),
      child: AppPressable(
        onTap: onTap,
        selected: selected,
        semanticLabel: selected ? 'Current photo' : 'Swap in this photo',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            image: DecorationImage(
              image: photoImage(asset, width: (size * 3).round()),
              fit: BoxFit.cover,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(color: colors.ink, spreadRadius: _ring * 2),
                    BoxShadow(color: colors.surfaceSheet, spreadRadius: _ring),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}

/// 258 pt track, ink fill up to the value, 24 pt white thumb.
class _ZoomSlider extends StatelessWidget {
  const _ZoomSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  static const _thumb = 24.0;
  static const _track = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const min = PhotoAdjust.minZoom;
    const max = PhotoAdjust.maxZoom;
    final t = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: 'Zoom',
      value: '${value.toStringAsFixed(1)}×',
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          void set(double x) =>
              onChanged(min + (x / w).clamp(0.0, 1.0) * (max - min));
          return GestureDetector(
            key: const Key('edit.zoom'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => set(d.localPosition.dx),
            onHorizontalDragUpdate: (d) => set(d.localPosition.dx),
            child: SizedBox(
              height: AppSpacing.minTouch,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: _track,
                    decoration: BoxDecoration(
                      color: colors.lineStrong,
                      borderRadius: BorderRadius.circular(_track),
                    ),
                  ),
                  Container(
                    width: w * t,
                    height: _track,
                    decoration: BoxDecoration(
                      color: colors.ink,
                      borderRadius: BorderRadius.circular(_track),
                    ),
                  ),
                  Positioned(
                    left: (w - _thumb) * t,
                    child: Container(
                      width: _thumb,
                      height: _thumb,
                      decoration: BoxDecoration(
                        color: colors.surfaceCard,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.sliderThumb,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
