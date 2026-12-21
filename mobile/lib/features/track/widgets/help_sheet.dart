import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_sheet_option.dart';
import '../../../data/models/support.dart';

/// What the customer picked on 15b.
enum HelpAction { whatsapp, call, address, report }

/// 15b · How can we help?: WhatsApp, call, change address, report.
Future<HelpAction?> showHelpSheet(
  BuildContext context, {
  required String line,
  required SupportContact contact,
  required bool addressOpen,
}) => showAppSheet<HelpAction>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.screenMargin,
    AppSpacing.s14,
    AppSpacing.screenMargin,
    AppSpacing.s8,
  ),
  builder: (context) =>
      HelpSheet(line: line, contact: contact, addressOpen: addressOpen),
);

class HelpSheet extends StatelessWidget {
  const HelpSheet({
    super.key,
    required this.line,
    required this.contact,
    required this.addressOpen,
  });

  /// "Edition No. 005 · arriving Thursday".
  final String line;
  final SupportContact contact;

  /// Before it ships; afterwards the row is left out (DECISIONS.md).
  final bool addressOpen;

  static const _badge = 36.0;
  static const _icon = 16.0;

  /// Rows that apply: a number staff left empty hides its row.
  List<(HelpAction, String, String, String?)> get rows => [
    if (contact.whatsapp.isNotEmpty)
      (
        HelpAction.whatsapp,
        AppIcons.helpChat,
        'Chat on WhatsApp',
        contact.replyTime,
      ),
    if (contact.phone.isNotEmpty)
      (HelpAction.call, AppIcons.helpCall, 'Call us', contact.hours),
    if (addressOpen)
      (
        HelpAction.address,
        AppIcons.helpHome,
        'Change delivery address',
        'Free until it’s dispatched',
      ),
    (HelpAction.report, AppIcons.helpReport, 'Report a problem', null),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('How can we help?', style: text.helpTitle),
        Text(
          line,
          style: text.fieldLabel.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s10),
        for (final (action, icon, title, sub) in rows)
          AppSheetOption(
            key: Key('track.help.$title'),
            title: title,
            subtitle: sub,
            strongTitle: false,
            leading: Container(
              width: _badge,
              height: _badge,
              decoration: BoxDecoration(
                color: colors.shareTarget,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(icon, width: _icon, height: _icon),
            ),
            onTap: () => Navigator.of(context).pop(action),
          ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
