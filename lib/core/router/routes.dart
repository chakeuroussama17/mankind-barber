import '../../features/auth/application/session.dart';
import '../../features/auth/domain/app_user.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const signup = '/signup';

  // Client area.
  static const home = '/home';
  static const favorites = '/favorites';
  static const profile = '/profile';
  static const bookings = '/bookings';
  static const barberBase = '/barber';
  static String barber(String id) => '$barberBase/$id';
  static const serviceBase = '/service';
  static String service(String id, {String? barberId}) => barberId == null
      ? '$serviceBase/$id'
      : '$serviceBase/$id?barber=$barberId';
  static const search = '/search';
  static const cart = '/cart';
  static const receiptBase = '/receipt';
  static String receipt(String orderId, {bool justBooked = false}) =>
      justBooked ? '$receiptBase/$orderId?new=1' : '$receiptBase/$orderId';

  // Staff area (barber + admin).
  static const staffAgenda = '/staff';
  static const staffSchedule = '/staff/schedule';
  static const staffProfile = '/staff/profile';

  // Admin only.
  static const admin = '/admin';
  static const adminBarbers = '/admin/barbers';
  static String adminBarber(String id) => '$adminBarbers/$id';
  static String adminBarberHours(String id) => '$adminBarbers/$id/hours';
  static const adminServices = '/admin/services';
  static String adminService(String id) => '$adminServices/$id';
  static const adminClients = '/admin/clients';
  static const adminSettings = '/admin/settings';
  static const adminStats = '/admin/stats';

  static const _clientPrefixes = [
    home,
    bookings,
    favorites,
    profile,
    search,
    barberBase,
    serviceBase,
    cart,
    receiptBase,
  ];

  static String homeFor(UserRole role) => role.isStaff ? staffAgenda : home;

  static bool _under(String location, String prefix) =>
      location == prefix || location.startsWith('$prefix/');
}

/// Pure routing guard so it can be unit-tested without Flutter or Firebase.
/// Returns the location to redirect to, or null to stay.
String? resolveRedirect(String location, Session session) {
  final onSplash = location == Routes.splash;
  final onAuth = location == Routes.login || location == Routes.signup;

  switch (session.status) {
    case SessionStatus.loading:
      // Keep auth screens visible (with their spinners) while sign-in settles.
      return (onSplash || onAuth) ? null : Routes.splash;

    case SessionStatus.signedOut:
      return onAuth ? null : Routes.login;

    case SessionStatus.signedIn:
      final role = session.role!;
      final home = Routes.homeFor(role);
      if (onSplash || onAuth) return home;

      if (Routes._under(location, Routes.admin) && role != UserRole.admin) {
        return home;
      }
      if (Routes._under(location, Routes.staffAgenda) && !role.isStaff) {
        return home;
      }
      final inClientArea = Routes._clientPrefixes.any(
        (p) => Routes._under(location, p),
      );
      if (inClientArea && role.isStaff) return home;
      return null;
  }
}
