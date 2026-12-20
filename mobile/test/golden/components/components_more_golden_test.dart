import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_colors.dart';
import 'package:keepsake/core/theme/app_spacing.dart';
import 'package:keepsake/core/theme/app_theme.dart';
import 'package:keepsake/core/theme/app_typography.dart';
import 'package:keepsake/core/widgets/app_warning_card.dart';
import 'package:keepsake/core/widgets/cards/app_chapter_list.dart';
import 'package:keepsake/core/widgets/cards/app_checklist.dart';
import 'package:keepsake/core/widgets/cards/app_draft_card.dart';
import 'package:keepsake/core/widgets/cards/app_score_card.dart';
import 'package:keepsake/core/widgets/choices/app_format_card.dart';
import 'package:keepsake/core/widgets/choices/app_layout_tile.dart';
import 'package:keepsake/core/widgets/choices/app_swatch_picker.dart';
import 'package:keepsake/core/widgets/choices/app_type_choice.dart';
import 'package:keepsake/core/widgets/inputs/app_radio_card.dart';
import 'package:keepsake/core/widgets/inputs/app_underline_field.dart';
import 'package:keepsake/core/widgets/tour/app_tour_dialog.dart';
import 'package:keepsake/core/widgets/tour/app_tour_tip.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

/// Phase 3 batch 2: each golden matches `design/components/<name>.png`.
void main() {
  const c = AppColors.light;
  final t = AppTheme.light().extension<AppTypography>()!;
  void noop() {}

  testWidgets('draft_card', (tester) async {
    await componentGolden(
      tester,
      'draft_card',
      AppDraftCard(
        title: 'Detty December',
        meta: '34 photos · 32 pages · edited 2h ago',
        printReady: 0.92,
        shade: c.coverUnstyled,
        onTap: noop,
      ),
      size: const Size(350, 124),
      background: c.surfacePaper,
    );
  });

  testWidgets('score_card', (tester) async {
    await componentGolden(
      tester,
      'score_card',
      const AppScoreCard(
        score: 92,
        title: 'Almost print-ready',
        body: 'Fix 2 things to reach 100% and print with confidence.',
      ),
      size: const Size(358, 94),
      background: c.surfacePaper,
    );
  });

  testWidgets('checklist', (tester) async {
    await componentGolden(
      tester,
      'checklist',
      AppChecklist(
        items: [
          const AppChecklistItem(
            label: '34 photos placed across 32 pages',
            done: true,
          ),
          const AppChecklistItem(label: '4 chapters named', done: true),
          AppChecklistItem(
            label: '2 photos may print blurry',
            done: false,
            actionLabel: 'Swap',
            onAction: noop,
          ),
          AppChecklistItem(
            label: 'Add spine text',
            done: false,
            actionLabel: 'Add',
            onAction: noop,
          ),
        ],
      ),
      size: const Size(350, 168),
      background: c.surfacePaper,
    );
  });

  testWidgets('chapter_list', (tester) async {
    await componentGolden(
      tester,
      'chapter_list',
      const AppChapterList(
        chapters: [
          AppChapter(
            name: 'Landmark Beach, 20 Dec',
            detail: '8 photos',
            state: AppChapterState.done,
          ),
          AppChapter(
            name: 'Friendsmas, Ikoyi',
            detail: '11 photos',
            state: AppChapterState.done,
          ),
          AppChapter(
            name: 'Flytime Fest night',
            detail: '',
            state: AppChapterState.placing,
          ),
          AppChapter(
            name: 'New Year’s Day',
            detail: '9 photos',
            state: AppChapterState.queued,
          ),
        ],
      ),
      size: const Size(342, 226),
      background: c.surfacePaper,
    );
  });

  testWidgets('layout_tiles', (tester) async {
    await componentGolden(
      tester,
      'layout_tiles',
      Row(
        spacing: AppSpacing.s12,
        children: [
          for (final l in AppSpreadLayout.values.take(4))
            AppLayoutTile(
              layout: l,
              selected: l == AppSpreadLayout.gallery,
              onTap: noop,
            ),
        ],
      ),
      size: const Size(340, 99),
      background: c.surfaceSheet,
    );
  });

  testWidgets('format_cards', (tester) async {
    await componentGolden(
      tester,
      'format_cards',
      Row(
        spacing: 14,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppFormatCard(
              title: 'Everyday Softcover',
              subtitle: 'Magazine feel',
              price: '₦28,500',
              selected: false,
              onTap: noop,
            ),
          ),
          Expanded(
            child: AppFormatCard(
              title: 'Linen Hardcover',
              subtitle: '8×8″ coffee table',
              price: '₦45,000',
              selected: true,
              onTap: noop,
            ),
          ),
        ],
      ),
      size: const Size(358, 95),
      background: c.surfacePaper,
    );
  });

  testWidgets('swatches', (tester) async {
    await componentGolden(
      tester,
      'swatches',
      AppSwatchPicker(
        label: 'Cover shade',
        swatches: [
          (name: 'Sand', color: c.coverSand),
          (name: 'Terracotta', color: c.coverTerracotta),
          (name: 'Espresso', color: c.coverEspresso),
          (name: 'Sage', color: c.coverSage),
          (name: 'Charcoal', color: c.coverCharcoal),
        ],
        selected: 2,
        onChanged: (_) {},
      ),
      size: const Size(358, 66),
      background: c.surfacePaper,
    );
  });

  testWidgets('type_choice', (tester) async {
    await componentGolden(
      tester,
      'type_choice',
      AppTypeChoice(
        options: [
          (label: 'Editorial', sample: t.titleXs),
          (label: 'Classic', sample: t.titleXs),
          (label: 'Quiet', sample: AppTypography.weight(t.titleXs, 300)),
        ],
        selected: 0,
        onChanged: (_) {},
      ),
      size: const Size(358, 62),
      background: c.surfacePaper,
    );
  });

  testWidgets('payment_card', (tester) async {
    await componentGolden(
      tester,
      'payment_card',
      AppRadioCard(
        title: 'Card',
        subtitle: 'Visa, Mastercard, Verve',
        selected: true,
        onTap: noop,
        expanded: Column(
          spacing: AppSpacing.s20,
          children: [
            AppUnderlineField(
              label: 'Card number',
              controller: TextEditingController(text: '5399  ••••  ••••  4417'),
            ),
            Row(
              spacing: AppSpacing.s16,
              children: [
                Expanded(
                  child: AppUnderlineField(
                    label: 'Expiry',
                    controller: TextEditingController(text: '08 / 28'),
                  ),
                ),
                Expanded(
                  child: AppUnderlineField(
                    label: 'CVV',
                    controller: TextEditingController(text: '•••'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      size: const Size(358, 211),
      background: c.surfacePaper,
    );
  });

  testWidgets('payment_bank', (tester) async {
    await componentGolden(
      tester,
      'payment_bank',
      AppRadioCard(
        title: 'Bank transfer',
        subtitle: 'Pay into a one-time account number',
        selected: false,
        onTap: noop,
      ),
      size: const Size(358, 70),
      background: c.surfacePaper,
    );
  });

  testWidgets('warning_card', (tester) async {
    await componentGolden(
      tester,
      'warning_card',
      AppWarningCard(
        title: 'This photo may print soft',
        body:
            'It looks like a WhatsApp forward (1280×960). Try the Pair or '
            'Grid layout, or swap in the original.',
        primaryAction: 'Swap photo',
        onPrimary: noop,
        secondaryAction: 'Keep anyway',
        onSecondary: noop,
      ),
      size: const Size(342, 104),
      background: c.surfaceSheet,
    );
  });

  testWidgets('tour_tip', (tester) async {
    await componentGolden(
      tester,
      'tour_tip',
      AppTourTip(
        step: 1,
        steps: 2,
        message: 'Tap photos to add or remove them',
        onSkip: noop,
      ),
      size: const Size(300, 130),
      background: c.scrim,
    );
  });

  testWidgets('tour_prompt', (tester) async {
    await componentGolden(
      tester,
      'tour_prompt',
      AppTourDialog(
        title: 'Quick tour?',
        body:
            'We’ll walk you through a demo book, from photos to delivery. '
            'Nothing is ordered or saved.',
        primaryLabel: 'Show me around',
        onPrimary: noop,
        secondaryLabel: 'No thanks',
        onSecondary: noop,
      ),
      size: const Size(316, 261),
      background: c.scrim,
    );
  });
}
