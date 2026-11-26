import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in main() (and in tests) with a loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

/// The app language. English by default; the choice is saved on the device.
class LocaleController extends Notifier<Locale> {
  static const _prefsKey = 'app_locale';
  static const english = Locale('en');
  static const malay = Locale('ms');
  static const supported = [english, malay];

  @override
  Locale build() {
    final code = ref.watch(sharedPreferencesProvider).getString(_prefsKey);
    return supported.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => english,
    );
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == state) return;
    state = locale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_prefsKey, locale.languageCode);
  }
}
