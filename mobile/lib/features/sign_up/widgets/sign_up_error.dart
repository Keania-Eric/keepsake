import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';

/// A failed step's message ("That code didn't match."). Not in Figma: it uses
/// the Design Guide's accent-for-attention rule.
class SignUpError extends StatelessWidget {
  const SignUpError({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s10),
      child: Semantics(
        liveRegion: true,
        child: Text(
          m,
          key: const Key('signUp.error'),
          style: context.text.bodyS.copyWith(color: context.colors.accent),
        ),
      ),
    );
  }
}
