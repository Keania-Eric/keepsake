import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_colors.dart';
import 'package:keepsake/core/widgets/choices/app_format_card.dart';
import 'package:keepsake/core/widgets/choices/app_layout_tile.dart';
import 'package:keepsake/core/widgets/choices/app_swatch_picker.dart';
import 'package:keepsake/core/widgets/choices/app_type_choice.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('layout tiles report taps and expose selection', (tester) async {
    AppSpreadLayout? picked;
    final row = Wrap(
      spacing: 8,
      children: [
        for (final l in AppSpreadLayout.values)
          AppLayoutTile(
            layout: l,
            size: AppLayoutTileSize.compact,
            selected: l == AppSpreadLayout.gallery,
            onTap: () => picked = l,
          ),
      ],
    );
    await pumpComponent(tester, row);
    await tester.tap(find.byKey(const Key('layoutTile.grid')));
    expect(picked, AppSpreadLayout.grid);
    expect(
      tester.getSemantics(find.byKey(const Key('layoutTile.gallery'))),
      matchesSemantics(
        label: 'Gallery',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    await expectComponentFits(tester, row, height: 260);
  });

  testWidgets('format cards fit side by side', (tester) async {
    await expectComponentFits(
      tester,
      Row(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppFormatCard(
              title: 'Everyday Softcover',
              subtitle: 'Magazine feel',
              price: '₦28,500',
              selected: false,
              onTap: () {},
            ),
          ),
          Expanded(
            child: AppFormatCard(
              title: 'Linen Hardcover',
              subtitle: '8×8″ coffee table',
              price: '₦45,000',
              selected: true,
              onTap: () {},
            ),
          ),
        ],
      ),
      height: 240,
    );
  });

  testWidgets('swatch picker names the chosen shade', (tester) async {
    int? picked;
    const c = AppColors.light;
    final picker = AppSwatchPicker(
      label: 'Cover shade',
      swatches: [
        (name: 'Sand', color: c.coverSand),
        (name: 'Terracotta', color: c.coverTerracotta),
        (name: 'Espresso', color: c.coverEspresso),
        (name: 'Sage', color: c.coverSage),
        (name: 'Charcoal', color: c.coverCharcoal),
      ],
      selected: 2,
      onChanged: (i) => picked = i,
    );
    await pumpComponent(tester, picker);
    expect(find.text('Espresso'), findsOneWidget);
    await tester.tap(find.byKey(const Key('swatch.Sage')));
    expect(picked, 3);
    await expectComponentFits(tester, picker);
  });

  testWidgets('type choice reports the tapped option', (tester) async {
    int? picked;
    final choice = AppTypeChoice(
      options: const [
        (label: 'Editorial', sample: TextStyle()),
        (label: 'Classic', sample: TextStyle()),
        (label: 'Quiet', sample: TextStyle()),
      ],
      selected: 0,
      onChanged: (i) => picked = i,
    );
    await pumpComponent(tester, choice);
    await tester.tap(find.byKey(const Key('typeChoice.Quiet')));
    expect(picked, 2);
    await expectComponentFits(tester, choice);
  });
}
