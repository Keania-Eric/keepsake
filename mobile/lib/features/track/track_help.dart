import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/order.dart';
import 'track_view_model.dart';
import 'widgets/address_sheet.dart';
import 'widgets/help_sheet.dart';
import 'widgets/report_sheet.dart';

/// Opens what the customer picked on 15b: WhatsApp or the dialler outside
/// the app, or the address and report sheets.
Future<void> openHelp(
  BuildContext context,
  TrackViewModel vm,
  Order order,
  HelpAction action,
) async {
  switch (action) {
    case HelpAction.whatsapp:
      final number = vm.contact.whatsapp;
      await _launch(vm, whatsappLink(number, order), 'WhatsApp', number);
    case HelpAction.call:
      final number = vm.contact.phone;
      await _launch(vm, Uri(scheme: 'tel', path: number), 'a call', number);
    case HelpAction.address:
      if (order.delivery case final current?) {
        await showAddressSheet(
          context,
          current: current,
          onSave: vm.changeAddress,
        );
      }
    case HelpAction.report:
      await showReportSheet(context, onSend: vm.report);
  }
}

/// A WhatsApp chat with [number], the order named in the first message.
Uri whatsappLink(String number, Order order) => Uri.https(
  'wa.me',
  '/${number.replaceAll(RegExp(r'[^0-9]'), '')}',
  {'text': 'Hi Keepsake, it’s about ${TrackViewModel.title(order)}.'},
);

/// Opens [uri] outside the app; without an app for it, shows the number.
Future<void> _launch(
  TrackViewModel vm,
  Uri uri,
  String what,
  String number,
) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    opened = false;
  }
  if (!opened) vm.showNotice('Couldn’t open $what. Our number is $number.');
}
