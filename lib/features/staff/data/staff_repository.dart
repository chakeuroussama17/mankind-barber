import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/domain/app_user.dart';
import '../../booking/domain/booking.dart';
import '../../catalog/domain/barber.dart';
import '../../catalog/domain/service.dart';
import '../../catalog/domain/shop_settings.dart';
import '../../loyalty/domain/loyalty_rules.dart';
import '../../loyalty/domain/voucher.dart';

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => StaffRepository(ref.watch(firestoreProvider)),
);

/// Result of marking a booking completed.
class CompletionResult {
  const CompletionResult({required this.newCount, this.rewardVoucherCode});
  final int newCount;

  /// Set when this cut earned the client a loyalty voucher.
  final String? rewardVoucherCode;
}

/// Everything barbers and the admin do: agenda, booking status, schedules,
/// catalog management, invites, clients, vouchers and stats.
class StaffRepository {
  StaffRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection(Collections.bookings);

  // ---------- agenda ----------

  /// Bookings in [from, to). Pass [barberId] for one barber (index:
  /// barberId+startAt), or null for the whole shop (admin).
  Stream<List<Booking>> watchBookings({
    String? barberId,
    required DateTime from,
    required DateTime to,
  }) {
    Query<Map<String, dynamic>> q = _bookings;
    if (barberId != null) q = q.where('barberId', isEqualTo: barberId);
    return q
        .where('startAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('startAt', isLessThan: Timestamp.fromDate(to))
        .orderBy('startAt')
        .snapshots()
        .map((s) => s.docs.map(Booking.fromDoc).toList());
  }

  /// Marks a confirmed booking completed in one transaction:
  /// booking -> completed + paid, client's completedCuts + 1, a loyalty
  /// voucher every N cuts, and any voucher applied to the order -> used.
  // TODO(cloud-functions): move into a Firestore trigger (Blaze plan).
  Future<CompletionResult> markCompleted(
    Booking booking, {
    required LoyaltySettings loyalty,
    required String staffUid,
  }) async {
    final bookingRef = _bookings.doc(booking.id);
    final userRef = _db.collection(Collections.users).doc(booking.clientId);
    final voucherRef = booking.voucherId == null
        ? null
        : _db.collection(Collections.vouchers).doc(booking.voucherId);

    return _db.runTransaction((tx) async {
      final bSnap = await tx.get(bookingRef);
      if (BookingStatus.parse(bSnap.data()?['status']) !=
          BookingStatus.confirmed) {
        throw StateError('Booking is not confirmed');
      }
      final uSnap = await tx.get(userRef);
      final vSnap = voucherRef == null ? null : await tx.get(voucherRef);

      final now = FieldValue.serverTimestamp();
      tx.update(bookingRef, {
        'status': BookingStatus.completed.name,
        'paymentStatus': 'paid',
        'completedAt': now,
        'statusBy': staffUid,
      });

      var newCount = 0;
      String? rewardCode;
      if (uSnap.exists) {
        newCount = ((uSnap.data()!['completedCuts'] as num?)?.toInt() ?? 0) + 1;
        tx.update(userRef, {'completedCuts': newCount});

        if (loyalty.enabled &&
            LoyaltyRules.rewardDue(newCount, loyalty.cutsPerReward)) {
          rewardCode = LoyaltyRules.voucherCode(loyalty: true);
          tx.set(_db.collection(Collections.vouchers).doc(), {
            'clientId': booking.clientId,
            'code': rewardCode,
            'percent': loyalty.rewardPercent,
            'source': VoucherSource.loyalty.name,
            'status': VoucherStatus.active.name,
            'expiresAt': Timestamp.fromDate(
              DateTime.now().add(Duration(days: loyalty.voucherValidityDays)),
            ),
            'earnedAtCut': newCount,
            'createdBy': staffUid,
            'createdAt': now,
          });
        }
      }

      if (vSnap != null &&
          vSnap.exists &&
          VoucherStatus.parse(vSnap.data()!['status']) ==
              VoucherStatus.reserved) {
        tx.update(voucherRef!, {
          'status': VoucherStatus.used.name,
          'usedAt': now,
        });
      }
      return CompletionResult(
        newCount: newCount,
        rewardVoucherCode: rewardCode,
      );
    });
  }

  /// No-show or cancelled by the shop: frees the slots and returns a
  /// reserved voucher to the client.
  Future<void> markNotHappened(
    Booking booking,
    BookingStatus status, {
    required String staffUid,
  }) async {
    assert(status == BookingStatus.noShow || status == BookingStatus.cancelled);
    final bookingRef = _bookings.doc(booking.id);
    final voucherRef = booking.voucherId == null
        ? null
        : _db.collection(Collections.vouchers).doc(booking.voucherId);
    await _db.runTransaction((tx) async {
      final vSnap = voucherRef == null ? null : await tx.get(voucherRef);
      tx.update(bookingRef, {
        'status': status.name,
        'statusBy': staffUid,
        if (status == BookingStatus.cancelled)
          'cancelledAt': FieldValue.serverTimestamp(),
      });
      for (final id in booking.lockIds) {
        tx.delete(
          _db.doc('${Collections.barbers}/${booking.barberId}/slotLocks/$id'),
        );
      }
      if (vSnap != null &&
          vSnap.exists &&
          VoucherStatus.parse(vSnap.data()!['status']) ==
              VoucherStatus.reserved) {
        tx.update(voucherRef!, {
          'status': VoucherStatus.active.name,
          'orderId': null,
        });
      }
    });
  }

  // ---------- barbers ----------

  /// All barbers, including inactive ones.
  Stream<List<Barber>> watchAllBarbers() => _db
      .collection(Collections.barbers)
      .orderBy('sortOrder')
      .snapshots()
      .map((s) => s.docs.map(Barber.fromDoc).toList());

  /// Creates or updates a barber. [data] uses the Firestore field names.
  Future<String> saveBarber(String? id, Map<String, dynamic> data) async {
    final col = _db.collection(Collections.barbers);
    if (id == null) {
      final count = (await col.get()).size;
      final ref = col.doc();
      await ref.set({
        'active': true,
        'sortOrder': count,
        'userId': null,
        ...data,
      });
      return ref.id;
    }
    await col.doc(id).update(data);
    return id;
  }

  Future<void> updateSchedule(
    String barberId, {
    required Map<String, dynamic> workingHours,
    required List<String> daysOff,
  }) => _db.collection(Collections.barbers).doc(barberId).update({
    'workingHours': workingHours,
    'daysOff': daysOff,
  });

  // ---------- services ----------

  /// All services, including inactive ones.
  Stream<List<Service>> watchAllServices() => _db
      .collection(Collections.services)
      .orderBy('sortOrder')
      .snapshots()
      .map((s) => s.docs.map(Service.fromDoc).toList());

  Future<void> saveService(String? id, Map<String, dynamic> data) async {
    final col = _db.collection(Collections.services);
    if (id == null) {
      final count = (await col.get()).size;
      await col.doc().set({'active': true, 'sortOrder': count, ...data});
    } else {
      await col.doc(id).update(data);
    }
    await refreshStartingPrices();
  }

  /// Recomputes each barber's denormalized "from" price.
  Future<void> refreshStartingPrices() async {
    final services = await _db
        .collection(Collections.services)
        .where('active', isEqualTo: true)
        .get();
    final price = {
      for (final d in services.docs)
        d.id: (d.data()['priceCents'] as num?)?.toInt() ?? 0,
    };
    final barbers = await _db.collection(Collections.barbers).get();
    final batch = _db.batch();
    for (final b in barbers.docs) {
      final prices = [
        for (final id in (b.data()['serviceIds'] as List? ?? const []))
          ?price[id],
      ];
      batch.update(b.reference, {
        'startingPriceCents': prices.isEmpty
            ? null
            : prices.reduce((a, c) => a < c ? a : c),
      });
    }
    await batch.commit();
  }

  // ---------- invites ----------

  Stream<Map<String, Map<String, dynamic>>> watchInvites() => _db
      .collection(Collections.barberInvites)
      .snapshots()
      .map((s) => {for (final d in s.docs) d.id: d.data()});

  Future<void> inviteBarber({
    required String email,
    required String barberId,
    required String adminUid,
  }) => _db
      .collection(Collections.barberInvites)
      .doc(email.trim().toLowerCase())
      .set({
        'email': email.trim().toLowerCase(),
        'barberId': barberId,
        'status': 'pending',
        'invitedBy': adminUid,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> revokeInvite(String email) =>
      _db.collection(Collections.barberInvites).doc(email).delete();

  // ---------- clients & vouchers ----------

  /// Uses the (role, completedCuts) index.
  Stream<List<AppUser>> watchClients() => _db
      .collection(Collections.users)
      .where('role', isEqualTo: UserRole.client.name)
      .orderBy('completedCuts', descending: true)
      .snapshots()
      .map((s) => s.docs.map(AppUser.fromDoc).toList());

  Future<String> giveVoucher({
    required String clientId,
    required int percent,
    required int validDays,
    required String adminUid,
    String? note,
  }) async {
    final code = LoyaltyRules.voucherCode(loyalty: false);
    await _db.collection(Collections.vouchers).add({
      'clientId': clientId,
      'code': code,
      'percent': percent,
      'source': VoucherSource.manual.name,
      'status': VoucherStatus.active.name,
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(Duration(days: validDays)),
      ),
      'note': note,
      'createdBy': adminUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return code;
  }

  // ---------- settings ----------

  Future<void> saveSettings(Map<String, dynamic> data) => _db
      .collection(Collections.settings)
      .doc('app')
      .set(data, SetOptions(merge: true));

  // ---------- stats ----------

  Future<List<Booking>> bookingsSince(DateTime from) async {
    final s = await _bookings
        .where('startAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .orderBy('startAt')
        .get();
    return s.docs.map(Booking.fromDoc).toList();
  }

  Future<Map<String, int>> orderDiscounts(Iterable<String> orderIds) async {
    final result = <String, int>{};
    for (final id in orderIds.toSet()) {
      final d = await _db.collection(Collections.orders).doc(id).get();
      result[id] = (d.data()?['discountCents'] as num?)?.toInt() ?? 0;
    }
    return result;
  }
}
