import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_spacing.dart';
import '../../utils/assets.dart';
import '../../utils/context_ext.dart';

/// Phone field (Input / Phone, I2): Nigerian flag, +234 prefix, divider,
/// 10-digit number. Email uses [AppPhoneField.email].
class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  }) : _email = false;

  const AppPhoneField.email({
    super.key,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  }) : _email = true;

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool _email;

  static const digits = 10;
  static const _height = 56.0;
  static const _flag = 18.0;
  static const _dividerHeight = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Semantics(
      label: _email ? 'Email address' : 'Phone number',
      textField: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: _height),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: colors.lineSubtle),
        ),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            if (!_email) ...[
              Image.asset(
                AppImages.flagNg,
                width: _flag,
                height: _flag,
                semanticLabel: 'Nigeria',
              ),
              Text('+234', style: text.bodyL),
              Container(
                width: 1,
                height: _dividerHeight,
                color: colors.lineSubtle,
              ),
            ],
            Expanded(
              child: TextField(
                key: const Key('phoneField.input'),
                controller: controller,
                autofocus: autofocus,
                onChanged: onChanged,
                style: text.bodyL,
                cursorColor: colors.ink,
                keyboardType: _email
                    ? TextInputType.emailAddress
                    : TextInputType.phone,
                inputFormatters: _email
                    ? null
                    : [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(digits),
                      ],
                decoration: InputDecoration.collapsed(
                  hintText: _email ? 'you@example.com' : '812 000 1122',
                  hintStyle: text.bodyL.copyWith(color: colors.textDisabled),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
