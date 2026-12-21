import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_sheet.dart';

/// 11a · Leave the preview? (any step's [title] in the same sheet): true
/// for "Save as draft", false or null to keep going.
Future<bool?> showLeaveSheet(
  BuildContext context, {
  String title = 'Leave the preview?',
}) => showAppSheet<bool>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.screenMargin,
    AppSpacing.s14,
    AppSpacing.screenMargin,
    AppSpacing.s8,
  ),
  builder: (context) => LeaveSheet(title: title),
);

class LeaveSheet extends StatelessWidget {
  const LeaveSheet({super.key, this.title = 'Leave the preview?'});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.sheetTitle),
        const SizedBox(height: AppSpacing.s8),
        Text(
          'Your book is safe. Save it as a draft and pick up where you left '
          'off, or keep going.',
          style: text.bodyM.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s18),
        AppButton(
          key: const Key('draft.leave.save'),
          label: 'Save as draft',
          size: AppButtonSize.compact,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: AppSpacing.s10),
        AppButton(
          key: const Key('draft.leave.continue'),
          label: 'Continue',
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.compact,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
