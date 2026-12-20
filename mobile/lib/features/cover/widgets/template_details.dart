import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../data/models/cover_design.dart';
import '../cover_view_model.dart';

/// Template name, blurb, and either the finish chips or (Photo wrap) the
/// Full photo / Above title switch.
class TemplateDetails extends StatelessWidget {
  const TemplateDetails({
    super.key,
    required this.design,
    required this.onMode,
  });

  final CoverDesign design;
  final ValueChanged<PhotoWrapMode> onMode;

  /// Figma: block runs 520–624 whatever the template.
  static const minHeight = 104.0;

  /// Figma's blurb boxes: 294 pt (07), one 301 pt line on Photo wrap (07b).
  static const _blurbWidth = 294.0;
  static const _wrapBlurbWidth = 302.0;
  static const _switchWidth = 248.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final copy = CoverViewModel.copy[design.template];
    final isWrap = design.template == CoverTemplate.photoWrap;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.control,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: Column(
          key: ValueKey(design.template),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(design.template.label, style: text.displayXs),
            const SizedBox(height: AppSpacing.s8 - 1),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWrap ? _wrapBlurbWidth : _blurbWidth,
              ),
              child: Text(
                copy?.blurb ?? '',
                textAlign: TextAlign.center,
                style: text.labelLoose.copyWith(color: colors.textSecondary),
              ),
            ),
            if (isWrap) ...[
              const SizedBox(height: AppSpacing.s8),
              SizedBox(
                width: _switchWidth,
                child: AppSegmentedControl<PhotoWrapMode>(
                  key: const Key('cover.wrapMode'),
                  style: AppSegmentedStyle.compact,
                  segments: const [
                    (value: PhotoWrapMode.fullPhoto, label: 'Full photo'),
                    (value: PhotoWrapMode.aboveTitle, label: 'Above title'),
                  ],
                  selected: design.wrapMode,
                  onChanged: onMode,
                ),
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.s8 - 1),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.s6,
                runSpacing: AppSpacing.s6,
                children: [
                  for (final f in copy?.finish ?? const <String>[])
                    _FinishChip(f),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Read-only fact about a template: 25 pt outlined pill.
class _FinishChip extends StatelessWidget {
  const _FinishChip(this.label);

  final String label;

  static const _height = 25.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
      decoration: BoxDecoration(
        border: Border.all(color: colors.lineSubtle),
        borderRadius: AppRadii.pill,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          label,
          style: context.text.label.copyWith(color: colors.textMuted),
        ),
      ),
    );
  }
}
