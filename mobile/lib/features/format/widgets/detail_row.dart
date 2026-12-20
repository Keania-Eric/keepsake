import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';

/// Editable row on 08: label left, value, character counter right, hairline
/// below.
class DetailRow extends StatefulWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    required this.maxLength,
    required this.onChanged,
  });

  final String label;
  final String value;
  final int maxLength;
  final ValueChanged<String> onChanged;

  static const minHeight = 43.0;
  static const _valueLeft = 76.0;

  @override
  State<DetailRow> createState() => _DetailRowState();
}

class _DetailRowState extends State<DetailRow> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(DetailRow old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Container(
      constraints: const BoxConstraints(minHeight: DetailRow.minHeight),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.lineSoft)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: DetailRow._valueLeft,
            child: Text(
              widget.label,
              style: text.fieldLabel.copyWith(color: colors.textSecondary),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              style: text.rowValue,
              cursorColor: colors.ink,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s10,
                ),
                semanticCounterText: widget.label,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => Text(
              '${_controller.text.characters.length}/${widget.maxLength}',
              style: text.counter.copyWith(color: colors.textFaint),
            ),
          ),
        ],
      ),
    );
  }
}
