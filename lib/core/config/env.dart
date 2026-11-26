import 'package:flutter/foundation.dart';

/// Build-time configuration, set with `--dart-define`.
///
///   flutter run                                   -> emulators (default)
///   flutter run --dart-define=USE_EMULATORS=false -> real Firebase project
///   flutter run --dart-define=EMULATOR_HOST=192.168.0.10  -> physical device
abstract final class Env {
  /// In-memory fake backend; see lib/demo/demo_backend.dart.
  ///   flutter run -d chrome --dart-define=DEMO=true
  static const demoMode = bool.fromEnvironment('DEMO');

  static const useEmulators = bool.fromEnvironment(
    'USE_EMULATORS',
    defaultValue: true,
  );

  static const _emulatorHostOverride = String.fromEnvironment('EMULATOR_HOST');

  /// The Android emulator reaches the host machine at 10.0.2.2.
  static String get emulatorHost {
    if (_emulatorHostOverride.isNotEmpty) return _emulatorHostOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return 'localhost';
  }

  static const authEmulatorPort = 9099;
  static const firestoreEmulatorPort = 8080;
  static const storageEmulatorPort = 9199;
}
