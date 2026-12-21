import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/user.dart';

/// I9 · Account sheet: who's signed in and Sign out. True when the user
/// signs out; the backdrop just closes it.
Future<bool> showAccountSheet(
  BuildContext context, {
  required User user,
}) async =>
    await showAppSheet<bool>(
      context: context,
      radius: AppRadii.sheet,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenMargin,
        AppSpacing.s20 - 1,
        AppSpacing.screenMargin,
        0,
      ),
      builder: (context) => AccountSheet(user: user),
    ) ??
    false;

class AccountSheet extends StatelessWidget {
  const AccountSheet({super.key, required this.user});

  final User user;

  static const _avatar = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: AppSpacing.s14,
          children: [
            AppAvatar(initials: user.initials, size: _avatar),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.displayName, style: text.displayXs),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    user.name == null
                        ? 'Shelf backed up'
                        : '${user.contact} · shelf backed up',
                    style: text.fieldLabel.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s20 + 2),
        AppButton(
          key: const Key('home.signOut'),
          label: 'Sign out',
          variant: AppButtonVariant.light,
          size: AppButtonSize.compact,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          user.isEmail
              ? 'Sign back in anytime with the same email.'
              : 'Sign back in anytime with the same number.',
          textAlign: TextAlign.center,
          style: text.bodyXs.copyWith(color: colors.textFaint),
        ),
      ],
    );
  }
}
