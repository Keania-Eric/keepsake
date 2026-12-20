import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/checkout.dart';

/// The bill (12): book and delivery lines, then the total in serif.
class TotalsBlock extends StatelessWidget {
  const TotalsBlock({super.key, required this.quote});

  final Quote quote;

  static const _lineGap = AppSpacing.s4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final line = text.fieldLabel.copyWith(color: colors.textSecondary);
    Widget row(String l, String r, TextStyle style, [TextStyle? right]) => Row(
      children: [
        Expanded(child: Text(l, style: style)),
        Text(r, style: right ?? style),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.lineSoft)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          AppSpacing.s14,
          AppSpacing.screenMargin + 1,
          AppSpacing.s16,
        ),
        child: Column(
          key: const Key('delivery.totals'),
          children: [
            row(quote.bookLabel, Formatters.naira(quote.book), line),
            const SizedBox(height: _lineGap),
            row(quote.deliveryLabel, Formatters.naira(quote.delivery), line),
            const SizedBox(height: AppSpacing.s6),
            row(
              'Total',
              Formatters.naira(quote.total),
              text.navTitle,
              text.titleL,
            ),
          ],
        ),
      ),
    );
  }
}
