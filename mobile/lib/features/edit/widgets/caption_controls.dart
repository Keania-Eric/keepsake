import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_page.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../data/models/spread.dart';
import '../edit_view_model.dart';
import 'caption_panel.dart';

// Controls of the Caption tab (09c/09i).
class CaptionField extends StatelessWidget {
  const CaptionField({
    super.key,
    required this.controller,
    required this.autofocus,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String> onChanged;

  static const _height = 56.0;
  static const _inset = 15.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border.all(color: colors.ink),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _inset,
              AppSpacing.s14,
              AppSpacing.s40 + AppSpacing.s8,
              AppSpacing.s14,
            ),
            child: TextField(
              key: const Key('edit.captionField'),
              controller: controller,
              autofocus: autofocus,
              onChanged: onChanged,
              style: text.captionInput,
              cursorColor: colors.ink,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(EditViewModel.maxCaption),
              ],
              decoration: InputDecoration.collapsed(
                hintText: 'Add a caption',
                hintStyle: text.captionInput.copyWith(color: colors.textFaint),
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.s8 + 1,
            right: AppSpacing.s12,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Text(
                '${controller.text.characters.length}/'
                '${EditViewModel.maxCaption}',
                style: text.counter.copyWith(color: colors.textFaint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CaptionIdeas extends StatelessWidget {
  const CaptionIdeas({super.key, required this.onIdea});

  final ValueChanged<String> onIdea;

  static const _height = 30.0;
  static const _sparkle = 11.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return SizedBox(
      height: _height + 2,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Row(
              children: [
                SvgPicture.asset(
                  AppIcons.sparkle,
                  width: _sparkle,
                  height: _sparkle,
                  colorFilter: ColorFilter.mode(colors.accent, BlendMode.srcIn),
                ),
                const SizedBox(width: AppSpacing.s4),
                Text('Ideas', style: text.chip.copyWith(color: colors.accent)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          for (final (i, idea) in [...CaptionPanel.ideas, ''].indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.s8),
            AppPressable(
              key: Key('edit.idea.$i'),
              onTap: () => onIdea(idea),
              child: Container(
                height: _height,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s10 + 1,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadii.thumb),
                ),
                child: Text(
                  idea.isEmpty ? 'No caption' : idea,
                  style: text.chip,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CaptionOptionRow extends StatelessWidget {
  const CaptionOptionRow({
    super.key,
    required this.label,
    required this.width,
    required this.children,
  });

  final String label;
  final double width;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        SizedBox(
          width: width,
          child: Text(
            label,
            style: context.text.fieldLabel.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        // Figma lets the pills run into the right margin (09c Style).
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              alignment: Alignment.centerLeft,
              maxWidth: c.maxWidth + AppSpacing.screenMargin,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final (i, child) in children.indexed) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.s6),
                      child,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ink-filled when selected, white with a hairline otherwise.
class CaptionPill extends StatelessWidget {
  const CaptionPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.sample,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Shows the label in this caption style.
  final CaptionStyle? sample;

  static const _height = 32.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final fg = selected ? colors.surfaceCard : colors.ink;
    final style = switch (sample) {
      CaptionStyle.serifItalic => AppPage.caption(
        CaptionStyle.serifItalic,
        text.chip.fontSize ?? AppSpacing.s14,
        fg,
      ),
      CaptionStyle.handwritten => AppPage.handwrittenSample.copyWith(color: fg),
      _ => text.chip.copyWith(color: fg),
    };
    return AppPressable(
      onTap: onTap,
      selected: selected,
      child: Container(
        constraints: const BoxConstraints(minHeight: _height),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        decoration: BoxDecoration(
          color: selected ? colors.ink : colors.surfaceCard,
          border: Border.all(color: selected ? colors.ink : colors.lineStrong),
          borderRadius: AppRadii.pill,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(label, style: style),
        ),
      ),
    );
  }
}
