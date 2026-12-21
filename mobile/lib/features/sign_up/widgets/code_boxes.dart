import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';

/// Six code boxes (I4) over one hidden number field. Filled boxes get a
/// 30% ink edge, the next one an ink edge and caret, the rest a faint edge.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({
    super.key,
    required this.code,
    required this.length,
    required this.onChanged,
    this.enabled = true,
  });

  final String code;
  final int length;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> {
  late final _controller = TextEditingController(text: widget.code);
  final _focus = FocusNode();

  static const _height = 58.0;
  static const _maxBox = 50.0;
  static const _filledAlpha = 0.3;
  static const _caret = Size(2, 24);

  @override
  void didUpdateWidget(CodeBoxes old) {
    super.didUpdateWidget(old);
    if (widget.code != _controller.text) _controller.text = widget.code;
    // Disabling the field while "Checking…" drops its focus; a rejected
    // code re-enables it, and the keyboard should come straight back.
    if (widget.enabled && !old.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final code = widget.code;
    return SizedBox(
      height: _height,
      child: Stack(
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              for (var i = 0; i < widget.length; i++)
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxBox),
                    child: Container(
                      height: _height,
                      decoration: BoxDecoration(
                        color: colors.surfaceCard,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(
                          color: i < code.length
                              ? colors.ink.withValues(alpha: _filledAlpha)
                              : i == code.length
                              ? colors.ink
                              : colors.lineSubtle,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: i < code.length
                          ? Text(code[i], style: text.codeDigit)
                          : i == code.length
                          ? Container(
                              width: _caret.width,
                              height: _caret.height,
                              color: colors.ink,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          // The real field: invisible, covering the boxes so a tap focuses it.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                key: const Key('signUp.codeField'),
                controller: _controller,
                focusNode: _focus,
                enabled: widget.enabled,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                decoration: const InputDecoration.collapsed(hintText: ''),
                onChanged: widget.onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
