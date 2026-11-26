import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/user_repository.dart';
import '../domain/app_user.dart';

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// The signed-in user's Firestore profile (`users/{uid}`), or null.
///
/// If a user is authenticated but has no profile yet (for example, the app
/// was killed between sign-up and profile creation), the profile is created.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) return Stream.value(null);

  final users = ref.watch(userRepositoryProvider);
  var repairAttempted = false;
  return users.watchUser(authUser.uid).map((appUser) {
    if (appUser == null && !repairAttempted) {
      repairAttempted = true;
      users.ensureUserDoc(authUser);
    }
    return appUser;
  });
});

enum SessionStatus { loading, signedOut, signedIn }

/// Everything routing needs to know about who is using the app.
class Session {
  const Session._(this.status, [this.role]);

  const Session.loading() : this._(SessionStatus.loading);
  const Session.signedOut() : this._(SessionStatus.signedOut);
  const Session.signedIn(UserRole role) : this._(SessionStatus.signedIn, role);

  final SessionStatus status;
  final UserRole? role;

  @override
  bool operator ==(Object other) =>
      other is Session && other.status == status && other.role == role;

  @override
  int get hashCode => Object.hash(status, role);

  @override
  String toString() => 'Session($status, $role)';
}

final sessionProvider = Provider<Session>((ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.isLoading && !auth.hasValue) return const Session.loading();
  if (auth.value == null) return const Session.signedOut();

  final profile = ref.watch(currentUserProvider);
  final user = profile.value;
  // Signed in, but the profile is still loading or being created.
  if (user == null) return const Session.loading();
  return Session.signedIn(user.role);
});
