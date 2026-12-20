import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

/// Screen push (Foundations › Motion): the new screen slides in from the
/// right (100% → 0) while the one underneath drifts 28% left, 420 ms on
/// cubic (0.32, 0.72, 0, 1).
CustomTransitionPage<T> pushPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: AppMotion.screenPush,
    reverseTransitionDuration: AppMotion.screenPush,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final incoming = CurvedAnimation(
        parent: animation,
        curve: AppMotion.screenPushCurve,
        reverseCurve: AppMotion.screenPushCurve.flipped,
      );
      final outgoing = CurvedAnimation(
        parent: secondaryAnimation,
        curve: AppMotion.screenPushCurve,
        reverseCurve: AppMotion.screenPushCurve.flipped,
      );
      return SlideTransition(
        position: Tween(
          begin: Offset.zero,
          end: const Offset(-AppMotion.screenPushParallax, 0),
        ).animate(outgoing),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(incoming),
          child: child,
        ),
      );
    },
  );
}

/// Sheet-style page (the photo picker, 03): slides up from the bottom over
/// AppMotion.sheet (300 ms, the route default) and back down on close.
CustomTransitionPage<T> sheetPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: AppMotion.screenPushCurve,
            reverseCurve: AppMotion.screenPushCurve.flipped,
          ),
        ),
        child: child,
      );
    },
  );
}
