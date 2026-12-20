import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';

/// 08's footer: live price and shipping line, compact Continue button.
class FormatFooter extends StatelessWidget {
  const FormatFooter({
    super.key,
    required this.price,
    required this.meta,
    required this.onContinue,
  });

  final String price;
  final String meta;
  final VoidCallback? onContinue;

  static const _buttonWidth = 160.0;
  static const _top = 11.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSheet,
        border: Border(top: BorderSide(color: colors.lineSoft)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          _top,
          AppSpacing.screenMargin,
          safeBottom + AppSpacing.s24,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    price,
                    key: const Key('format.price'),
                    style: text.priceL,
                  ),
                  Text(
                    meta,
                    style: text.bodyXs.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _buttonWidth),
              child: AppButton(
                key: const Key('format.continue'),
                label: 'Continue',
                size: AppButtonSize.compact,
                onPressed: onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
