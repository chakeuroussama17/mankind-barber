import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/session.dart';
import '../domain/voucher.dart';

/// The signed-in client's vouchers, newest first.
/// Uses the (clientId, createdAt desc) index.
final myVouchersProvider = StreamProvider<List<Voucher>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref
      .watch(firestoreProvider)
      .collection(Collections.vouchers)
      .where('clientId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Voucher.fromDoc).toList());
});

/// Vouchers that can be applied right now.
final usableVouchersProvider = Provider<List<Voucher>>((ref) {
  final now = DateTime.now();
  final list = ref.watch(myVouchersProvider).value ?? const <Voucher>[];
  return list.where((v) => v.isUsable(now)).toList()
    ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
});

/// Vouchers for any client (admin client sheet).
final clientVouchersProvider = StreamProvider.family<List<Voucher>, String>(
  (ref, clientId) => ref
      .watch(firestoreProvider)
      .collection(Collections.vouchers)
      .where('clientId', isEqualTo: clientId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Voucher.fromDoc).toList()),
);
