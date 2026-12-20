import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_warning_card.dart';
import '../../../core/widgets/choices/app_layout_tile.dart';
import '../../../data/models/spread.dart';
import '../../tour/tour_layer.dart';
import '../edit_view_model.dart';
import 'caption_row.dart';

/// Layout tab: layout tiles for the selected page, the print warning when
/// a photo may print soft, and the caption row.
class LayoutPanel extends StatelessWidget {
  const LayoutPanel({super.key, required this.vm});

  final EditViewModel vm;

  static const _dividerTop = AppSpacing.s20 - 1;
  static const _cardTop = AppSpacing.s20;

  @override
  Widget build(BuildContext context) {
    final page = vm.page;
    if (page == null) return const SizedBox.shrink();
    final pageOne = vm.onPageOne;
    final layouts = [
      if (pageOne) PageLayout.title,
      PageLayout.fullBleed,
      PageLayout.gallery,
      PageLayout.pair,
      PageLayout.grid,
      PageLayout.text,
    ];
    final size = pageOne ? AppLayoutTileSize.small : AppLayoutTileSize.compact;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TourTarget(
          id: 'edit.layouts',
          child: LayoutBuilder(
            builder: (context, c) {
              final tiles = [
                for (final l in layouts)
                  AppLayoutTile(
                    key: Key('edit.layout.${l.name}'),
                    layout: AppSpreadLayout.values.byName(l.name),
                    label: pageOne && l == PageLayout.fullBleed ? 'Full' : null,
                    size: size,
                    selected: page.layout == l,
                    onTap: () => vm.setLayout(l),
                  ),
              ];
              final natural =
                  size.tile.width * tiles.length +
                  AppSpacing.s4 * (tiles.length - 1);
              // Narrow phones: shrink the row rather than overflow.
              return natural <= c.maxWidth
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: tiles,
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(spacing: AppSpacing.s4, children: tiles),
                    );
            },
          ),
        ),
        if (page.layout != PageLayout.title) ...[
          const SizedBox(height: _dividerTop),
          const _Rule(),
          const SizedBox(height: _cardTop),
          if (page.hasSoftPhoto) ...[
            AppWarningCard(
              key: const Key('edit.warning'),
              title: 'This photo may print soft',
              body:
                  'It looks like a WhatsApp forward (1280×960). Try the Pair '
                  'or Grid layout, or swap in the original.',
              primaryAction: 'Swap photo',
              onPrimary: () => vm.setTab(EditTab.adjust),
              secondaryAction: 'Keep anyway',
              onSecondary: vm.keepAnyway,
            ),
            const SizedBox(height: _dividerTop),
          ],
          CaptionRow(
            text: vm.captionText,
            onTap: () => vm.setTab(EditTab.caption),
          ),
        ],
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSpacing.rule,
    child: ColoredBox(color: context.colors.lineSoft),
  );
}
