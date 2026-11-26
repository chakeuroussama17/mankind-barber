import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/auth_failure.dart';

/// Drives the auth screens. State is `AsyncLoading` while a request runs and
/// `AsyncError(AuthFailure)` when it fails.
final authControllerProvider =
    AsyncNotifierProvider.autoDispose<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> signIn(String email, String password) =>
      _run(() => _repo.signInWithEmail(email, password));

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => _repo.signUpWithEmail(name: name, email: email, password: password),
  );

  Future<void> signInWithGoogle() => _run(_repo.signInWithGoogle);

  Future<bool> sendPasswordReset(String email) async {
    await _run(() => _repo.sendPasswordReset(email));
    return ref.mounted && !state.hasError;
  }

  Future<void> signOut() => _run(_repo.signOut);

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      if (ref.mounted) state = const AsyncData(null);
    } catch (e, st) {
      final failure = AuthFailure.fromException(e);
      if (!ref.mounted) return;
      // A cancelled Google picker is not an error worth showing.
      state = failure == AuthFailure.cancelled
          ? const AsyncData(null)
          : AsyncError(failure, st);
    }
  }
}
