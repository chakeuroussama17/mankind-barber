import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/admin/presentation/admin_barbers_screen.dart';
import '../../features/admin/presentation/admin_clients_screen.dart';
import '../../features/admin/presentation/admin_home_screen.dart';
import '../../features/admin/presentation/admin_services_screen.dart';
import '../../features/admin/presentation/admin_settings_screen.dart';
import '../../features/admin/presentation/admin_stats_screen.dart';
import '../../features/auth/application/session.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/booking/presentation/cart_screen.dart';
import '../../features/booking/presentation/my_bookings_screen.dart';
import '../../features/booking/presentation/receipt_screen.dart';
import '../../features/booking/presentation/service_details_screen.dart';
import '../../features/catalog/presentation/barber_details_screen.dart';
import '../../features/catalog/presentation/favorites_screen.dart';
import '../../features/catalog/presentation/home_screen.dart';
import '../../features/catalog/presentation/search_screen.dart';
import '../../features/shell/presentation/client_shell.dart';
import '../../features/loyalty/presentation/client_profile_screen.dart';
import '../../features/shell/presentation/staff_shell.dart';
import '../../features/staff/presentation/agenda_screen.dart';
import '../../features/staff/presentation/hours_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Bridge Riverpod -> go_router: re-run redirects whenever the session changes.
  final session = ValueNotifier<Session>(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => session.value = next);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: session,
    debugLogDiagnostics: false,
    redirect: (_, state) =>
        resolveRedirect(state.matchedLocation, session.value),
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, _) => _fade(const SplashScreen()),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (_, _) => _fade(const LoginScreen()),
      ),
      GoRoute(
        path: Routes.signup,
        pageBuilder: (_, _) => _fade(const SignupScreen()),
      ),

      // Full-screen pages pushed over the client tabs.
      GoRoute(
        path: '${Routes.barberBase}/:id',
        builder: (_, state) =>
            BarberDetailsScreen(barberId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '${Routes.serviceBase}/:id',
        builder: (_, state) => ServiceDetailsScreen(
          serviceId: state.pathParameters['id']!,
          initialBarberId: state.uri.queryParameters['barber'],
        ),
      ),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: Routes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(
        path: '${Routes.receiptBase}/:orderId',
        builder: (_, state) => ReceiptScreen(
          orderId: state.pathParameters['orderId']!,
          justBooked: state.uri.queryParameters['new'] == '1',
        ),
      ),

      // Admin pages pushed over the staff tabs (guarded by the /admin prefix).
      GoRoute(
        path: Routes.adminBarbers,
        builder: (_, _) => const AdminBarbersScreen(),
      ),
      GoRoute(
        path: '${Routes.adminBarbers}/:id',
        builder: (_, s) =>
            AdminBarberEditScreen(barberId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '${Routes.adminBarbers}/:id/hours',
        builder: (_, s) => HoursScreen(barberId: s.pathParameters['id']),
      ),
      GoRoute(
        path: Routes.adminServices,
        builder: (_, _) => const AdminServicesScreen(),
      ),
      GoRoute(
        path: '${Routes.adminServices}/:id',
        builder: (_, s) =>
            AdminServiceEditScreen(serviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.adminClients,
        builder: (_, _) => const AdminClientsScreen(),
      ),
      GoRoute(
        path: Routes.adminSettings,
        builder: (_, _) => const AdminSettingsScreen(),
      ),
      GoRoute(
        path: Routes.adminStats,
        builder: (_, _) => const AdminStatsScreen(),
      ),

      // Client area.
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, _, shell) => _fade(ClientShell(shell: shell)),
        branches: [
          _branch(Routes.home, const HomeScreen()),
          _branch(Routes.bookings, const MyBookingsScreen()),
          _branch(Routes.favorites, const FavoritesScreen()),
          _branch(Routes.profile, const ClientProfileScreen()),
        ],
      ),

      // Staff area. Branch order must match StaffShell.branches.
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, _, shell) => _fade(StaffShell(shell: shell)),
        branches: [
          _branch(Routes.staffAgenda, const AgendaScreen()),
          _branch(Routes.staffSchedule, const HoursScreen()),
          _branch(Routes.admin, const AdminHomeScreen()),
          _branch(Routes.staffProfile, const AccountScreen()),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

Page<void> _fade(Widget child) => CustomTransitionPage<void>(
  child: child,
  transitionDuration: const Duration(milliseconds: 300),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
);
