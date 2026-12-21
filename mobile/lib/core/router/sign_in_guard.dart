import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/auth_repository.dart';
import '../../features/sign_up/sign_up_sheet.dart';
import '../../features/tour/tour_controller.dart';
import 'routes.dart';

/// Route guard (go_router `onEnter`): everything after 03 Pick needs a
/// signed-in user. A signed-out user stays where they are and gets the
/// sign-up sheet (I1–I7); once signed in they go on to the page they asked
/// for. The demo tour (T1–T4) passes, as it skips sign-up by design.
class SignInGuard {
  SignInGuard({required this.auth, required this.tour});

  final AuthRepository auth;
  final TourController tour;

  static const protectedPaths = {
    Routes.buildingPath,
    Routes.namePath,
    Routes.yourBookPath,
    Routes.coverPath,
    Routes.coverFullPath,
    Routes.coverSmallPath,
    Routes.formatPath,
    Routes.editPath,
    Routes.pagesPath,
    Routes.previewPath,
    Routes.deliveryPath,
    Routes.paymentPath,
    Routes.placedPath,
    Routes.trackPath,
  };

  bool _prompting = false;

  Future<OnEnterResult> onEnter(
    BuildContext context,
    GoRouterState current,
    GoRouterState next,
    GoRouter router,
  ) async {
    // A returning customer opens on their shelf, not "Make your first book".
    if (next.uri.path == Routes.welcomePath &&
        !tour.active &&
        router.routerDelegate.currentConfiguration.isEmpty &&
        await auth.currentUser() != null) {
      return Block.then(() => router.go(Routes.homePath));
    }
    if (!protectedPaths.contains(next.uri.path) || tour.active) {
      return const Allow();
    }
    if (await auth.currentUser() != null) return const Allow();
    if (_prompting) return const Block.stop();

    final target = next.uri.toString();
    // A cold start (deep link) has no screen to stay on: open Home under it.
    final coldStart = router.routerDelegate.currentConfiguration.isEmpty;
    return Block.then(() async {
      if (coldStart) {
        router.go(Routes.homePath);
        await WidgetsBinding.instance.endOfFrame;
      }
      await _prompt(router, target);
    });
  }

  Future<void> _prompt(GoRouter router, String target) async {
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    _prompting = true;
    try {
      if (await showSignUpSheet(context)) unawaited(router.push(target));
    } finally {
      _prompting = false;
    }
  }
}
