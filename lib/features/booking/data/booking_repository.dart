import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/format/formatters.dart';
import '../../auth/domain/app_user.dart';
import '../../catalog/domain/working_hours.dart';
import '../../loyalty/domain/loyalty_rules.dart';
import '../../loyalty/domain/voucher.dart';
import '../domain/booking.dart';
import '../domain/cart_item.dart';
import '../domain/order.dart';
import '../domain/payment.dart';
import '../domain/slot_engine.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(firestoreProvider)),
);

/// Thrown when a slot in the cart was taken by someone else before checkout.
class SlotTakenException implements Exception {
  const SlotTakenException(this.cartItemId);
  final String cartItemId;
}

/// Thrown when a cart time is no longer in the future.
class SlotInPastException implements Exception {
  const SlotInPastException(this.cartItemId);
  final String cartItemId;
}

class CancelTooLateException implements Exception {
  const CancelTooLateException();
}

/// Thrown when the chosen voucher was used, expired or removed meanwhile.
class VoucherUnavailableException implements Exception {
  const VoucherUnavailableException();
}

class BookingRepository {
  BookingRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _locks(String barberId) =>
      _db.collection(Collections.barbers).doc(barberId).collection('slotLocks');

  /// Busy ranges for a barber on a day, from slot locks (no client data).
  Stream<List<TimeRange>> watchBusy(String barberId, DateTime day, int step) =>
      _locks(barberId)
          .where('date', isEqualTo: Formatters.dateKey(day))
          .snapshots()
          .map(
            (s) => [
              for (final d in s.docs)
                if (d.data()['minute'] case final int m) TimeRange(m, m + step),
            ],
          );

  Stream<List<Booking>> watchMyBookings(String uid) => _db
      .collection(Collections.bookings)
      .where('clientId', isEqualTo: uid)
      .orderBy('startAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Booking.fromDoc).toList());

  Stream<BookingOrder?> watchOrder(String orderId) => _db
      .collection(Collections.orders)
      .doc(orderId)
      .snapshots()
      .map((s) => s.exists ? BookingOrder.fromDoc(s) : null);

  /// Books every cart item atomically and returns the new order id.
  ///
  /// In one transaction: checks that each item's slot locks are still free,
  /// then writes the locks, one booking per item, and the order (receipt).
  /// If any slot was taken meanwhile, nothing is written.
  // TODO(cloud-functions): move to a callable function so prices and
  // totals are computed server-side. Rules already verify each booking's
  // price and duration against the service.
  Future<String> checkout({
    required AppUser user,
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    required int step,
    Voucher? voucher,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    for (final item in items) {
      if (!item.startAt.isAfter(current)) throw SlotInPastException(item.id);
    }

    final orderRef = _db.collection(Collections.orders).doc();
    final code = ReceiptCode.generate();
    final plans = [
      for (final item in items)
        (
          item: item,
          bookingRef: _db.collection(Collections.bookings).doc(),
          lockIds: SlotEngine.lockIds(
            item.date,
            item.startMinute,
            item.durationMinutes,
            step: step,
          ),
        ),
    ];

    final voucherRef = voucher == null
        ? null
        : _db.collection(Collections.vouchers).doc(voucher.id);
    final subtotal = items.fold<int>(0, (s, i) => s + i.priceCents);
    final discount = voucher == null
        ? 0
        : LoyaltyRules.discountCents(subtotal, voucher.percent);

    await _db.runTransaction((tx) async {
      // 1. Reads: the voucher must still be usable, every lock must be free.
      if (voucherRef != null) {
        final snap = await tx.get(voucherRef);
        if (!snap.exists ||
            !Voucher.fromDoc(snap).isUsable(current) ||
            snap.data()!['clientId'] != user.uid) {
          throw const VoucherUnavailableException();
        }
      }
      for (final plan in plans) {
        for (final id in plan.lockIds) {
          final snap = await tx.get(_locks(plan.item.barber.id).doc(id));
          if (snap.exists) throw SlotTakenException(plan.item.id);
        }
      }

      // 2. Writes.
      final createdAt = FieldValue.serverTimestamp();
      for (final plan in plans) {
        final item = plan.item;
        for (final id in plan.lockIds) {
          final minute =
              int.parse(id.substring(9, 11)) * 60 +
              int.parse(id.substring(11, 13));
          tx.set(_locks(item.barber.id).doc(id), {
            'bookingId': plan.bookingRef.id,
            'clientId': user.uid,
            'date': Formatters.dateKey(item.date),
            'minute': minute,
          });
        }
        tx.set(plan.bookingRef, {
          'orderId': orderRef.id,
          'code': code,
          'clientId': user.uid,
          'clientName': user.name,
          'clientPhone': user.phone,
          'barberId': item.barber.id,
          'barberName': item.barber.name,
          'serviceId': item.service.id,
          'serviceName': item.service.name.toJson(),
          'priceCents': item.priceCents,
          'durationMinutes': item.durationMinutes,
          'startAt': Timestamp.fromDate(item.startAt),
          'endAt': Timestamp.fromDate(item.endAt),
          'dateKey': Formatters.dateKey(item.date),
          'lockIds': plan.lockIds,
          'status': BookingStatus.confirmed.name,
          'paymentMethod': paymentMethod.id,
          'paymentStatus': PaymentStatus.unpaid.name,
          'voucherId': voucher?.id,
          'createdAt': createdAt,
        });
      }

      if (voucherRef != null) {
        tx.update(voucherRef, {
          'status': VoucherStatus.reserved.name,
          'orderId': orderRef.id,
        });
      }

      tx.set(orderRef, {
        'code': code,
        'clientId': user.uid,
        'clientName': user.name,
        'status': BookingStatus.confirmed.name,
        'paymentMethod': paymentMethod.id,
        'paymentStatus': PaymentStatus.unpaid.name,
        'subtotalCents': subtotal,
        'discountCents': discount,
        'totalCents': subtotal - discount,
        'voucherId': voucher?.id,
        'voucherPercent': voucher?.percent,
        'totalMinutes': items.fold<int>(0, (s, i) => s + i.durationMinutes),
        'items': [
          for (final plan in plans)
            {
              'bookingId': plan.bookingRef.id,
              'serviceId': plan.item.service.id,
              'serviceName': plan.item.service.name.toJson(),
              'barberId': plan.item.barber.id,
              'barberName': plan.item.barber.name,
              'startAt': Timestamp.fromDate(plan.item.startAt),
              'endAt': Timestamp.fromDate(plan.item.endAt),
              'priceCents': plan.item.priceCents,
              'durationMinutes': plan.item.durationMinutes,
            },
        ],
        'createdAt': createdAt,
      });
    });

    await PaymentGateways.forMethod(
      paymentMethod,
    ).charge(orderId: orderRef.id, amountCents: subtotal - discount);
    return orderRef.id;
  }

  /// Cancels a booking and frees its slots, if it's not too late.
  Future<void> cancel(Booking booking, {required int noticeHours}) async {
    if (!booking.canCancel(DateTime.now(), noticeHours)) {
      throw const CancelTooLateException();
    }
    await _db.runTransaction((tx) async {
      final ref = _db.collection(Collections.bookings).doc(booking.id);
      final snap = await tx.get(ref);
      if (BookingStatus.parse(snap.data()?['status']) !=
          BookingStatus.confirmed) {
        return; // already cancelled/completed elsewhere
      }
      final voucherRef = booking.voucherId == null
          ? null
          : _db.collection(Collections.vouchers).doc(booking.voucherId);
      final voucherSnap = voucherRef == null ? null : await tx.get(voucherRef);

      tx.update(ref, {
        'status': BookingStatus.cancelled.name,
        'cancelledAt': FieldValue.serverTimestamp(),
      });
      for (final id in booking.lockIds) {
        tx.delete(_locks(booking.barberId).doc(id));
      }
      // Give the voucher back if it was only reserved by this order.
      if (voucherSnap != null &&
          voucherSnap.exists &&
          VoucherStatus.parse(voucherSnap.data()!['status']) ==
              VoucherStatus.reserved) {
        tx.update(voucherRef!, {
          'status': VoucherStatus.active.name,
          'orderId': null,
        });
      }
    });
  }
}
