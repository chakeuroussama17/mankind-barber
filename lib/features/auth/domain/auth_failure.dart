import 'package:firebase_auth/firebase_auth.dart';

/// UI-agnostic auth errors; the presentation layer maps them to l10n strings.
enum AuthFailure {
  invalidCredentials,
  emailInUse,
  weakPassword,
  network,
  tooManyRequests,
  cancelled,
  unknown;

  static AuthFailure fromException(Object error) {
    if (error is AuthFailureException) return error.failure;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email' ||
        'user-disabled' => AuthFailure.invalidCredentials,
        'email-already-in-use' ||
        'account-exists-with-different-credential' => AuthFailure.emailInUse,
        'weak-password' => AuthFailure.weakPassword,
        'network-request-failed' => AuthFailure.network,
        'too-many-requests' => AuthFailure.tooManyRequests,
        'web-context-canceled' || 'canceled' => AuthFailure.cancelled,
        _ => AuthFailure.unknown,
      };
    }
    return AuthFailure.unknown;
  }
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.failure);
  final AuthFailure failure;

  @override
  String toString() => 'AuthFailureException($failure)';
}
