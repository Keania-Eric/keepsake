import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/checkout.dart';

/// 13a · Paying from abroad: the USD amount at today's rate. True to pay.
Future<bool?> showAbroadSheet(BuildContext context, Quote quote) =>
    showAppSheet<bool>(
      context: context,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.s14,
        AppSpacing.screenMargin,
        AppSpacing.s8,
      ),
      builder: (context) => AbroadSheet(quote: quote),
    );

class AbroadSheet extends StatelessWidget {
  const AbroadSheet({super.key, required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    void pay() => Navigator.of(context).pop(true);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'PAYING FROM ABROAD',
          style: text.eyebrow.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(
          Formatters.usd(quote.totalUsd),
          key: const Key('payment.usd'),
          style: text.displayAmountS,
        ),
        Text(
          '≈ ${Formatters.naira(quote.total)} at today’s rate. '
          'Delivered in Nigeria.',
          style: text.fieldLabel.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s18),
        AppButton(
          key: const Key('payment.abroad.pay'),
          label: 'Pay',
          size: AppButtonSize.compact,
          onPressed: pay,
        ),
        const SizedBox(height: AppSpacing.s10),
        AppButton(
          key: const Key('payment.abroad.card'),
          label: 'Pay with a USD card',
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.compact,
          onPressed: pay,
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
