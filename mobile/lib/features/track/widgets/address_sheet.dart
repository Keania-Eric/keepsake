import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/inputs/app_form_row.dart';
import '../../../data/models/checkout.dart';

/// 15b › Change delivery address: 12's rows in a sheet (no Figma frame;
/// DECISIONS.md). [onSave] answers with an error to show, or null when
/// saved, which closes the sheet with true.
Future<bool?> showAddressSheet(
  BuildContext context, {
  required DeliveryDetails current,
  required Future<String?> Function(DeliveryDetails to) onSave,
}) => showAppSheet<bool>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.screenMargin,
    AppSpacing.s14,
    AppSpacing.screenMargin,
    AppSpacing.s8,
  ),
  builder: (context) => AddressSheet(current: current, onSave: onSave),
);

class AddressSheet extends StatefulWidget {
  const AddressSheet({super.key, required this.current, required this.onSave});

  final DeliveryDetails current;
  final Future<String?> Function(DeliveryDetails to) onSave;

  @override
  State<AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<AddressSheet> {
  late DeliveryDetails _to = widget.current;
  late final _fields = [
    (
      'name',
      widget.current.isGift ? 'Recipient' : 'Your name',
      TextEditingController(text: widget.current.name),
      TextInputType.name,
    ),
    (
      'phone',
      'Phone',
      TextEditingController(text: widget.current.phone),
      TextInputType.phone,
    ),
    (
      'address',
      'Address',
      TextEditingController(text: widget.current.address),
      TextInputType.streetAddress,
    ),
    (
      'city',
      'City, State',
      TextEditingController(text: widget.current.city),
      TextInputType.text,
    ),
  ];
  bool _saving = false;
  String? _error;

  static const _rowGap = AppSpacing.s12;

  @override
  void dispose() {
    for (final (_, _, c, _) in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _set(String key, String v) => setState(() {
    _error = null;
    _to = switch (key) {
      'name' => _to.copyWith(name: v),
      'phone' => _to.copyWith(phone: v),
      'address' => _to.copyWith(address: v),
      _ => _to.copyWith(city: v),
    };
  });

  bool get _changed =>
      _to.name.trim() != widget.current.name ||
      _to.phone.trim() != widget.current.phone ||
      _to.address.trim() != widget.current.address ||
      _to.city.trim() != widget.current.city;

  Future<void> _save() async {
    setState(() => _saving = true);
    final error = await widget.onSave(_to);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Change delivery address', style: text.helpTitle),
          Text(
            'Free until it’s dispatched. The arrival day stays.',
            style: text.fieldLabel.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s20),
          for (final (key, label, c, type) in _fields) ...[
            AppFormRow(
              key: Key('track.address.$key'),
              label: label,
              controller: c,
              keyboardType: type,
              onChanged: (v) => _set(key, v),
            ),
            const SizedBox(height: _rowGap),
          ],
          if (_error case final e?)
            Text(
              e,
              key: const Key('track.address.error'),
              style: text.caption.copyWith(color: colors.accent),
            ),
          const SizedBox(height: AppSpacing.s12),
          AppButton(
            key: const Key('track.address.save'),
            label: _saving ? 'Saving…' : 'Save address',
            onPressed: !_saving && _changed && _to.complete ? _save : null,
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
