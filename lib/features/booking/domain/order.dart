import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/localized_text.dart';
import 'payment.dart';

/// One line on a receipt (snapshot taken at checkout).
class OrderItem {
  const OrderItem({
    required this.bookingId,
    required this.serviceName,
    required this.barberName,
    required this.startAt,
    required this.endAt,
    required this.priceCents,
    required this.durationMinutes,
  });

  final String bookingId;
  final LocalizedText serviceName;
  final String barberName;
  final DateTime startAt;
  final DateTime endAt;
  final int priceCents;
  final int durationMinutes;

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    bookingId: m['bookingId'] as String? ?? '',
    serviceName: LocalizedText.from(m['serviceName']),
    barberName: m['barberName'] as String? ?? '',
    startAt: (m['startAt'] as Timestamp).toDate(),
    endAt: (m['endAt'] as Timestamp).toDate(),
    priceCents: (m['priceCents'] as num?)?.toInt() ?? 0,
    durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 0,
  );
}

/// Mirror of `orders/{id}`: the receipt for one checkout.
class BookingOrder {
  const BookingOrder({
    required this.id,
    required this.code,
    required this.items,
    required this.subtotalCents,
    required this.discountCents,
    required this.totalCents,
    required this.totalMinutes,
    required this.paymentMethod,
    required this.createdAt,
    this.voucherPercent,
  });

  final String id;
  final String code;
  final List<OrderItem> items;
  final int subtotalCents;
  final int discountCents;
  final int totalCents;
  final int totalMinutes;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final int? voucherPercent;

  factory BookingOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    int i(String k) => (d[k] as num?)?.toInt() ?? 0;
    return BookingOrder(
      id: doc.id,
      code: d['code'] as String? ?? '',
      items: [
        for (final m in (d['items'] as List? ?? const []))
          OrderItem.fromMap(Map<String, dynamic>.from(m as Map)),
      ]..sort((a, b) => a.startAt.compareTo(b.startAt)),
      subtotalCents: i('subtotalCents'),
      discountCents: i('discountCents'),
      totalCents: i('totalCents'),
      totalMinutes: i('totalMinutes'),
      paymentMethod: PaymentMethod.parse(d['paymentMethod']),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      voucherPercent: (d['voucherPercent'] as num?)?.toInt(),
    );
  }
}

/// Short, unambiguous receipt codes like "BA-7K3Q9X" (no 0/O, 1/I/L).
abstract final class ReceiptCode {
  static const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    final body = List.generate(
      6,
      (_) => _alphabet[r.nextInt(_alphabet.length)],
    );
    return 'BA-${body.join()}';
  }
}
