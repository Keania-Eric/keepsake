import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';

/// Gift note (12): a warm card set slightly askew, serif italic, n/200.
class GiftNoteCard extends StatelessWidget {
  const GiftNoteCard({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.max,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int max;

  static const _tilt = -0.0262;
  static const _minHeight = 134.0;
  static const _inset = EdgeInsets.fromLTRB(23, 25, 18, 10);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Transform.rotate(
      angle: _tilt,
      child: Container(
        constraints: const BoxConstraints(minHeight: _minHeight),
        padding: _inset,
        decoration: BoxDecoration(
          color: colors.notePaper,
          boxShadow: AppShadows.giftNote,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('delivery.note'),
              controller: controller,
              onChanged: onChanged,
              maxLines: null,
              minLines: 3,
              style: text.giftNote,
              cursorColor: colors.ink,
              inputFormatters: [LengthLimitingTextInputFormatter(max)],
              decoration: InputDecoration.collapsed(
                hintText: 'Write a note to go in the box',
                hintStyle: text.giftNote.copyWith(color: colors.textFaint),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Align(
              alignment: Alignment.centerRight,
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Text(
                  '${controller.text.characters.length}/$max',
                  style: text.micro.copyWith(color: colors.textFaint),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
