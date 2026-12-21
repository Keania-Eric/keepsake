import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/assets.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/inputs/app_phone_field.dart';
import '../../../data/models/user.dart';
import '../sign_up_view_model.dart';
import 'code_boxes.dart';
import 'sign_up_art.dart';
import 'sign_up_error.dart';

/// I1 · Let's save your book.
class StartStep extends StatelessWidget {
  const StartStep({
    super.key,
    required this.vm,
    required this.photoCount,
    required this.onBack,
  });

  final SignUpViewModel vm;

  /// Null when a signed-in-only screen opened the sheet, not 03's Add.
  final int? photoCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s14),
        const SignUpShelf(),
        const SizedBox(height: AppSpacing.s16),
        Text('Let’s save your book.', style: text.signUpTitle),
        const SizedBox(height: AppSpacing.s10),
        Text(
          photoCount == null
              ? 'Sign in once so your books stay yours, on any phone.'
              : 'Sign in once so your $photoCount photos upload safely and '
                    'your book stays yours, on any phone.',
          style: text.bodyRelaxed.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s20 + 2),
        AppButton(
          key: const Key('signUp.phone'),
          label: 'Continue with phone',
          icon: AppIcons.phone,
          size: AppButtonSize.compact,
          onPressed: vm.usePhone,
        ),
        const SizedBox(height: AppSpacing.s10),
        for (final p in SignInProvider.values) ...[
          AppButton(
            key: Key('signUp.${p.name}'),
            label: 'Continue with ${p.label}',
            icon: p == SignInProvider.apple ? AppIcons.apple : AppIcons.google,
            tintIcon: p == SignInProvider.apple,
            variant: AppButtonVariant.light,
            size: AppButtonSize.compact,
            onPressed: () => vm.connect(p),
          ),
          if (p != SignInProvider.values.last)
            const SizedBox(height: AppSpacing.s10),
        ],
        SignUpError(message: vm.error),
        const SizedBox(height: AppSpacing.s20 + 3),
        Row(
          children: [
            AppPressable(
              key: const Key('signUp.email'),
              onTap: vm.useEmail,
              child: Text(
                'Use email instead',
                style: text.bodyS.copyWith(
                  color: colors.textSecondary,
                  decoration: TextDecoration.underline,
                  decorationColor: colors.textSecondary,
                ),
              ),
            ),
            const Spacer(),
            AppPressable(
              key: const Key('signUp.backToPhotos'),
              onTap: onBack,
              child: Text(
                photoCount == null ? 'Not now' : 'Back to photos',
                style: text.bodySMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s20 - 1),
        Text(
          'No passwords, no forms. New here? This makes your account.',
          style: text.footnote.copyWith(color: colors.textFaint),
        ),
      ],
    );
  }
}

/// I2/I3 · What's your number?  I6 · What's your email?
class ContactStep extends StatelessWidget {
  const ContactStep({super.key, required this.vm});

  final SignUpViewModel vm;

  @override
  Widget build(BuildContext context) {
    final email = vm.step == SignUpStep.email;
    final ready = email ? vm.emailReady : vm.phoneReady;
    return _Titled(
      vm: vm,
      title: email ? 'What’s your email?' : 'What’s your number?',
      subtitle:
          'We’ll ${email ? 'email' : 'text'} you a 6-digit code. '
          'No password needed.',
      gap: AppSpacing.s20,
      children: [
        if (email)
          AppPhoneField.email(onChanged: vm.setEmail, autofocus: true)
        else
          AppPhoneField(onChanged: vm.setPhone, autofocus: true),
        SignUpError(message: vm.error),
        const SizedBox(height: AppSpacing.s16 + 2),
        AppButton(
          key: const Key('signUp.sendCode'),
          label: 'Send code',
          size: AppButtonSize.compact,
          onPressed: ready ? vm.sendCode : null,
        ),
      ],
    );
  }
}

/// I4 · Enter the code.
class CodeStep extends StatelessWidget {
  const CodeStep({super.key, required this.vm});

  final SignUpViewModel vm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final note = text.bodyS.copyWith(color: colors.textSecondary);
    return _Titled(
      vm: vm,
      title: 'Enter the code',
      subtitle: 'Sent to ${vm.sentTo}',
      gap: AppSpacing.s20 + 2,
      children: [
        CodeBoxes(
          code: vm.code,
          length: SignUpViewModel.codeLength,
          enabled: !vm.checking,
          onChanged: vm.setCode,
        ),
        SignUpError(message: vm.error),
        const SizedBox(height: AppSpacing.s20),
        Align(
          alignment: Alignment.centerLeft,
          child: vm.checking
              ? Text(
                  'Checking…',
                  key: const Key('signUp.checking'),
                  style: note,
                )
              : vm.resendIn > 0
              ? Text('Resend code in ${vm.resendLabel}', style: note)
              : AppPressable(
                  key: const Key('signUp.resend'),
                  onTap: vm.resend,
                  child: Text('Resend code', style: text.bodySMedium),
                ),
        ),
      ],
    );
  }
}

/// Back arrow, serif title and subtitle over a step's fields.
class _Titled extends StatelessWidget {
  const _Titled({
    required this.vm,
    required this.title,
    required this.subtitle,
    required this.gap,
    required this.children,
  });

  final SignUpViewModel vm;
  final String title;
  final String subtitle;
  final double gap;
  final List<Widget> children;

  static const _back = Size(32, 32);
  static const _chevron = Size(7, 14);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppPressable(
            key: const Key('signUp.backArrow'),
            onTap: vm.back,
            semanticLabel: 'Back',
            child: SizedBox.fromSize(
              size: _back,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.s6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SvgPicture.asset(
                    AppIcons.backChevron,
                    width: _chevron.width,
                    height: _chevron.height,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(title, style: text.signUpTitle),
        const SizedBox(height: AppSpacing.s10),
        Text(
          subtitle,
          style: text.bodyRelaxed.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: gap),
        ...children,
      ],
    );
  }
}
