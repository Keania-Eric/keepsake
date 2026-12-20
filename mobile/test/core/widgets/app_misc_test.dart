import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_avatar.dart';
import 'package:keepsake/core/widgets/app_bin.dart';
import 'package:keepsake/core/widgets/app_photo_slot.dart';
import 'package:keepsake/core/widgets/app_sheet_option.dart';
import 'package:keepsake/core/widgets/app_warning_card.dart';
import 'package:keepsake/core/widgets/inputs/app_phone_field.dart';
import 'package:keepsake/core/widgets/inputs/app_radio_card.dart';
import 'package:keepsake/core/widgets/inputs/app_underline_field.dart';
import 'package:keepsake/core/widgets/tour/app_tour_dialog.dart';
import 'package:keepsake/core/widgets/tour/app_tour_tip.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('warning card actions fire and it fits', (tester) async {
    final hits = <String>[];
    final card = AppWarningCard(
      title: 'This photo may print soft',
      body: 'It looks like a WhatsApp forward (1280×960).',
      primaryAction: 'Swap photo',
      onPrimary: () => hits.add('swap'),
      secondaryAction: 'Keep anyway',
      onSecondary: () => hits.add('keep'),
    );
    await pumpComponent(tester, card);
    await tester.tap(find.text('Swap photo'));
    await tester.tap(find.text('Keep anyway'));
    expect(hits, ['swap', 'keep']);
    await expectComponentFits(tester, card, height: 280);
  });

  testWidgets('phone field keeps at most 10 digits', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpComponent(tester, AppPhoneField(controller: controller));
    await tester.enterText(
      find.byKey(const Key('phoneField.input')),
      '81a20 0011 2299',
    );
    expect(controller.text, '8120001122');
    expect(find.text('+234'), findsOneWidget);
    await expectComponentFits(tester, const AppPhoneField());
  });

  testWidgets('radio card reveals its fields only when selected', (
    tester,
  ) async {
    Widget card(bool selected) => AppRadioCard(
      title: 'Card',
      subtitle: 'Visa, Mastercard, Verve',
      selected: selected,
      onTap: () {},
      expanded: AppUnderlineField(
        label: 'Card number',
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
    );
    await pumpComponent(tester, card(false));
    expect(find.text('Card number'), findsNothing);
    await pumpComponent(tester, card(true));
    expect(find.text('Card number'), findsOneWidget);
    await expectComponentFits(tester, card(true), height: 260);
  });

  testWidgets('sheet option is inert when disabled', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      Column(
        children: [
          AppSheetOption(title: 'Only page 5', onTap: () => taps++),
          const AppSheetOption(
            title: 'Both pages 5–6',
            subtitle: 'Books need at least 24 pages',
            destructive: true,
            onTap: null,
          ),
        ],
      ),
    );
    await tester.tap(find.text('Only page 5'));
    await tester.tap(find.text('Both pages 5–6'));
    expect(taps, 1);
  });

  testWidgets('slot, bin and avatar are labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      Row(
        children: [
          SizedBox.square(
            dimension: AppBin.size,
            child: AppPhotoSlot(onTap: () {}),
          ),
          const AppBin(state: AppBinState.active),
          AppAvatar(initials: 'TA', onTap: () {}),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    expect(find.bySemanticsLabel('Remove pages'), findsOneWidget);
    expect(find.bySemanticsLabel('Account'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tour tip and dialog fire their actions and fit', (tester) async {
    final hits = <String>[];
    final tip = AppTourTip(
      step: 1,
      steps: 2,
      message: 'Tap photos to add or remove them',
      onSkip: () => hits.add('skip'),
    );
    await pumpComponent(tester, tip);
    expect(find.text('STEP 1 OF 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tour.skip')));
    final dialog = AppTourDialog(
      title: 'Quick tour?',
      body:
          'We’ll walk you through a demo book, from photos to delivery. '
          'Nothing is ordered or saved.',
      primaryLabel: 'Show me around',
      onPrimary: () => hits.add('go'),
      secondaryLabel: 'No thanks',
      onSecondary: () => hits.add('no'),
    );
    await pumpComponent(tester, dialog, height: 340);
    await tester.tap(find.byKey(const Key('tour.primary')));
    await tester.tap(find.byKey(const Key('tour.secondary')));
    expect(hits, ['skip', 'go', 'no']);
    await expectComponentFits(tester, tip, height: 260);
    await expectComponentFits(tester, dialog, height: 380);
  });
}
