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
import 'data/repositories/auth_repository.dart';
import 'data/repositories/book_repository.dart';
import 'data/repositories/http_auth_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/photo_repository.dart';
import 'features/tour/tour_controller.dart';

class KeepsakeApp extends StatefulWidget {
  const KeepsakeApp({super.key, this.initialLocation, this.clock, this.auth});

  /// Deep link to start on (tests, previews).
  final String? initialLocation;

  /// Fixed clock for tests; defaults to the device clock.
  final DateTime Function()? clock;

  /// Injected in tests; otherwise the backend when `API_BASE_URL` is set
  /// (env/README.md), else the mock.
  final AuthRepository? auth;

  @override
  State<KeepsakeApp> createState() => _KeepsakeAppState();
}

class _KeepsakeAppState extends State<KeepsakeApp> {
  late final AuthRepository _auth = widget.auth ?? _defaultAuth();
  final _tour = TourController();
  late final _guard = SignInGuard(auth: _auth, tour: _tour);
  late final GoRouter _router = widget.initialLocation == null
      ? buildRouter(guard: _guard)
      : buildRouter(initialLocation: widget.initialLocation!, guard: _guard);

  static AuthRepository _defaultAuth() => AppConfig.useBackend
      ? HttpAuthRepository(
          api: ApiClient(baseUrl: AppConfig.apiBaseUrl),
          store: SecureSessionStore(),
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
        Provider<BookRepository>(
          create: (_) => MockBookRepository(clock: widget.clock),
        ),
        Provider<OrderRepository>(
          create: (_) => MockOrderRepository(clock: widget.clock),
        ),
        Provider<PhotoRepository>(create: (_) => MockPhotoRepository()),
        Provider<AuthRepository>.value(value: _auth),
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
