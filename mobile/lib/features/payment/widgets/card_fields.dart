import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/inputs/app_underline_field.dart';

/// Card number, expiry and CVV inside the selected Card option (13).
/// Prefilled with the saved card, as in Figma.
class CardFields extends StatefulWidget {
  const CardFields({super.key});

  @override
  State<CardFields> createState() => _CardFieldsState();
}

class _CardFieldsState extends State<CardFields> {
  final _number = TextEditingController(text: '5399  ••••  ••••  4417');
  final _expiry = TextEditingController(text: '08 / 28');
  final _cvv = TextEditingController(text: '123');

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s20 + 3,
      children: [
        AppUnderlineField(
          key: const Key('payment.cardNumber'),
          label: 'Card number',
          controller: _number,
          keyboardType: TextInputType.number,
        ),
        Row(
          spacing: AppSpacing.s16,
          children: [
            Expanded(
              child: AppUnderlineField(
                key: const Key('payment.expiry'),
                label: 'Expiry',
                controller: _expiry,
                keyboardType: TextInputType.datetime,
              ),
            ),
            Expanded(
              child: AppUnderlineField(
                key: const Key('payment.cvv'),
                label: 'CVV',
                controller: _cvv,
                obscureText: true,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
