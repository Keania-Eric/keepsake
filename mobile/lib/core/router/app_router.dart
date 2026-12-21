import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/cover_design.dart';
import '../../features/book/book_screen.dart';
import '../../features/building/building_screen.dart';
import '../../features/cover/cover_screen.dart';
import '../../features/delivery/delivery_screen.dart';
import '../../features/dev/gallery_screen.dart';
import '../../features/dev/pending_screen.dart';
import '../../features/edit/edit_screen.dart';
import '../../features/edit/edit_view_model.dart';
import '../../features/format/format_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/name/name_screen.dart';
import '../../features/pages/pages_screen.dart';
import '../../features/payment/payment_screen.dart';
import '../../features/picker/picker_screen.dart';
import '../../features/placed/placed_screen.dart';
import '../../features/preview/preview_screen.dart';
import '../../features/track/track_screen.dart';
import '../../features/welcome/welcome_screen.dart';
import 'routes.dart';
import 'sign_in_guard.dart';
import 'transitions.dart';

/// App routes. The flow is linear (design/INDEX.md), so there is no tab
/// shell. Every route uses the Figma screen-push transition. [guard] keeps
/// signed-out users out of the routes after 03 Pick.
GoRouter buildRouter({
  String initialLocation = Routes.welcomePath,
  SignInGuard? guard,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    onEnter: guard?.onEnter,
    routes: [
      GoRoute(
        path: Routes.welcomePath,
        name: Routes.welcome,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const WelcomeScreen()),
      ),
      GoRoute(
        path: Routes.homePath,
        name: Routes.home,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const HomeScreen()),
      ),
      GoRoute(
        path: Routes.pickPath,
        name: Routes.pick,
        // `?tour=off` skips 02a (after the demo's "Start my own book");
        // `?tour=1` replays the tour.
        pageBuilder: (context, state) => sheetPage(
          key: state.pageKey,
          child: PickerScreen(
            showTourPrompt: state.uri.queryParameters['tour'] != 'off',
            startTour: state.uri.queryParameters['tour'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: Routes.buildingPath,
        name: Routes.building,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const BuildingScreen()),
      ),
      GoRoute(
        path: Routes.namePath,
        name: Routes.name,
        pageBuilder: (context, state) => pushPage(
          key: state.pageKey,
          child: NameScreen(rename: state.uri.queryParameters['rename'] == '1'),
        ),
      ),
      GoRoute(
        path: Routes.yourBookPath,
        name: Routes.yourBook,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const BookScreen()),
      ),
      GoRoute(
        path: Routes.coverPath,
        name: Routes.cover,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const CoverScreen()),
      ),
      for (final (name, path, mode) in [
        (Routes.coverFull, Routes.coverFullPath, PhotoWrapMode.fullPhoto),
        (Routes.coverSmall, Routes.coverSmallPath, PhotoWrapMode.aboveTitle),
      ])
        GoRoute(
          path: path,
          name: name,
          pageBuilder: (context, state) => pushPage(
            key: state.pageKey,
            child: CoverScreen(
              initial: CoverTemplate.photoWrap,
              initialMode: mode,
            ),
          ),
        ),
      GoRoute(
        path: Routes.formatPath,
        name: Routes.format,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const FormatScreen()),
      ),
      GoRoute(
        path: Routes.editPath,
        name: Routes.edit,
        pageBuilder: (context, state) {
          final q = state.uri.queryParameters;
          return pushPage(
            key: state.pageKey,
            child: EditScreen(
              spread: int.tryParse(q['spread'] ?? '') ?? 0,
              tab: EditTab.values.asNameMap()[q['tab']] ?? EditTab.layout,
              popOnDone: q['from'] == Routes.pages,
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.pagesPath,
        name: Routes.pages,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const PagesScreen()),
      ),
      GoRoute(
        path: Routes.previewPath,
        name: Routes.preview,
        pageBuilder: (context, state) => pushPage(
          key: state.pageKey,
          child: PreviewScreen(
            peek: state.uri.queryParameters['peek'] == '1',
            bookId: state.uri.queryParameters['book'],
          ),
        ),
      ),
      GoRoute(
        path: Routes.deliveryPath,
        name: Routes.delivery,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const DeliveryScreen()),
      ),
      GoRoute(
        path: Routes.paymentPath,
        name: Routes.payment,
        pageBuilder: (context, state) =>
            pushPage(key: state.pageKey, child: const PaymentScreen()),
      ),
      GoRoute(
        path: Routes.placedPath,
        name: Routes.placed,
        pageBuilder: (context, state) => pushPage(
          key: state.pageKey,
          child: PlacedScreen(
            paying: state.uri.queryParameters['paying'],
            paid: state.uri.queryParameters['paid'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: Routes.trackPath,
        name: Routes.track,
        pageBuilder: (context, state) => pushPage(
          key: state.pageKey,
          child: TrackScreen(
            fromOrder: state.uri.queryParameters['from'] == 'order',
          ),
        ),
      ),
      for (final (name, path, figma) in Routes.pending)
        GoRoute(
          path: path,
          name: name,
          pageBuilder: (context, state) => pushPage(
            key: state.pageKey,
            child: PendingScreen(figmaName: figma),
          ),
        ),
      if (kDebugMode)
        GoRoute(
          path: Routes.devGalleryPath,
          name: Routes.devGallery,
          builder: (context, state) => const GalleryScreen(),
        ),
    ],
  );
}
