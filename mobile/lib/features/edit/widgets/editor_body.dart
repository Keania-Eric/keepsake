import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/spread.dart';
import '../../tour/tour_controller.dart';
import '../../tour/tour_layer.dart';
import '../edit_view_model.dart';
import 'adjust_panel.dart';
import 'caption_panel.dart';
import 'layout_panel.dart';
import 'spread_canvas.dart';

// The editor under the nav bar (09–09l): spread pager, helper, tab sheet.
class EditorBody extends StatelessWidget {
  const EditorBody({
    super.key,
    required this.vm,
    required this.keyboard,
    required this.onEmpty,
    required this.autofocusCaption,
  });

  final EditViewModel vm;
  final bool keyboard;
  final ValueChanged<int> onEmpty;
  final bool autofocusCaption;

  static const _eyebrowTop = AppSpacing.s12;
  static const _spreadTop = AppSpacing.s16;
  static const _cropSpreadTop = AppSpacing.s20 + 2;
  static const _helperTop = AppSpacing.s14 + 1;

  /// 09b: the crop handles hang below the spread, so the helper and the
  /// sheet sit lower.
  static const _cropHelperTop = AppSpacing.s32;
  static const _cropSheetTop = 28.0;
  static const _sheetTop = AppSpacing.s24;
  static const _tabsInset = 3.0;

  /// Tabs to panel, per Figma 09 / 09b / 09c. The zoom row's 44 pt touch
  /// box takes up most of 09b's gap.
  static double _panelTop(EditTab tab) => switch (tab) {
    EditTab.layout => AppSpacing.s24 - _tabsInset,
    EditTab.adjust => AppSpacing.s6,
    EditTab.caption => AppSpacing.s8,
  };

  String _helper() {
    final s = vm.spread;
    if (s == null) return '';
    if (vm.tab == EditTab.adjust) {
      return 'Pinch to zoom, drag to move. Keep faces inside the dashed line.';
    }
    final pages = '${s.number}–${s.number + 1} of ${vm.pageCount}';
    if (vm.onPageOne) {
      return s.left.layout == PageLayout.title
          ? 'Page 1 is your title page · pick a layout to add photos'
          : 'Page 1 · tap Title to bring back the title page';
    }
    if (vm.index == 0) return '$pages · left page is your title page';
    return 'Tap a photo to edit it · $pages · swipe for more';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final s = vm.spread;
    if (s == null) return const SizedBox.shrink();
    final cropping = vm.tab == EditTab.adjust;
    final spreadWidth =
        MediaQuery.sizeOf(context).width - AppPage.spreadMargin * 2;
    final spreadHeight = spreadWidth / AppPage.spread.aspectRatio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!keyboard && !cropping) ...[
          const SizedBox(height: _eyebrowTop),
          Text(
            s.chapter,
            key: const Key('edit.chapter'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.eyebrow.copyWith(color: colors.textFaint),
          ),
        ],
        SizedBox(
          height: keyboard
              ? 0
              : cropping
              ? _cropSpreadTop
              : _spreadTop,
        ),
        SizedBox(
          height: spreadHeight,
          child: TourTarget(
            id: 'edit.pager',
            advanceOnTap: false,
            child: SpreadPager(vm: vm, onEmpty: onEmpty),
          ),
        ),
        if (!keyboard) ...[
          SizedBox(height: cropping ? _cropHelperTop : _helperTop),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppPage.spreadMargin,
            ),
            child: Text(
              _helper(),
              key: const Key('edit.helper'),
              textAlign: TextAlign.center,
              style: (cropping ? text.bodyXs : text.fieldLabel).copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
        SizedBox(
          height: keyboard
              ? AppSpacing.s6
              : cropping
              ? _cropSheetTop
              : _sheetTop,
        ),
        Expanded(
          child: AppSheet(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.s16,
              AppSpacing.screenMargin,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _tabsInset),
                  // T2 steps 4 and 5 both spotlight the tabs.
                  child: TourTarget(
                    id: 'edit.tab.Caption',
                    advanceOnTap: false,
                    child: TourTarget(
                      id: 'edit.tab.Layout',
                      advanceOnTap: false,
                      child: AppSegmentedControl<EditTab>(
                        key: const Key('edit.tabs'),
                        segments: const [
                          (value: EditTab.layout, label: 'Layout'),
                          (value: EditTab.adjust, label: 'Adjust'),
                          (value: EditTab.caption, label: 'Caption'),
                        ],
                        selected: vm.tab,
                        onChanged: (t) {
                          vm.setTab(t);
                          context.read<TourController>().reached(
                            t == EditTab.caption
                                ? 'edit.tab.Caption'
                                : 'edit.tab.Layout',
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: _panelTop(vm.tab)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s24),
                    child: switch (vm.tab) {
                      EditTab.layout => LayoutPanel(vm: vm),
                      EditTab.adjust => AdjustPanel(vm: vm),
                      EditTab.caption => CaptionPanel(
                        vm: vm,
                        autofocus: autofocusCaption,
                      ),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
