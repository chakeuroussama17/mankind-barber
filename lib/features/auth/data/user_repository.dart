import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/app_user.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);

class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(Collections.users).doc(uid);

  /// Emits `null` while the profile document does not exist yet.
  Stream<AppUser?> watchUser(String uid) => _doc(
    uid,
  ).snapshots().map((snap) => snap.exists ? AppUser.fromDoc(snap) : null);

  Future<void> updateProfile(
    String uid, {
    required String name,
    String? phone,
  }) => _doc(uid).update({
    'name': name.trim(),
    'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
  });

  Future<void> setFavorite(
    String uid,
    String barberId, {
    required bool favorite,
  }) => _doc(uid).update({
    'favoriteBarberIds': favorite
        ? FieldValue.arrayUnion([barberId])
        : FieldValue.arrayRemove([barberId]),
  });

  /// Creates `users/{uid}` if it does not exist.
  ///
  /// Normally the profile is a plain `client`. If the admin invited this
  /// email (`barberInvites/{email}` is pending), the profile is created as a
  /// `barber` linked to the invited barber profile, and the invite is marked
  /// accepted, all in one batch. Security rules check the invite, so a
  /// tampered client cannot grant itself a role.
  Future<void> ensureUserDoc(User user, {String? name}) async {
    final ref = _doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;

    final email = (user.email ?? '').toLowerCase();
    final base = <String, dynamic>{
      'name': (name ?? user.displayName ?? '').trim(),
      'email': email,
      'role': UserRole.client.name,
      'phone': user.phoneNumber,
      'photoUrl': user.photoURL,
      'completedCuts': 0,
      'favoriteBarberIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    };

    final invite = email.isEmpty
        ? null
        : await _db.collection(Collections.barberInvites).doc(email).get();
    final barberId = invite?.data()?['barberId'] as String?;
    if (invite == null ||
        !invite.exists ||
        invite.data()!['status'] != 'pending' ||
        barberId == null) {
      await ref.set(base);
      return;
    }

    final batch = _db.batch()
      ..set(ref, {...base, 'role': UserRole.barber.name, 'barberId': barberId})
      ..update(invite.reference, {
        'status': 'accepted',
        'acceptedBy': user.uid,
        'acceptedAt': FieldValue.serverTimestamp(),
      })
      ..update(_db.collection(Collections.barbers).doc(barberId), {
        'userId': user.uid,
      });
    await batch.commit();
  }
}
