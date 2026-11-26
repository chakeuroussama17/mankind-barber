import 'package:cloud_firestore/cloud_firestore.dart';

enum VoucherSource { loyalty, manual }

/// Stored status. `expired` is never stored; it's derived from [Voucher.expiresAt].
enum VoucherStatus {
  active,

  /// Applied to an order that hasn't been completed yet.
  reserved,
  used,
  expired;

  static VoucherStatus parse(Object? v) => switch (v) {
    'reserved' => reserved,
    'used' => used,
    'expired' => expired,
    _ => active,
  };
}

/// Mirror of `vouchers/{id}`.
class Voucher {
  const Voucher({
    required this.id,
    required this.clientId,
    required this.code,
    required this.percent,
    required this.source,
    required this.status,
    required this.expiresAt,
    this.createdAt,
    this.orderId,
    this.note,
  });

  final String id;
  final String clientId;
  final String code;
  final int percent;
  final VoucherSource source;
  final VoucherStatus status;
  final DateTime expiresAt;
  final DateTime? createdAt;
  final String? orderId;
  final String? note;

  factory Voucher.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Voucher(
      id: doc.id,
      clientId: d['clientId'] as String? ?? '',
      code: d['code'] as String? ?? '',
      percent: (d['percent'] as num?)?.toInt() ?? 0,
      source: d['source'] == 'manual'
          ? VoucherSource.manual
          : VoucherSource.loyalty,
      status: VoucherStatus.parse(d['status']),
      expiresAt: (d['expiresAt'] as Timestamp?)?.toDate() ?? DateTime(2000),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      orderId: d['orderId'] as String?,
      note: d['note'] as String?,
    );
  }

  /// Status as the client should see it right now.
  VoucherStatus effectiveStatus(DateTime now) =>
      status == VoucherStatus.active && !expiresAt.isAfter(now)
      ? VoucherStatus.expired
      : status;

  bool isUsable(DateTime now) => effectiveStatus(now) == VoucherStatus.active;
}
