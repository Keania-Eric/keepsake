import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/book_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/photo_repository.dart';
import 'features/tour/tour_controller.dart';

class KeepsakeApp extends StatefulWidget {
  const KeepsakeApp({super.key, this.initialLocation, this.clock});

  /// Deep link to start on (tests, previews).
  final String? initialLocation;

  /// Fixed clock for tests; defaults to the device clock.
  final DateTime Function()? clock;

  @override
  State<KeepsakeApp> createState() => _KeepsakeAppState();
}

class _KeepsakeAppState extends State<KeepsakeApp> {
  late final GoRouter _router = widget.initialLocation == null
      ? buildRouter()
      : buildRouter(initialLocation: widget.initialLocation!);

  @override
  void dispose() {
    _router.dispose();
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
        Provider<AuthRepository>(create: (_) => MockAuthRepository()),
        ChangeNotifierProvider(create: (_) => TourController()),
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
