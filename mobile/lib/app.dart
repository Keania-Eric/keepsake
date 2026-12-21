import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/router/sign_in_guard.dart';
import 'core/theme/app_theme.dart';
import 'data/api/api_client.dart';
import 'data/api/session_store.dart';
import 'data/api/social_sign_in.dart';
import 'data/local/device_store.dart';
import 'data/payments/payment_sheet.dart';
import 'data/photos/device_photo_source.dart';
import 'data/photos/photo_source.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/book_repository.dart';
import 'data/repositories/http_auth_repository.dart';
import 'data/repositories/http_book_repository.dart';
import 'data/repositories/http_order_repository.dart';
import 'data/repositories/http_photo_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/photo_repository.dart';
import 'data/repositories/price_repository.dart';
import 'data/repositories/support_repository.dart';
import 'features/tour/tour_controller.dart';

class KeepsakeApp extends StatefulWidget {
  const KeepsakeApp({
    super.key,
    this.initialLocation,
    this.clock,
    this.auth,
    this.device,
  });

  /// Deep link to start on (tests, previews).
  final String? initialLocation;

  /// Fixed clock for tests; defaults to the device clock.
  final DateTime Function()? clock;

  /// Injected in tests; otherwise the backend when `API_BASE_URL` is set
  /// (env/README.md), else the mock.
  final AuthRepository? auth;

  /// What the app remembers on this phone; tests pass a memory store.
  final DeviceStore? device;

  @override
  State<KeepsakeApp> createState() => _KeepsakeAppState();
}

class _KeepsakeAppState extends State<KeepsakeApp> {
  late final ApiClient _api = ApiClient(baseUrl: AppConfig.apiBaseUrl);
  late final DeviceStore _device =
      widget.device ??
      (AppConfig.useBackend ? SecureDeviceStore() : MemoryDeviceStore());
  late final AuthRepository _auth = widget.auth ?? _defaultAuth();

  // With the backend, books and photos use the signed-in account's token.
  late final PhotoRepository _photos = switch (_auth) {
    final HttpAuthRepository a => HttpPhotoRepository(
      api: _api,
      token: a.token,
      source: _devicePhotos ? DevicePhotoSource() : BundledPhotoSource(),
    ),
    _ => MockPhotoRepository(),
  };
  // photo_manager reads the library on iOS and Android; the web build
  // keeps the bundled demo photos.
  static final _devicePhotos =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  late final BookRepository _books = switch (_auth) {
    final HttpAuthRepository a => HttpBookRepository(
      api: _api,
      token: a.token,
      photos: _photos,
      clock: widget.clock,
    ),
    _ => MockBookRepository(clock: widget.clock),
  };
  late final OrderRepository _orders = switch (_auth) {
    final HttpAuthRepository a => HttpOrderRepository(
      api: _api,
      token: a.token,
      sheet: PaymentSheet.forPlatform(publicKey: AppConfig.paystackPublicKey),
      device: _device,
      clock: widget.clock,
    ),
    _ => MockOrderRepository(clock: widget.clock),
  };
  // Public: the price list needs no sign-in.
  late final PriceRepository _prices = _auth is HttpAuthRepository
      ? HttpPriceRepository(_api)
      : MockPriceRepository();
  late final SupportRepository _support = switch (_auth) {
    final HttpAuthRepository a => HttpSupportRepository(
      api: _api,
      token: a.token,
    ),
    _ => MockSupportRepository(),
  };
  final _tour = TourController();
  late final _guard = SignInGuard(auth: _auth, tour: _tour);
  late final GoRouter _router = widget.initialLocation == null
      ? buildRouter(guard: _guard)
      : buildRouter(initialLocation: widget.initialLocation!, guard: _guard);

  AuthRepository _defaultAuth() => AppConfig.useBackend
      ? HttpAuthRepository(
          api: _api,
          store: SecureSessionStore(),
          remembered: _device,
          social: NativeSocialSignIn(
            googleClientId: AppConfig.googleIosClientId,
            googleServerClientId: AppConfig.googleServerClientId,
          ),
        )
      : MockAuthRepository();

  @override
  void dispose() {
    _router.dispose();
    _tour.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Repositories are injected app-wide; swap the mocks for real ones here.
    return MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: _books),
        Provider<OrderRepository>.value(value: _orders),
        Provider<PriceRepository>.value(value: _prices),
        Provider<SupportRepository>.value(value: _support),
        Provider<PhotoRepository>.value(value: _photos),
        Provider<AuthRepository>.value(value: _auth),
        Provider<DeviceStore>.value(value: _device),
        ChangeNotifierProvider.value(value: _tour),
      ],
      child: MaterialApp.router(
        title: 'Keepsake',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}
