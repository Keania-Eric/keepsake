import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_sheet_option.dart';
import '../../../core/widgets/inputs/app_form_row.dart';
import '../../../data/models/support.dart';

/// 15b › Report a problem: pick what it's about, then say what happened
/// (no Figma frame; DECISIONS.md). [onSend] answers with an error, or null
/// when sent, which closes the sheet with true.
Future<bool?> showReportSheet(
  BuildContext context, {
  required Future<String?> Function(ProblemReason reason, String message)
  onSend,
}) => showAppSheet<bool>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.screenMargin,
    AppSpacing.s14,
    AppSpacing.screenMargin,
    AppSpacing.s8,
  ),
  builder: (context) => ReportSheet(onSend: onSend),
);

class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key, required this.onSend});

  final Future<String?> Function(ProblemReason reason, String message) onSend;

  static const maxMessage = 2000;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _message = TextEditingController();
  ProblemReason? _reason;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send(ProblemReason reason) async {
    setState(() => _sending = true);
    final error = await widget.onSend(reason, _message.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final reason = _reason;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Report a problem', style: text.helpTitle),
          Text(
            reason == null
                ? 'What is it about?'
                : '${reason.label} · we reply within a day',
            style: text.fieldLabel.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s10),
          if (reason == null)
            for (final r in ProblemReason.values)
              AppSheetOption(
                key: Key('track.report.${r.name}'),
                title: r.label,
                strongTitle: false,
                onTap: () => setState(() => _reason = r),
              )
          else ...[
            const SizedBox(height: AppSpacing.s10),
            AppFormRow(
              key: const Key('track.report.message'),
              label: 'What happened?',
              hint: 'Tell us in your own words',
              controller: _message,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              maxLines: 6,
              maxLength: ReportSheet.maxMessage,
              onChanged: (_) => setState(() => _error = null),
            ),
            if (_error case final e?) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                e,
                key: const Key('track.report.error'),
                style: text.caption.copyWith(color: colors.accent),
              ),
            ],
            const SizedBox(height: AppSpacing.s20),
            AppButton(
              key: const Key('track.report.send'),
              label: _sending ? 'Sending…' : 'Send',
              onPressed: !_sending && _message.text.trim().isNotEmpty
                  ? () => _send(reason)
                  : null,
            ),
          ],
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
