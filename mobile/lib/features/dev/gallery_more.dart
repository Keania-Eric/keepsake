import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_bin.dart';
import '../../core/widgets/app_photo_slot.dart';
import '../../core/widgets/app_sheet_option.dart';
import '../../core/widgets/app_warning_card.dart';
import '../../core/widgets/cards/app_chapter_list.dart';
import '../../core/widgets/cards/app_checklist.dart';
import '../../core/widgets/cards/app_draft_card.dart';
import '../../core/widgets/cards/app_order_status_card.dart';
import '../../core/widgets/cards/app_score_card.dart';
import '../../core/widgets/choices/app_format_card.dart';
import '../../core/widgets/choices/app_layout_tile.dart';
import '../../core/widgets/choices/app_swatch_picker.dart';
import '../../core/widgets/choices/app_type_choice.dart';
import '../../core/widgets/inputs/app_phone_field.dart';
import '../../core/widgets/inputs/app_radio_card.dart';
import '../../core/widgets/inputs/app_underline_field.dart';
import '../../core/widgets/tour/app_tour_dialog.dart';
import '../../core/widgets/tour/app_tour_tip.dart';

/// Gallery section label.
class GalleryLabel extends StatelessWidget {
  const GalleryLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s32,
        bottom: AppSpacing.s12,
      ),
      child: Text(
        text.toUpperCase(),
        style: context.text.eyebrow.copyWith(
          color: context.colors.textTertiary,
        ),
      ),
    );
  }
}

/// Phase 3 batch 2 components for the dev gallery.
class GalleryMore extends StatefulWidget {
  const GalleryMore({super.key});

  @override
  State<GalleryMore> createState() => _GalleryMoreState();
}

class _GalleryMoreState extends State<GalleryMore> {
  AppSpreadLayout _layout = AppSpreadLayout.gallery;
  int _format = 1;
  int _shade = 2;
  int _type = 0;
  bool _card = true;
  bool _binActive = false;

  void _noop() {}

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GalleryLabel('Cards'),
        AppDraftCard(
          title: 'Detty December',
          meta: '86 photos · 32 pages',
          printReady: 0.84,
          shade: colors.coverTerracotta,
          onTap: _noop,
        ),
        const SizedBox(height: AppSpacing.s12),
        AppOrderStatusCard(
          title: 'Lagos to Accra',
          arrival: 'Arrives Thu, 18 Dec',
          stepsDone: 2,
          onTap: _noop,
        ),
        const SizedBox(height: AppSpacing.s12),
        const AppScoreCard(
          score: 92,
          title: 'Ready to print',
          body: 'Two photos may print soft.',
        ),
        const SizedBox(height: AppSpacing.s16),
        AppChecklist(
          items: [
            const AppChecklistItem(label: 'Every page is filled', done: true),
            AppChecklistItem(
              label: '2 photos may print soft',
              done: false,
              actionLabel: 'Swap',
              onAction: _noop,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        const AppChapterList(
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
        ),
        const GalleryLabel('Warnings'),
        AppWarningCard(
          title: 'This photo may print soft',
          body:
              'It looks like a WhatsApp forward (1280×960). Try the Pair or '
              'Grid layout, or swap it for the original.',
          primaryAction: 'Swap photo',
          onPrimary: _noop,
          secondaryAction: 'Keep anyway',
          onSecondary: _noop,
        ),
        const SizedBox(height: AppSpacing.s12),
        const Align(
          alignment: Alignment.centerLeft,
          child: AppPhotoBadge(label: 'May print soft'),
        ),
        const GalleryLabel('Choices'),
        Wrap(
          spacing: AppSpacing.s12,
          children: [
            for (final l in AppSpreadLayout.values)
              AppLayoutTile(
                layout: l,
                size: AppLayoutTileSize.compact,
                selected: l == _layout,
                onTap: () => setState(() => _layout = l),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        Row(
          spacing: AppSpacing.s12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, f) in const [
              ('Everyday Softcover', 'Magazine feel', '₦28,500'),
              ('Linen Hardcover', '8×8″ coffee table', '₦45,000'),
            ].indexed)
              Expanded(
                child: AppFormatCard(
                  title: f.$1,
                  subtitle: f.$2,
                  price: f.$3,
                  selected: i == _format,
                  onTap: () => setState(() => _format = i),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        AppSwatchPicker(
          label: 'Cover shade',
          swatches: [
            (name: 'Sand', color: colors.coverSand),
            (name: 'Terracotta', color: colors.coverTerracotta),
            (name: 'Espresso', color: colors.coverEspresso),
            (name: 'Sage', color: colors.coverSage),
            (name: 'Charcoal', color: colors.coverCharcoal),
          ],
          selected: _shade,
          onChanged: (i) => setState(() => _shade = i),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppTypeChoice(
          options: [
            (label: 'Editorial', sample: text.titleXs),
            (label: 'Classic', sample: text.titleXs),
            (label: 'Quiet', sample: AppTypography.weight(text.titleS, 300)),
          ],
          selected: _type,
          onChanged: (i) => setState(() => _type = i),
        ),
        const GalleryLabel('Inputs'),
        const AppPhoneField(),
        const SizedBox(height: AppSpacing.s12),
        AppRadioCard(
          title: 'Card',
          subtitle: 'Visa, Mastercard, Verve',
          selected: _card,
          onTap: () => setState(() => _card = true),
          expanded: const Column(
            spacing: AppSpacing.s20,
            children: [
              AppUnderlineField(label: 'Card number'),
              Row(
                spacing: AppSpacing.s16,
                children: [
                  Expanded(child: AppUnderlineField(label: 'Expiry')),
                  Expanded(
                    child: AppUnderlineField(label: 'CVV', obscureText: true),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppRadioCard(
          title: 'Bank transfer',
          subtitle: 'Pay into a one-time account number',
          selected: !_card,
          onTap: () => setState(() => _card = false),
        ),
        const GalleryLabel('Pages'),
        Row(
          spacing: AppSpacing.s24,
          children: [
            SizedBox.square(
              dimension: AppBin.size,
              child: AppPhotoSlot(onTap: _noop),
            ),
            GestureDetector(
              onTap: () => setState(() => _binActive = !_binActive),
              child: AppBin(
                state: _binActive ? AppBinState.active : AppBinState.idle,
              ),
            ),
            AppAvatar(initials: 'TA', onTap: _noop),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        AppSheetOption(
          title: 'Only page 5',
          subtitle: 'Left page. Later pages move back one.',
          onTap: _noop,
        ),
        AppSheetOption(
          title: 'Both pages 5–6',
          subtitle: 'Removes the spread. Your book gets 2 pages shorter.',
          destructive: true,
          onTap: _noop,
        ),
        const AppSheetOption(
          title: 'Both pages 5–6',
          subtitle: 'Books need at least 24 pages',
          destructive: true,
          onTap: null,
        ),
        const GalleryLabel('Tour'),
        Center(
          child: AppTourTip(
            step: 1,
            steps: 2,
            message: 'Tap photos to add or remove them',
            onSkip: _noop,
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        Center(
          child: AppTourDialog(
            title: 'Quick tour?',
            body:
                'We’ll walk you through a demo book, from photos to delivery. '
                'Nothing is ordered or saved.',
            primaryLabel: 'Show me around',
            onPrimary: _noop,
            secondaryLabel: 'No thanks',
            onSecondary: _noop,
          ),
        ),
      ],
    );
  }
}
