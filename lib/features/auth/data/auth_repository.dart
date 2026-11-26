import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/env.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/auth_failure.dart';
import 'user_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(userRepositoryProvider),
  ),
);

class AuthRepository {
  AuthRepository(this._auth, this._users);

  final FirebaseAuth _auth;
  final UserRepository _users;
  bool _googleInitialized = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _users.ensureUserDoc(cred.user!);
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _users.ensureUserDoc(user, name: name);
  }

  Future<void> signInWithGoogle() async {
    final UserCredential cred;
    if (kIsWeb) {
      // On web, Firebase handles the Google popup itself (also with the
      // emulator, which serves a fake account picker).
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else if (Env.demoMode || Env.useEmulators) {
      // The Auth emulator serves its own fake Google account picker, so no
      // OAuth client is needed during local development.
      cred = await _auth.signInWithProvider(GoogleAuthProvider());
    } else {
      final google = GoogleSignIn.instance;
      if (!_googleInitialized) {
        // serverClientId comes from the Web OAuth client of the real project
        // (set via --dart-define=GOOGLE_SERVER_CLIENT_ID=...).
        const serverClientId = String.fromEnvironment(
          'GOOGLE_SERVER_CLIENT_ID',
        );
        await google.initialize(
          serverClientId: serverClientId.isEmpty ? null : serverClientId,
        );
        _googleInitialized = true;
      }
      final GoogleSignInAccount account;
      try {
        account = await google.authenticate();
      } on GoogleSignInException catch (e) {
        throw AuthFailureException(
          e.code == GoogleSignInExceptionCode.canceled
              ? AuthFailure.cancelled
              : AuthFailure.unknown,
        );
      }
      final idToken = account.authentication.idToken;
      cred = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    }
    await _users.ensureUserDoc(cred.user!);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() async {
    if (_googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }
}
