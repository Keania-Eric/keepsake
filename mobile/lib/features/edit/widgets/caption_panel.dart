import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../data/models/spread.dart';
import '../edit_view_model.dart';
import 'caption_controls.dart';

/// Caption tab (09c; 09i on a Text page): the field, ideas or the
/// heading/short-line switch, Place and Style.
class CaptionPanel extends StatefulWidget {
  const CaptionPanel({super.key, required this.vm, this.autofocus = true});

  final EditViewModel vm;
  final bool autofocus;

  /// Caption ideas for the opening spread [ASSUMPTION: Figma's three].
  static const ideas = ['Lekki, 20 Dec', 'Flytime night'];

  @override
  State<CaptionPanel> createState() => _CaptionPanelState();
}

class _CaptionPanelState extends State<CaptionPanel> {
  late final _controller = TextEditingController(text: widget.vm.captionText);

  static const _rowGap = AppSpacing.s6;
  static const _labelWidth = 68.0;

  /// Figma 09c/09i: field to the first row.
  static const _fieldGap = 9.0;

  /// 09i: Style stays where it sits in 09c (ideas + place rows above it).
  static const _textStyleGap = 45.0;

  @override
  void didUpdateWidget(CaptionPanel old) {
    super.didUpdateWidget(old);
    final t = widget.vm.captionText;
    if (t != _controller.text) _controller.text = t;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final page = vm.page;
    if (page == null) return const SizedBox.shrink();
    final isText = page.layout == PageLayout.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaptionField(
          controller: _controller,
          autofocus: widget.autofocus,
          onChanged: vm.setCaption,
        ),
        const SizedBox(height: _fieldGap),
        if (isText)
          CaptionOptionRow(
            label: 'Editing',
            width: _labelWidth,
            children: [
              for (final (t, l) in [
                (CaptionTarget.heading, 'Heading'),
                (CaptionTarget.shortLine, 'Short line'),
              ])
                CaptionPill(
                  key: Key('edit.target.${t.name}'),
                  label: l,
                  selected: vm.target == t,
                  onTap: () => vm.setTarget(t),
                ),
            ],
          )
        else ...[
          CaptionIdeas(
            onIdea: (s) {
              _controller.text = s;
              vm.setCaption(s);
            },
          ),
          const SizedBox(height: _rowGap),
          CaptionOptionRow(
            label: 'Place',
            width: _labelWidth,
            children: [
              for (final (p, l) in [
                (CaptionPlace.below, 'Below'),
                (CaptionPlace.beside, 'Beside'),
                (CaptionPlace.onPhoto, 'On photo'),
              ])
                CaptionPill(
                  key: Key('edit.place.${p.name}'),
                  label: l,
                  selected: page.place == p,
                  onTap: () => vm.setPlace(p),
                ),
            ],
          ),
        ],
        SizedBox(height: isText ? _textStyleGap : _rowGap),
        CaptionOptionRow(
          label: 'Style',
          width: _labelWidth,
          children: [
            for (final (s, l) in [
              (CaptionStyle.serifItalic, 'Serif italic'),
              (CaptionStyle.cleanSans, 'Clean sans'),
              (CaptionStyle.handwritten, 'Handwritten'),
            ])
              CaptionPill(
                key: Key('edit.style.${s.name}'),
                label: l,
                selected: page.style == s,
                sample: s,
                onTap: () => vm.setStyle(s),
              ),
          ],
        ),
      ],
    );
  }
}
