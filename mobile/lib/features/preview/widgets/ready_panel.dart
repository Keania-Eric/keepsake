import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/app_warning_card.dart';

/// 11's lower half: ready chip, "Ready to print?", the consent card and
/// the two ways on.
class ReadyPanel extends StatelessWidget {
  const ReadyPanel({
    super.key,
    required this.confirmed,
    required this.onConfirmed,
    required this.onContinue,
    required this.onEdit,
    this.emptyPage,
    this.onFill,
  });

  final bool confirmed;
  final ValueChanged<bool> onConfirmed;
  final VoidCallback onContinue;
  final VoidCallback onEdit;

  /// First page with an empty photo frame: the book can't be ordered yet.
  final int? emptyPage;
  final VoidCallback? onFill;

  static const _cardMin = 74.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emptyPage case final page?) ...[
          Text('Almost ready', style: text.displayL),
          const SizedBox(height: AppSpacing.s20),
          AppWarningCard(
            key: const Key('preview.emptyFrame'),
            title: 'Page $page has an empty photo frame',
            body: 'It would print blank. Add a photo or remove the page.',
            primaryAction: 'Show me',
            onPrimary: onFill,
          ),
        ] else ...[
          const Align(alignment: Alignment.centerLeft, child: _ReadyChip()),
          const SizedBox(height: AppSpacing.s16),
          Text('Ready to print?', style: text.displayL),
          const SizedBox(height: AppSpacing.s20),
          Semantics(
            toggled: confirmed,
            child: AppPressable(
              key: const Key('preview.confirm'),
              onTap: () => onConfirmed(!confirmed),
              child: Container(
                constraints: const BoxConstraints(minHeight: _cardMin),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16 + 1,
                  AppSpacing.s14,
                  AppSpacing.s16 + 1,
                  AppSpacing.s14,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceGlass,
                  border: Border.all(color: colors.ink),
                  borderRadius: BorderRadius.circular(AppRadii.md + 2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'My cover spelling, spine text and photo crops are '
                        'ready for print.',
                        style: text.body,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    ExcludeSemantics(
                      child: AppSwitch(
                        value: confirmed,
                        onChanged: onConfirmed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s16 + 1),
        AppButton(
          key: const Key('preview.continue'),
          label: 'Looks perfect, continue',
          onPressed: emptyPage == null ? onContinue : null,
        ),
        AppPressable(
          key: const Key('preview.edit'),
          onTap: onEdit,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
            child: Center(
              child: Text(
                'Go back and edit',
                style: text.bodyS.copyWith(color: colors.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ink pill, white check, "100% print-ready".
class _ReadyChip extends StatelessWidget {
  const _ReadyChip();

  static const _height = 26.0;
  static const _check = Size(10, 8);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.ink,
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [
          SvgPicture.asset(
            AppIcons.checkSmall,
            width: _check.width,
            height: _check.height,
          ),
          Text(
            '100% print-ready',
            style: context.text.bodyXs.copyWith(color: colors.surfaceCard),
          ),
        ],
      ),
    );
  }
}
