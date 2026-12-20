import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../name_view_model.dart';

/// 05 title field: Serif 27 on a 1.5 pt Ink underline, counter "14/30" on
/// the same baseline, Return = Done.
class NameTitleField extends StatelessWidget {
  const NameTitleField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onDone,
    this.autofocus = true,
  });

  /// Figma underline weight (78:9550).
  static const underline = 1.5;

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onDone;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: Semantics(
                label: 'Book title',
                child: TextField(
                  key: const Key('name.title'),
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: autofocus,
                  style: text.titleInput,
                  cursorColor: colors.ink,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(NameViewModel.maxTitle),
                  ],
                  // Keep focus on a blank title; the screen decides.
                  onEditingComplete: onDone,
                  decoration: InputDecoration.collapsed(
                    hintText: 'Name your book',
                    hintStyle: text.titleInput.copyWith(
                      color: colors.textDisabled,
                    ),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => Text(
                '${value.text.characters.length}/${NameViewModel.maxTitle}',
                key: const Key('name.counter'),
                style: text.counter.copyWith(color: colors.textFaint),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        SizedBox(
          height: underline,
          child: ColoredBox(color: colors.ink),
        ),
      ],
    );
  }
}
