import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_colors.dart';
import 'package:keepsake/core/widgets/cards/app_chapter_list.dart';
import 'package:keepsake/core/widgets/cards/app_checklist.dart';
import 'package:keepsake/core/widgets/cards/app_draft_card.dart';
import 'package:keepsake/core/widgets/cards/app_order_status_card.dart';
import 'package:keepsake/core/widgets/cards/app_score_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('draft card taps and fits', (tester) async {
    var taps = 0;
    final card = AppDraftCard(
      title: 'Detty December',
      meta: '86 photos · 32 pages',
      printReady: 0.84,
      shade: AppColors.light.coverTerracotta,
      onTap: () => taps++,
    );
    await pumpComponent(tester, card);
    await tester.tap(find.byKey(const Key('draftCard')));
    expect(taps, 1);
    expect(find.text('84% print-ready'), findsOneWidget);
    await expectComponentFits(tester, card, height: 300);
  });

  testWidgets('order status card fits', (tester) async {
    await expectComponentFits(
      tester,
      AppOrderStatusCard(
        title: 'Lagos to Accra',
        arrival: 'Arrives Thu, 18 Dec',
        stepsDone: 2,
        onTap: () {},
      ),
    );
  });

  testWidgets('score card counts up and fits', (tester) async {
    const card = AppScoreCard(
      score: 92,
      title: 'Ready to print',
      body: 'Two photos may print soft.',
    );
    await pumpComponent(tester, card);
    expect(find.text('92'), findsOneWidget);
    await expectComponentFits(tester, card);
  });

  testWidgets('checklist action fires and rows fit', (tester) async {
    var swaps = 0;
    final list = AppChecklist(
      items: [
        const AppChecklistItem(label: 'Every page is filled', done: true),
        AppChecklistItem(
          label: '2 photos may print soft',
          done: false,
          actionLabel: 'Swap',
          onAction: () => swaps++,
        ),
      ],
    );
    await pumpComponent(tester, list);
    await tester.tap(find.text('Swap'));
    expect(swaps, 1);
    await expectComponentFits(tester, list);
  });

  testWidgets('chapter list shows each state', (tester) async {
    const list = AppChapterList(
      chapters: [
        AppChapter(
          name: 'Arrival',
          detail: '8 photos',
          state: AppChapterState.done,
        ),
        AppChapter(
          name: 'Beach day',
          detail: '',
          state: AppChapterState.placing,
        ),
        AppChapter(
          name: 'New Year’s Eve',
          detail: '',
          state: AppChapterState.queued,
        ),
      ],
    );
    await pumpComponent(tester, list, height: 280);
    expect(find.text('CHAPTERS WE FOUND'), findsOneWidget);
    expect(find.text('8 photos'), findsOneWidget);
    expect(find.text('placing…'), findsOneWidget);
    await expectComponentFits(tester, list, height: 280);
  });
}
