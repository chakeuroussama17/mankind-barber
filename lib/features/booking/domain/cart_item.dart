import 'package:flutter/foundation.dart';

import '../../catalog/domain/barber.dart';
import '../../catalog/domain/service.dart';
import '../../catalog/domain/working_hours.dart';

/// One service the client has picked, with a barber and a time.
/// Lives only on the device until checkout.
@immutable
class CartItem {
  const CartItem({
    required this.id,
    required this.service,
    required this.barber,
    required this.date,
    required this.startMinute,
  });

  final String id;
  final Service service;
  final Barber barber;

  /// Midnight of the appointment day (shop-local).
  final DateTime date;
  final int startMinute;

  int get durationMinutes => service.durationMinutes;
  int get priceCents => service.priceCents;
  int get endMinute => startMinute + durationMinutes;

  DateTime get startAt => date.add(Duration(minutes: startMinute));
  DateTime get endAt => date.add(Duration(minutes: endMinute));

  TimeRange get range => TimeRange(startMinute, endMinute);

  bool isOn(DateTime day) =>
      date.year == day.year && date.month == day.month && date.day == day.day;
}
