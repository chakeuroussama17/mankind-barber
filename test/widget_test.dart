import 'dart:async';

import 'package:barber_app/app.dart';
import 'package:barber_app/core/firebase/firebase_providers.dart';
import 'package:barber_app/core/l10n/locale_controller.dart';
import 'package:barber_app/demo/demo_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// End-to-end smoke tests on the in-memory demo backend
/// (same data as assets/demo/demo_data.json).
void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting();
  });

  late SharedPreferences prefs;

  Future<void> pumpApp(WidgetTester tester, {String? locale}) async {
    tester.view.physicalSize = const Size(1170, 2532); // ~iPhone 14
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'app_locale': ?locale});
    prefs = await SharedPreferences.getInstance();
    final demo = (await tester.runAsync(DemoBackend.load))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          firebaseAuthProvider.overrideWithValue(demo.auth),
          firestoreProvider.overrideWithValue(demo.firestore),
          demoAccountsProvider.overrideWithValue(demo.accounts),
        ],
        child: const BarberApp(showIntro: false),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1)); // fake network latency
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> login(
    WidgetTester tester,
    String email,
    String password, {
    String button = 'Sign in',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tapVisible(tester, find.widgetWithText(FilledButton, button));
    await settle(tester);
  }

  /// Scrolls Home until [name] is well clear of the floating nav, then taps.
  Future<void> openFromHome(WidgetTester tester, String name) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text(name),
      200,
      scrollable: scrollable,
    );
    // Center it so the floating cart bar / nav can't cover it.
    unawaited(
      Scrollable.ensureVisible(tester.element(find.text(name)), alignment: 0.4),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  Future<void> loginAsClient(WidgetTester tester) =>
      login(tester, 'client@barberapp.test', 'client123');

  group('auth & language', () {
    testWidgets('login screen is in English by default', (tester) async {
      await pumpApp(tester);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('switching to BM translates and is remembered', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('BM'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat kembali'), findsOneWidget);
      expect(prefs.getString('app_locale'), 'ms');
    });

    testWidgets('saved Malay preference is used on start', (tester) async {
      await pumpApp(tester, locale: 'ms');
      expect(find.text('Selamat kembali'), findsOneWidget);
    });

    testWidgets('demo chips fill the form', (tester) async {
      await pumpApp(tester);
      expect(find.textContaining('Admin · Farhan'), findsOneWidget);
    });

    testWidgets('wrong password shows an error', (tester) async {
      await pumpApp(tester);
      await login(tester, 'client@barberapp.test', 'nope123');
      expect(find.text('Wrong email or password'), findsOneWidget);
    });

    testWidgets('admin lands on Agenda with the Admin tab', (tester) async {
      await pumpApp(tester);
      await login(tester, 'admin@barberapp.test', 'admin123');
      expect(find.text('Agenda'), findsWidgets);
      expect(find.byIcon(Icons.admin_panel_settings_outlined), findsOneWidget);
    });

    testWidgets('barber has no Admin tab', (tester) async {
      await pumpApp(tester);
      await login(tester, 'asyraf@barberapp.test', 'barber123');
      expect(find.text('Agenda'), findsWidgets);
      expect(find.byIcon(Icons.admin_panel_settings_outlined), findsNothing);
    });

    testWidgets('sign up creates a client; sign out returns to login', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text('Create account'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Mei Ling');
      await tester.enterText(fields.at(1), 'meiling@test.com');
      await tester.enterText(fields.at(2), 'secret123');
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign up'));
      await settle(tester);
      expect(find.text('Hello, Mei'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Mei Ling'), findsOneWidget);
      expect(find.text('0 of 5 cuts'), findsOneWidget);
      await tester.ensureVisible(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await settle(tester);
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });

  group('client browse', () {
    testWidgets('home shows barbers strip, then services grid', (tester) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      expect(find.text('Hello, Nurul'), findsOneWidget);
      expect(find.text('20% Off'), findsOneWidget);
      expect(find.text('Our barbers'), findsOneWidget);
      expect(find.text('Farhan'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Haircut'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('RM35'), findsWidgets);
    });

    testWidgets('home is translated to Malay, including data', (tester) async {
      await pumpApp(tester, locale: 'ms');
      await login(
        tester,
        'client@barberapp.test',
        'client123',
        button: 'Log masuk',
      );
      expect(find.text('Hai, Nurul'), findsOneWidget);
      expect(find.text('Diskaun 20%'), findsOneWidget);
      expect(find.text('Utama'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Potong Rambut'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Potong Rambut'), findsWidgets);
    });

    testWidgets('barber profile: bio, services and weekly hours, no booking', (
      tester,
    ) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      await tapVisible(tester, find.text('Farhan'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Founder of the shop'), findsOneWidget);
      expect(find.textContaining('212 reviews'), findsOneWidget);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Hot Towel Shave'),
        200,
        scrollable: scrollable,
      );
      await tester.scrollUntilVisible(
        find.text('Working hours'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Working hours'), findsOneWidget);
      expect(find.textContaining('Add to cart'), findsNothing);
    });

    testWidgets('search finds services and barbers in any language', (
      tester,
    ) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      await tester.tap(find.text('Search barbers or services'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'fade');
      await tester.pumpAndSettle();
      expect(find.text('Skin Fade'), findsOneWidget);
      expect(find.text('Asyraf'), findsOneWidget);
      expect(find.text('Aiman Zulkifli'), findsNothing);

      await tester.enterText(find.byType(TextField), 'janggut'); // Malay
      await tester.pumpAndSettle();
      expect(find.text('Beard Trim'), findsOneWidget);
      expect(find.text('Arjun Kumar'), findsOneWidget);
      expect(find.text('Tan Wei Jie'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('favourites list and un-favourite', (tester) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      await tester.tap(find.byIcon(Icons.favorite_border_rounded).last);
      await tester.pumpAndSettle();
      expect(find.text('Asyraf'), findsOneWidget);
      expect(find.text('Arjun Kumar'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove from favourites').first);
      await tester.pumpAndSettle();
      expect(find.text('Asyraf'), findsNothing);
      expect(find.text('Arjun Kumar'), findsOneWidget);
    });

    testWidgets('seeded bookings show under Bookings (upcoming and past)', (
      tester,
    ) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      await tester.tap(find.byIcon(Icons.event_note_outlined));
      await tester.pumpAndSettle();
      expect(find.text('My bookings'), findsOneWidget);
      expect(find.text('Beard Trim'), findsOneWidget); // upcoming with Arjun
      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsWidgets);
    });
  });

  group('booking flow', () {
    final timeChip = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'^\d\d:\d\d$').hasMatch(w.data ?? ''),
    );

    /// Picks the first free time, moving through days if needed.
    /// [fromDay] > 0 jumps that many days ahead first (avoids end-of-day
    /// edge cases when the tests run late in the evening).
    Future<void> pickFirstFreeTime(
      WidgetTester tester, {
      int fromDay = 0,
    }) async {
      final today = DateTime.now();
      for (
        var i = fromDay == 0 ? 1 : fromDay;
        i < 14 && (i == fromDay || timeChip.evaluate().isEmpty);
        i++
      ) {
        final d = today.add(Duration(days: i));
        final chip = find.text('${d.day}');
        if (chip.evaluate().isEmpty) continue;
        await tester.ensureVisible(chip.first);
        await tester.pumpAndSettle();
        await tester.tap(chip.first, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      expect(timeChip, findsWidgets);
      await tapVisible(tester, timeChip.first);
      await tester.pumpAndSettle();
    }

    testWidgets('service -> barber -> time -> cart -> checkout -> receipt', (
      tester,
    ) async {
      await pumpApp(tester);
      await loginAsClient(tester);

      // Open a service from the grid.
      await openFromHome(tester, 'Beard Trim');
      expect(find.textContaining('Shape, trim and line-up'), findsOneWidget);

      // Add-to-cart is disabled until a time is picked.
      final addButton = find.widgetWithText(FilledButton, 'Add to cart · RM20');
      expect(tester.widget<FilledButton>(addButton).onPressed, isNull);

      // Choose a barber from the dropdown sheet.
      await tapVisible(tester, find.text('Select a barber'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arjun Kumar').last);
      await tester.pumpAndSettle();

      await pickFirstFreeTime(tester);
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      expect(find.text('Added to your cart'), findsOneWidget);

      await tester.tap(find.text('Go to cart'));
      await tester.pumpAndSettle();
      expect(find.text('Your cart'), findsOneWidget);
      expect(find.text('with Arjun Kumar'), findsOneWidget);
      expect(find.text('Pay at the shop'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(FilledButton, 'Confirm booking · RM20'),
      );
      await settle(tester);
      expect(find.text('Booking confirmed!'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^BA-[A-Z0-9]{6}$')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pay RM20 in cash at the shop'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pay RM20 in cash at the shop'), findsOneWidget);

      // My bookings shows it, and it can be cancelled.
      await tester.scrollUntilVisible(
        find.text('View my bookings'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tapVisible(tester, find.text('View my bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Beard Trim'), findsNWidgets(2)); // seeded + new
      await tester.tap(find.text('Cancel booking').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel booking').last);
      await tester.pumpAndSettle();
      expect(find.text('Booking cancelled'), findsOneWidget);
    });

    testWidgets('second service: same barber pre-selected, back-to-back slot', (
      tester,
    ) async {
      await pumpApp(tester);
      await loginAsClient(tester);

      await openFromHome(tester, 'Skin Fade');
      await tapVisible(tester, find.text('Select a barber'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Asyraf').last);
      await tester.pumpAndSettle();
      await pickFirstFreeTime(tester, fromDay: 2);
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Add to cart · RM40'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add another service'));
      await tester.pumpAndSettle();

      // Cart bar appears on Home.
      expect(find.text('View cart'), findsOneWidget);

      await openFromHome(tester, 'Wash & Style');
      // Asyraf offers Wash & Style and is already in the cart.
      expect(find.text('Select a barber'), findsNothing);
      expect(find.text('Asyraf'), findsWidgets);
      expect(find.text('Back-to-back'), findsOneWidget);
    });
  });

  group('staff & admin', () {
    testWidgets('barber: agenda and hours editor', (tester) async {
      await pumpApp(tester);
      await login(tester, 'asyraf@barberapp.test', 'barber123');
      expect(find.text('Agenda'), findsWidgets);
      await tester.tap(find.byIcon(Icons.schedule_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Working hours'), findsOneWidget);
      expect(find.text('Asyraf'), findsOneWidget);
      expect(find.text('Monday'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
    });

    testWidgets('admin: dashboard tiles and each admin page', (tester) async {
      await pumpApp(tester);
      await login(tester, 'admin@barberapp.test', 'admin123');
      await tester.tap(find.byIcon(Icons.admin_panel_settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Bookings today'), findsOneWidget);

      Future<void> open(String tile) async {
        await tapVisible(tester, find.text(tile).last);
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.tap(find.byType(BackButton).first);
        await tester.pumpAndSettle();
      }

      await open('Barbers');
      expect(find.text('Amir Hakim'), findsOneWidget);
      expect(find.textContaining('Invite pending'), findsOneWidget);
      await back();

      await open('Clients');
      expect(find.text('Nurul Aisyah'), findsOneWidget);
      await back();

      await open('Statistics');
      expect(find.text('Revenue'), findsOneWidget);
      await back();

      await open('Settings & loyalty');
      expect(find.text('Loyalty rewards'), findsOneWidget);
      await back();

      await open('Services');
      expect(find.text('Hot Towel Shave'), findsOneWidget);
    });

    testWidgets('invited barber signs up and lands on their agenda', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text('Create account'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Amir Hakim');
      await tester.enterText(fields.at(1), 'amir@barberapp.test');
      await tester.enterText(fields.at(2), 'barber123');
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Sign up'));
      await settle(tester);
      expect(find.text('Agenda'), findsWidgets);
      expect(find.byIcon(Icons.admin_panel_settings_outlined), findsNothing);
    });
  });

  group('client profile', () {
    testWidgets('loyalty progress and vouchers', (tester) async {
      await pumpApp(tester);
      await loginAsClient(tester);
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('4 of 5 cuts'), findsOneWidget);
      expect(find.text('1 more cut to unlock 20% off'), findsOneWidget);
      expect(find.text('GIFT-WELC'), findsOneWidget);
      expect(find.text('LOYAL-7K3Q'), findsNothing); // used -> in history
      await tapVisible(tester, find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('LOYAL-7K3Q'), findsOneWidget);
      expect(find.text('GIFT-RAYA'), findsOneWidget); // expired
    });
  });
}
