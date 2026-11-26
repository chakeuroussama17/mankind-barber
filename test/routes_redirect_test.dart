import 'package:barber_app/core/router/routes.dart';
import 'package:barber_app/features/auth/application/session.dart';
import 'package:barber_app/features/auth/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const loading = Session.loading();
  const signedOut = Session.signedOut();
  const client = Session.signedIn(UserRole.client);
  const barber = Session.signedIn(UserRole.barber);
  const admin = Session.signedIn(UserRole.admin);

  group('loading', () {
    test('stays on splash and auth screens', () {
      expect(resolveRedirect(Routes.splash, loading), isNull);
      expect(resolveRedirect(Routes.login, loading), isNull);
      expect(resolveRedirect(Routes.signup, loading), isNull);
    });
    test('sends app routes to splash', () {
      expect(resolveRedirect(Routes.home, loading), Routes.splash);
      expect(resolveRedirect(Routes.admin, loading), Routes.splash);
    });
  });

  group('signed out', () {
    test('can use login and signup', () {
      expect(resolveRedirect(Routes.login, signedOut), isNull);
      expect(resolveRedirect(Routes.signup, signedOut), isNull);
    });
    test('everything else goes to login', () {
      for (final r in [
        Routes.splash,
        Routes.home,
        Routes.staffAgenda,
        Routes.admin,
      ]) {
        expect(resolveRedirect(r, signedOut), Routes.login, reason: r);
      }
    });
  });

  group('client', () {
    test('lands on home after auth', () {
      expect(resolveRedirect(Routes.login, client), Routes.home);
      expect(resolveRedirect(Routes.splash, client), Routes.home);
    });
    test('can use client tabs', () {
      for (final r in [
        Routes.home,
        Routes.search,
        Routes.favorites,
        Routes.profile,
      ]) {
        expect(resolveRedirect(r, client), isNull, reason: r);
      }
    });
    test('is blocked from staff and admin areas', () {
      expect(resolveRedirect(Routes.staffAgenda, client), Routes.home);
      expect(resolveRedirect(Routes.staffSchedule, client), Routes.home);
      expect(resolveRedirect(Routes.admin, client), Routes.home);
      expect(resolveRedirect('${Routes.admin}/services', client), Routes.home);
    });
  });

  group('barber', () {
    test('lands on the staff agenda', () {
      expect(resolveRedirect(Routes.login, barber), Routes.staffAgenda);
    });
    test('can use staff routes but not admin', () {
      expect(resolveRedirect(Routes.staffAgenda, barber), isNull);
      expect(resolveRedirect(Routes.staffSchedule, barber), isNull);
      expect(resolveRedirect(Routes.admin, barber), Routes.staffAgenda);
    });
    test('is kept out of the client tabs', () {
      expect(resolveRedirect(Routes.home, barber), Routes.staffAgenda);
    });
  });

  group('admin', () {
    test('can use staff and admin routes', () {
      expect(resolveRedirect(Routes.staffAgenda, admin), isNull);
      expect(resolveRedirect(Routes.admin, admin), isNull);
      expect(resolveRedirect('${Routes.admin}/services', admin), isNull);
    });
  });

  test('a path that only shares a prefix is not treated as admin', () {
    expect(resolveRedirect('/administrator', client), isNull);
  });

  group('UserRole.parse', () {
    test('known values', () {
      expect(UserRole.parse('admin'), UserRole.admin);
      expect(UserRole.parse('barber'), UserRole.barber);
      expect(UserRole.parse('client'), UserRole.client);
    });
    test('unknown or missing falls back to client', () {
      expect(UserRole.parse(null), UserRole.client);
      expect(UserRole.parse('superuser'), UserRole.client);
      expect(UserRole.parse(1), UserRole.client);
    });
  });
}
