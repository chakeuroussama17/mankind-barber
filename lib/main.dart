import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/firebase/firebase_providers.dart';
import 'core/l10n/locale_controller.dart';
import 'demo/demo_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Poppins ships in assets/google_fonts/, so no network fetch is needed.
  GoogleFonts.config.allowRuntimeFetching = false;
  await initializeDateFormatting(); // all locales (en, ms)
  final prefs = await SharedPreferences.getInstance();

  final overrides = [sharedPreferencesProvider.overrideWithValue(prefs)];

  if (Env.demoMode) {
    final demo = await DemoBackend.load();
    overrides.addAll([
      firebaseAuthProvider.overrideWithValue(demo.auth),
      firestoreProvider.overrideWithValue(demo.firestore),
      demoAccountsProvider.overrideWithValue(demo.accounts),
    ]);
  } else {
    await FirebaseBootstrap.init();
  }

  runApp(ProviderScope(overrides: overrides, child: const BarberApp()));
}
