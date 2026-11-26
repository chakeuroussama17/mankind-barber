import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../domain/barber.dart';
import '../domain/service.dart';
import '../domain/shop_settings.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(firestoreProvider)),
);

/// Read access to the public catalog: services, barbers and shop settings.
class CatalogRepository {
  CatalogRepository(this._db);

  final FirebaseFirestore _db;

  // Uses the (active, sortOrder) composite index.
  Stream<List<Service>> watchActiveServices() => _db
      .collection(Collections.services)
      .where('active', isEqualTo: true)
      .orderBy('sortOrder')
      .snapshots()
      .map((s) => s.docs.map(Service.fromDoc).toList());

  // Uses the (active, sortOrder) composite index.
  Stream<List<Barber>> watchActiveBarbers() => _db
      .collection(Collections.barbers)
      .where('active', isEqualTo: true)
      .orderBy('sortOrder')
      .snapshots()
      .map((s) => s.docs.map(Barber.fromDoc).toList());

  Stream<Barber?> watchBarber(String id) => _db
      .collection(Collections.barbers)
      .doc(id)
      .snapshots()
      .map((s) => s.exists ? Barber.fromDoc(s) : null);

  Stream<ShopSettings> watchSettings() => _db
      .collection(Collections.settings)
      .doc('app')
      .snapshots()
      .map(ShopSettings.fromDoc);
}
