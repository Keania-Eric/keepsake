import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/inputs/app_form_row.dart';
import '../../../data/models/checkout.dart';
import 'gift_note_card.dart';

/// The four address rows and, for a gift, the note. Keyed by who it's for,
/// so each form keeps its own text.
class DeliveryForm extends StatefulWidget {
  const DeliveryForm({
    super.key,
    required this.details,
    required this.maxNote,
    required this.onChanged,
  });

  final DeliveryDetails details;
  final int maxNote;
  final void Function(DeliveryDetails Function(DeliveryDetails d)) onChanged;

  @override
  State<DeliveryForm> createState() => _DeliveryFormState();
}

class _DeliveryFormState extends State<DeliveryForm> {
  late final _name = TextEditingController(text: widget.details.name);
  late final _phone = TextEditingController(text: widget.details.phone);
  late final _address = TextEditingController(text: widget.details.address);
  late final _city = TextEditingController(text: widget.details.city);
  late final _note = TextEditingController(text: widget.details.note);

  static const _rowGap = AppSpacing.s2 / 2;
  static const _eyebrowGap = AppSpacing.s10 + 1;
  static const _noteInset = EdgeInsets.only(
    left: AppSpacing.s24,
    right: AppSpacing.s24 + 5,
  );

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _city, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gift = widget.details.isGift;
    final change = widget.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (key, label, c, type, set) in [
          (
            'name',
            gift ? 'Recipient' : 'Your name',
            _name,
            TextInputType.name,
            (String v) => change((d) => d.copyWith(name: v)),
          ),
          (
            'phone',
            'Phone',
            _phone,
            TextInputType.phone,
            (String v) => change((d) => d.copyWith(phone: v)),
          ),
          (
            'address',
            'Address',
            _address,
            TextInputType.streetAddress,
            (String v) => change((d) => d.copyWith(address: v)),
          ),
          (
            'city',
            'City, State',
            _city,
            TextInputType.text,
            (String v) => change((d) => d.copyWith(city: v)),
          ),
        ]) ...[
          AppFormRow(
            key: Key('delivery.$key'),
            label: label,
            controller: c,
            keyboardType: type,
            onChanged: set,
            textInputAction: key == 'city'
                ? TextInputAction.done
                : TextInputAction.next,
          ),
          const SizedBox(height: _rowGap),
        ],
        if (gift) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            'GIFT NOTE',
            style: context.text.eyebrow.copyWith(color: colors.textFaint),
          ),
          const SizedBox(height: _eyebrowGap),
          Padding(
            padding: _noteInset,
            child: GiftNoteCard(
              controller: _note,
              max: widget.maxNote,
              onChanged: (v) => change((d) => d.copyWith(note: v)),
            ),
          ),
        ],
      ],
    );
  }
}
