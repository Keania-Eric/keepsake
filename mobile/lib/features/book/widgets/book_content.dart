import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/book/app_book_thumb.dart';
import '../../../core/widgets/cards/app_checklist.dart';
import '../../../core/widgets/cards/app_score_card.dart';
import '../book_view_model.dart';
import 'chapter_strip.dart';

/// 06's scrolling body between the nav bar and the primary button.
class BookContent extends StatelessWidget {
  const BookContent({
    super.key,
    required this.summary,
    required this.onSwap,
    required this.onAddSpine,
    required this.onSpread,
    required this.onFill,
  });

  final BookSummary summary;
  final VoidCallback onSwap;
  final VoidCallback onAddSpine;
  final ValueChanged<int> onSpread;

  /// Opens all pages to fill or remove empty photo frames.
  final VoidCallback onFill;

  // Gaps and margins measured on 06 (390×844). The score card sits 16 from
  // the edges and the checklist 20, as drawn.
  static const _coverTop = AppSpacing.s24 + AppSpacing.s4;
  static const _cardTop = AppSpacing.s32 + AppSpacing.s4;
  static const _cardMargin = AppSpacing.s16;
  static const _listTop = AppSpacing.s16;
  static const _listMargin = AppSpacing.s20;
  static const _stripTop = AppSpacing.s10;

  @override
  Widget build(BuildContext context) {
    final draft = summary.draft;
    final check = summary.check;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: _coverTop),
          // The back board sits 5 pt right of the cover; centre the cover.
          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: BookFrontGeometry.backOffset,
              ),
              child: AppBookThumb(
                key: const Key('book.cover'),
                geometry: BookFrontGeometry.large,
                shade: draft.coverShade,
                photo: switch (draft.coverPhoto) {
                  final String a => photoImage(a),
                  null => null,
                },
                title: draft.title,
                subtitle: draft.subtitle,
              ),
            ),
          ),
          const SizedBox(height: _cardTop),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _cardMargin),
            child: AppScoreCard(
              key: const Key('book.score'),
              score: check.score,
              title: BookViewModel.headline(check),
              body: BookViewModel.nudge(check),
            ),
          ),
          const SizedBox(height: _listTop),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _listMargin),
            child: AppChecklist(
              items: [
                AppChecklistItem(
                  label:
                      '${check.photoCount} photos placed across '
                      '${check.pageCount} pages',
                  done: true,
                ),
                AppChecklistItem(
                  label: '${check.chapterCount} chapters named',
                  done: true,
                ),
                if (check.emptySlots > 0)
                  AppChecklistItem(
                    label:
                        '${check.emptySlots} empty photo '
                        '${check.emptySlots == 1 ? 'frame' : 'frames'}',
                    done: false,
                    actionLabel: 'Fill',
                    onAction: onFill,
                  ),
                if (check.blurryCount > 0)
                  AppChecklistItem(
                    label:
                        '${check.blurryCount} '
                        '${check.blurryCount == 1 ? 'photo' : 'photos'} '
                        'may print blurry',
                    done: false,
                    actionLabel: 'Swap',
                    onAction: onSwap,
                  )
                else
                  const AppChecklistItem(
                    label: 'Every photo prints sharp',
                    done: true,
                  ),
                if (check.needsSpineText)
                  AppChecklistItem(
                    label: 'Add spine text',
                    done: false,
                    actionLabel: 'Add',
                    onAction: onAddSpine,
                  )
                else
                  const AppChecklistItem(label: 'Spine text added', done: true),
              ],
            ),
          ),
          const SizedBox(height: _stripTop),
          ChapterStrip(spreads: check.spreads, onTap: onSpread),
        ],
      ),
    );
  }
}
