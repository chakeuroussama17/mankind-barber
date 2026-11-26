import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/format/formatters.dart';
import '../../../core/models/localized_text.dart';
import 'working_hours.dart';

enum DayStatus { open, closed, dayOff }

/// Mirror of `barbers/{id}`.
class Barber {
  const Barber({
    required this.id,
    required this.name,
    required this.bio,
    required this.serviceIds,
    required this.workingHours,
    this.photoUrl,
    this.rating = 0,
    this.ratingCount = 0,
    this.startingPriceCents,
    this.daysOff = const {},
    this.active = true,
    this.sortOrder = 0,
    this.userId,
  });

  final String id;
  final String name;
  final LocalizedText bio;
  final String? photoUrl;
  final double rating;
  final int ratingCount;
  final List<String> serviceIds;

  /// Denormalized cheapest service price, kept up to date by the admin
  /// screens so the home grid needs no extra reads.
  final int? startingPriceCents;
  final WeeklySchedule workingHours;

  /// Dates as "yyyy-MM-dd" in shop-local time.
  final Set<String> daysOff;
  final bool active;
  final int sortOrder;

  /// The linked user account, once the barber has signed up.
  final String? userId;

  factory Barber.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Barber(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      bio: LocalizedText.from(d['bio']),
      photoUrl: d['photoUrl'] as String?,
      rating: (d['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (d['ratingCount'] as num?)?.toInt() ?? 0,
      serviceIds: List<String>.from((d['serviceIds'] as List?) ?? const []),
      startingPriceCents: (d['startingPriceCents'] as num?)?.toInt(),
      workingHours: WeeklySchedule.fromMap(d['workingHours']),
      daysOff: Set<String>.from((d['daysOff'] as List?) ?? const []),
      active: (d['active'] as bool?) ?? true,
      sortOrder: (d['sortOrder'] as num?)?.toInt() ?? 0,
      userId: d['userId'] as String?,
    );
  }

  DayStatus statusOn(DateTime date) {
    if (daysOff.contains(Formatters.dateKey(date))) return DayStatus.dayOff;
    return workingHours.forWeekday(date.weekday).isOpen
        ? DayStatus.open
        : DayStatus.closed;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
