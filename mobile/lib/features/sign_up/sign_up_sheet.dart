import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_sheet.dart';
import '../../data/repositories/auth_repository.dart';
import 'sign_up_view_model.dart';
import 'widgets/sign_up_art.dart';
import 'widgets/sign_up_steps.dart';

/// I1–I7. True once signed in and the last step's button is tapped; false
/// for "Back to photos" / "Not now" or a dismiss. [photoCount] is set from
/// 03's Add; the sign-in guard leaves it null for its general copy.
Future<bool> showSignUpSheet(BuildContext context, {int? photoCount}) async {
  final auth = context.read<AuthRepository>();
  final done = await showAppSheet<bool>(
    context: context,
    radius: AppRadii.sheet,
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screenMargin,
      AppSpacing.s16,
      AppSpacing.screenMargin,
      0,
    ),
    builder: (_) => SignUpSheet(auth: auth, photoCount: photoCount),
  );
  return done ?? false;
}

class SignUpSheet extends StatefulWidget {
  const SignUpSheet({super.key, required this.auth, this.photoCount, this.vm});

  final AuthRepository auth;
  final int? photoCount;

  /// Injected in tests and goldens to start on a later step.
  final SignUpViewModel? vm;

  @override
  State<SignUpSheet> createState() => _SignUpSheetState();
}

class _SignUpSheetState extends State<SignUpSheet> {
  late final _vm = widget.vm ?? SignUpViewModel(auth: widget.auth);

  @override
  void dispose() {
    if (widget.vm == null) _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safe = MediaQuery.paddingOf(context).bottom;
    final still = MediaQuery.disableAnimationsOf(context);
    return Padding(
      // The sheet already pads for the home indicator.
      padding: EdgeInsets.only(bottom: (keyboard - safe).clamp(0, keyboard)),
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final step = SingleChildScrollView(
            key: ValueKey(_vm.step),
            child: switch (_vm.step) {
              SignUpStep.start => StartStep(
                vm: _vm,
                photoCount: widget.photoCount,
                onBack: () => Navigator.of(context).pop(false),
              ),
              SignUpStep.phone || SignUpStep.email => ContactStep(vm: _vm),
              SignUpStep.code => CodeStep(vm: _vm),
              SignUpStep.connecting => _Connecting(vm: _vm),
              SignUpStep.done => _Done(
                fromPick: widget.photoCount != null,
                onBuild: () => Navigator.of(context).pop(true),
              ),
            },
          );
          // A zero-length AnimatedSize trips a relayout assert.
          return still
              ? step
              : AnimatedSize(
                  duration: AppMotion.control,
                  curve: AppMotion.standardCurve,
                  alignment: Alignment.topCenter,
                  child: step,
                );
        },
      ),
    );
  }
}

/// I5 · Connecting to Apple or Google.
class _Connecting extends StatelessWidget {
  const _Connecting({required this.vm});

  final SignUpViewModel vm;

  static const _top = 82.0;
  static const _bottom = 85.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        const SizedBox(height: _top),
        const SignUpSpinner(),
        const SizedBox(height: AppSpacing.s10),
        Text(
          'Connecting to ${vm.provider?.label ?? ''}…',
          key: const Key('signUp.connecting'),
          style: context.text.bodyM.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: _bottom),
      ],
    );
  }
}

/// I7 · You're all set.
class _Done extends StatelessWidget {
  const _Done({required this.fromPick, required this.onBuild});

  final bool fromPick;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s20),
        const SignUpShelf(),
        const SizedBox(height: AppSpacing.s14),
        const SignUpCheck(),
        const SizedBox(height: AppSpacing.s14),
        Text(
          'You’re all set.',
          textAlign: TextAlign.center,
          style: text.signUpTitle,
        ),
        const SizedBox(height: AppSpacing.s10),
        Text(
          fromPick
              ? 'Your photos are uploading to your account now. '
                    'Let’s build your book.'
              : 'Your books are saved to your account.',
          textAlign: TextAlign.center,
          style: text.bodyRelaxed.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s20 + 2),
        AppButton(
          key: const Key('signUp.build'),
          label: fromPick ? 'Build my book' : 'Continue',
          size: AppButtonSize.compact,
          onPressed: onBuild,
        ),
      ],
    );
  }
}
