import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/context_ext.dart';
import 'app_pressable.dart';

enum AppSegmentedStyle {
  /// Editor tabs (09: Layout · Adjust · Caption). No track, 36 pt pill,
  /// 4 pt inset on every side (44 overall), 15 pt labels.
  tabs,

  /// Segmented control (12: For me · Send as a gift). Ink 6% track,
  /// 38 pt, thumb fills its half, 14.5 pt labels.
  segmented,

  /// Compact switch (07b/07c: Full photo · Above title). Ink 6% track, 2 pt
  /// inset, 26 pt thumb, 12.5 pt medium labels.
  compact,
}

/// One segment: its value and label.
typedef AppSegment<T> = ({T value, String label});

/// Equal-width options with a sliding white thumb (Figma: Tabs · *, Segmented · *).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.style = AppSegmentedStyle.tabs,
  }) : assert(segments.length >= 2 && segments.length <= 3);

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final AppSegmentedStyle style;

  static const _tabsHeight = 36.0;
  static const _segmentedHeight = 38.0;
  static const _compactHeight = 26.0;

  bool get _isTabs => style == AppSegmentedStyle.tabs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final index = segments.indexWhere((s) => s.value == selected);
    final compact = style == AppSegmentedStyle.compact;
    final inset = _isTabs
        ? AppSpacing.s4
        : compact
        ? AppSpacing.s2
        : 0.0;
    final height = switch (style) {
      AppSegmentedStyle.tabs => _tabsHeight,
      AppSegmentedStyle.segmented => _segmentedHeight,
      AppSegmentedStyle.compact => _compactHeight,
    };
    final base = switch (style) {
      AppSegmentedStyle.tabs => context.text.body,
      AppSegmentedStyle.segmented => context.text.control,
      AppSegmentedStyle.compact => AppTypography.weight(
        context.text.label,
        500,
      ),
    };
    final count = segments.length;

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _isTabs ? null : colors.trackFill,
          borderRadius: AppRadii.pill,
        ),
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedAlign(
                    alignment: Alignment(
                      count == 1 ? 0 : -1 + 2 * index / (count - 1),
                      0,
                    ),
                    duration: AppMotion.control,
                    curve: AppMotion.standardCurve,
                    child: FractionallySizedBox(
                      widthFactor: 1 / count,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceCard,
                          borderRadius: AppRadii.pill,
                          boxShadow: _isTabs
                              ? AppShadows.tabThumb
                              : AppShadows.segmentThumb,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (i, s) in segments.indexed)
                      Expanded(
                        child: _Segment(
                          key: Key('segmented.${s.label}'),
                          label: s.label,
                          active: i == index,
                          base: base,
                          idle: compact
                              ? colors.textTertiary
                              : colors.textSecondary,
                          minHeight: height,
                          onTap: () => onChanged(s.value),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.active,
    required this.base,
    required this.idle,
    required this.minHeight,
    required this.onTap,
  });

  final String label;
  final bool active;
  final TextStyle base;
  final Color idle;
  final double minHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = active
        ? AppTypography.weight(base, 500).copyWith(color: colors.ink)
        : base.copyWith(color: idle);
    return AppPressable(
      onTap: onTap,
      selected: active,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.control,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
