import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keepsake/core/router/routes.dart';
import 'package:keepsake/core/theme/app_theme.dart';
import 'package:keepsake/data/local/device_store.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/data/repositories/photo_repository.dart';
import 'package:keepsake/data/repositories/price_repository.dart';
import 'package:keepsake/data/repositories/support_repository.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'golden.dart';

/// Saturday 12 December 2026, 09:00: the date shown on 02 Home.
DateTime fixedClock() => DateTime(2026, 12, 12, 9);

/// iPhone safe-area insets in the Figma frames (status bar, home bar).
const iphoneInsets = EdgeInsets.only(top: 47, bottom: 34);

/// Pumps a screen in a router with the mock repositories and iPhone insets,
/// with an optional on-screen [keyboard] height (05's is 301 pt),
/// at DPR 1 so a golden compares pixel-for-pixel with the 1x Figma render.
/// Other routes resolve to a stub that shows their name.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = figmaFrame,
  double textScale = 1,
  EdgeInsets insets = iphoneInsets,
  BookRepository? books,
  OrderRepository? orders,
  PriceRepository? prices,
  SupportRepository? support,
  PhotoRepository? photos,
  AuthRepository? auth,
  TourController? tour,
  DeviceStore? device,
  bool reduceMotion = false,
  bool settle = true,
  double keyboard = 0,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: insets.top, bottom: insets.bottom)
    ..viewPadding = FakeViewPadding(top: insets.top, bottom: insets.bottom)
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      for (final (name, path) in [
        // '/' hosts the screen under test, so Welcome stubs elsewhere.
        (Routes.welcome, '/stub-welcome'),
        (Routes.home, Routes.homePath),
        (Routes.pick, Routes.pickPath),
        (Routes.building, Routes.buildingPath),
        (Routes.name, Routes.namePath),
        (Routes.yourBook, Routes.yourBookPath),
        (Routes.cover, Routes.coverPath),
        (Routes.format, Routes.formatPath),
        (Routes.edit, Routes.editPath),
        (Routes.pages, Routes.pagesPath),
        (Routes.preview, Routes.previewPath),
        (Routes.delivery, Routes.deliveryPath),
        (Routes.payment, Routes.paymentPath),
        (Routes.placed, Routes.placedPath),
        (Routes.track, Routes.trackPath),
        for (final (n, p, _) in Routes.pending) (n, p),
      ])
        GoRoute(path: path, name: name, builder: (_, _) => Text('stub:$name')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<BookRepository>.value(
          value: books ?? MockBookRepository(clock: fixedClock),
        ),
        Provider<AuthRepository>.value(value: auth ?? MockAuthRepository()),
        Provider<DeviceStore>.value(value: device ?? MemoryDeviceStore()),
        Provider<OrderRepository>.value(
          value: orders ?? MockOrderRepository(clock: fixedClock),
        ),
        Provider<PhotoRepository>.value(value: photos ?? MockPhotoRepository()),
        Provider<PriceRepository>.value(value: prices ?? MockPriceRepository()),
        Provider<SupportRepository>.value(
          value: support ?? MockSupportRepository(),
        ),
        ChangeNotifierProvider.value(value: tour ?? TourController()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  await precacheImages(tester, settle: settle);
}

/// Fails if [screen] overflows on the Figma frame, 320×568 or 430×932, at
/// 1x or 1.3x text.
Future<void> expectScreenFits(
  WidgetTester tester,
  Widget screen, {
  BookRepository? books,
  OrderRepository? orders,
  AuthRepository? auth,
  bool reduceMotion = false,
  double keyboard = 0,
}) async {
  for (final size in [figmaFrame, ...sweepSizes]) {
    for (final scale in [1.0, 1.3]) {
      await pumpScreen(
        tester,
        screen,
        size: size,
        textScale: scale,
        books: books,
        orders: orders,
        auth: auth,
        reduceMotion: reduceMotion,
        keyboard: keyboard,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow at $size, text scale $scale, keyboard $keyboard',
      );
    }
  }
}
