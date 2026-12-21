import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/photo_image.dart';
import '../../../core/widgets/app_idea_chip.dart';
import '../../../core/widgets/book/app_book_thumb.dart';
import '../name_view_model.dart';
import 'name_title_field.dart';

/// 05's scrolling body: eyebrow, live cover, headline, title field, ideas
/// and the automatic subtitle.
class NameContent extends StatelessWidget {
  const NameContent({
    super.key,
    required this.plan,
    required this.title,
    required this.focus,
    required this.autofocus,
    required this.onIdea,
    required this.onDone,
  });

  final NamePlan plan;
  final TextEditingController title;
  final FocusNode focus;
  final bool autofocus;
  final ValueChanged<String> onIdea;
  final VoidCallback onDone;

  // Gaps measured on 05 (390×844); off the 4 pt scale where Figma is.
  static const _eyebrowTop = AppSpacing.s24 + AppSpacing.s4;
  static const _bookTop = AppSpacing.s14;
  static const _headlineTop = AppSpacing.s20;
  static const _fieldTop = AppSpacing.s18;
  static const _sectionGap = AppSpacing.s18;
  static const _chipsTop = AppSpacing.s8;
  static const _subtitleTop = AppSpacing.s16;
  static const _subtitleRule = AppSpacing.s10;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final draft = plan.draft;
    final ideas = plan.ideas;
    const margin = EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: _eyebrowTop),
          Text(
            'YOUR BOOK IS READY',
            textAlign: TextAlign.center,
            style: text.eyebrow.copyWith(color: colors.accent),
          ),
          const SizedBox(height: _bookTop),
          // The back board sits 5 pt right of the cover; centre the cover.
          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: BookFrontGeometry.backOffset,
              ),
              child: ListenableBuilder(
                listenable: title,
                builder: (context, _) => AppBookThumb(
                  key: const Key('name.cover'),
                  geometry: BookFrontGeometry.hero,
                  shade: draft.coverShade,
                  photo: switch (draft.coverPhoto) {
                    final String a => photoImage(a),
                    null => null,
                  },
                  title: title.text.trim(),
                  subtitle: ideas.subtitle,
                ),
              ),
            ),
          ),
          const SizedBox(height: _headlineTop),
          Semantics(
            header: true,
            child: Text(
              'What should we call it?',
              textAlign: TextAlign.center,
              style: text.displayL,
            ),
          ),
          const SizedBox(height: _fieldTop),
          Padding(
            padding: margin,
            child: NameTitleField(
              controller: title,
              focusNode: focus,
              autofocus: autofocus,
              onDone: onDone,
            ),
          ),
          const SizedBox(height: _sectionGap),
          Padding(
            padding: margin,
            child: Text(
              'Ideas from your photos',
              style: text.label.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(height: _chipsTop),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: margin,
            child: Row(
              spacing: AppSpacing.s8,
              children: [
                for (final (i, idea) in ideas.ideas.indexed)
                  AppIdeaChip(
                    key: Key('name.idea.$i'),
                    label: idea,
                    sparkle: i == 0,
                    onTap: () => onIdea(idea),
                  ),
              ],
            ),
          ),
          const SizedBox(height: _subtitleTop),
          Padding(
            padding: margin,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: AppSpacing.s16,
              children: [
                Text(
                  'Subtitle',
                  style: text.label.copyWith(color: colors.textSecondary),
                ),
                Expanded(
                  child: Text(
                    '${ideas.subtitle} (auto)',
                    key: const Key('name.subtitle'),
                    textAlign: TextAlign.end,
                    style: text.body.copyWith(color: colors.textTertiary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: _subtitleRule),
          Padding(
            padding: margin,
            child: SizedBox(
              height: AppSpacing.rule,
              child: ColoredBox(color: colors.lineStrong),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}
