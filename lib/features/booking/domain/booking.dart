import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/localized_text.dart';

enum BookingStatus {
  confirmed,
  completed,
  cancelled,
  noShow;

  static BookingStatus parse(Object? v) => switch (v) {
    'completed' => completed,
    'cancelled' => cancelled,
    'noShow' => noShow,
    _ => confirmed,
  };
}

/// Mirror of `bookings/{id}`: one service with one barber at one time.
/// Several bookings made together share an [orderId] and receipt [code].
class Booking {
  const Booking({
    required this.id,
    required this.clientId,
    required this.barberId,
    required this.barberName,
    required this.serviceId,
    required this.serviceName,
    required this.priceCents,
    required this.durationMinutes,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.orderId,
    this.code,
    this.lockIds = const [],
    this.clientName = '',
    this.clientPhone,
    this.voucherId,
  });

  final String id;
  final String clientId;
  final String barberId;
  final String barberName;
  final String serviceId;
  final LocalizedText serviceName;
  final int priceCents;
  final int durationMinutes;
  final DateTime startAt;
  final DateTime endAt;
  final BookingStatus status;
  final String? orderId;
  final String? code;
  final List<String> lockIds;
  final String clientName;
  final String? clientPhone;

  /// Voucher applied to this booking's order, if any.
  final String? voucherId;

  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    DateTime ts(Object? v) =>
        (v as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0);
    return Booking(
      id: doc.id,
      clientId: d['clientId'] as String? ?? '',
      barberId: d['barberId'] as String? ?? '',
      barberName: d['barberName'] as String? ?? '',
      serviceId: d['serviceId'] as String? ?? '',
      serviceName: LocalizedText.from(d['serviceName']),
      priceCents: (d['priceCents'] as num?)?.toInt() ?? 0,
      durationMinutes: (d['durationMinutes'] as num?)?.toInt() ?? 0,
      startAt: ts(d['startAt']),
      endAt: ts(d['endAt']),
      status: BookingStatus.parse(d['status']),
      orderId: d['orderId'] as String?,
      code: d['code'] as String?,
      lockIds: List<String>.from((d['lockIds'] as List?) ?? const []),
      clientName: d['clientName'] as String? ?? '',
      clientPhone: d['clientPhone'] as String?,
      voucherId: d['voucherId'] as String?,
    );
  }

  bool get isUpcoming =>
      status == BookingStatus.confirmed && endAt.isAfter(DateTime.now());

  /// Clients may cancel confirmed bookings until [noticeHours] before start.
  bool canCancel(DateTime now, int noticeHours) =>
      status == BookingStatus.confirmed &&
      startAt.difference(now) >= Duration(hours: noticeHours);
}
