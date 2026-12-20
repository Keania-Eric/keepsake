import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_sheet_option.dart';

/// 15b · How can we help?: WhatsApp, call, change address, report.
/// Returns the chosen row's label.
Future<String?> showHelpSheet(BuildContext context, {required String line}) =>
    showAppSheet<String>(
      context: context,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.s14,
        AppSpacing.screenMargin,
        AppSpacing.s8,
      ),
      builder: (context) => HelpSheet(line: line),
    );

class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key, required this.line});

  /// "Edition No. 005 · arriving Thursday".
  final String line;

  static const rows = [
    (AppIcons.helpChat, 'Chat on WhatsApp', 'Usually replies in 5 minutes'),
    (AppIcons.helpCall, 'Call us', '8am–8pm, every day'),
    (
      AppIcons.helpHome,
      'Change delivery address',
      'Free until it’s dispatched',
    ),
    (AppIcons.helpReport, 'Report a problem', null),
  ];

  static const _badge = 36.0;
  static const _icon = 16.0;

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
        for (final (icon, title, sub) in rows)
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
            onTap: () => Navigator.of(context).pop(title),
          ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
