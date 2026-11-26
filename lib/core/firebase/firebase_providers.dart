import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridable in tests with fakes.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (_) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

final storageProvider = Provider<FirebaseStorage>(
  (_) => FirebaseStorage.instance,
);

/// Central list of collection names, mirrored in firestore.rules.
abstract final class Collections {
  static const users = 'users';
  static const barbers = 'barbers';
  static const services = 'services';
  static const bookings = 'bookings';
  static const orders = 'orders';
  static const vouchers = 'vouchers';
  static const settings = 'settings';
  static const barberInvites = 'barberInvites';
}
