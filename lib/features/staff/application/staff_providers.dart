import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../booking/domain/booking.dart';
import '../../catalog/domain/barber.dart';
import '../../catalog/domain/service.dart';
import '../data/staff_repository.dart';

/// Agenda filter: which barber's bookings to show. `null` = whole shop
/// (admin only). Defaults to the signed-in staff member's own profile.
final agendaBarberProvider = NotifierProvider<AgendaBarberController, String?>(
  AgendaBarberController.new,
);

class AgendaBarberController extends Notifier<String?> {
  @override
  String? build() {
    final user = ref.watch(currentUserProvider).value;
    // Admin starts on the whole shop; barbers only ever see their own.
    if (user?.role == UserRole.admin) return null;
    return user?.barberId;
  }

  void set(String? barberId) => state = barberId;
}

/// Bookings on one day for the agenda's selected barber (or everyone).
final agendaDayProvider = StreamProvider.family<List<Booking>, DateTime>((
  ref,
  day,
) {
  final from = DateUtils.dateOnly(day);
  return ref
      .watch(staffRepositoryProvider)
      .watchBookings(
        barberId: ref.watch(agendaBarberProvider),
        from: from,
        to: from.add(const Duration(days: 1)),
      );
});

/// Next 7 days of bookings (for the per-day counts on the date strip).
final agendaWeekProvider = StreamProvider<List<Booking>>((ref) {
  final from = DateUtils.dateOnly(DateTime.now());
  return ref
      .watch(staffRepositoryProvider)
      .watchBookings(
        barberId: ref.watch(agendaBarberProvider),
        from: from,
        to: from.add(const Duration(days: 14)),
      );
});

final allBarbersProvider = StreamProvider<List<Barber>>(
  (ref) => ref.watch(staffRepositoryProvider).watchAllBarbers(),
);

final allServicesProvider = StreamProvider<List<Service>>(
  (ref) => ref.watch(staffRepositoryProvider).watchAllServices(),
);

final invitesProvider = StreamProvider<Map<String, Map<String, dynamic>>>(
  (ref) => ref.watch(staffRepositoryProvider).watchInvites(),
);

final clientsProvider = StreamProvider<List<AppUser>>(
  (ref) => ref.watch(staffRepositoryProvider).watchClients(),
);

// ---------- stats ----------

class ShopStats {
  const ShopStats({
    required this.total,
    required this.completed,
    required this.upcoming,
    required this.cancelled,
    required this.noShow,
    required this.revenueCents,
    required this.expectedCents,
    required this.perBarber,
    required this.perService,
  });

  final int total;
  final int completed;
  final int upcoming;
  final int cancelled;
  final int noShow;

  /// Completed bookings, after voucher discounts.
  final int revenueCents;

  /// Confirmed (not yet completed) bookings at full price.
  final int expectedCents;

  /// barberName -> completed count, sorted desc.
  final List<(String, int)> perBarber;

  /// service id -> booking count (excluding cancelled), sorted desc.
  final List<(String, int)> perService;

  static ShopStats from(List<Booking> bookings, Map<String, int> discounts) {
    int count(BookingStatus s) => bookings.where((b) => b.status == s).length;
    final completed = bookings.where(
      (b) => b.status == BookingStatus.completed,
    );

    // A voucher discount belongs to the order; spread it over its bookings.
    final perOrder = <String, int>{};
    for (final b in completed) {
      if (b.orderId != null) {
        perOrder[b.orderId!] = (perOrder[b.orderId!] ?? 0) + 1;
      }
    }
    var revenue = 0;
    for (final b in completed) {
      final d = b.orderId == null ? 0 : (discounts[b.orderId] ?? 0);
      revenue += b.priceCents - (d == 0 ? 0 : d ~/ perOrder[b.orderId]!);
    }

    final byBarber = <String, int>{};
    for (final b in completed) {
      byBarber[b.barberName] = (byBarber[b.barberName] ?? 0) + 1;
    }
    final byService = <String, int>{};
    for (final b in bookings.where(
      (b) => b.status != BookingStatus.cancelled,
    )) {
      byService[b.serviceId] = (byService[b.serviceId] ?? 0) + 1;
    }
    List<(String, int)> sorted(Map<String, int> m) =>
        [for (final e in m.entries) (e.key, e.value)]
          ..sort((a, b) => b.$2.compareTo(a.$2));

    return ShopStats(
      total: bookings.length,
      completed: completed.length,
      upcoming: count(BookingStatus.confirmed),
      cancelled: count(BookingStatus.cancelled),
      noShow: count(BookingStatus.noShow),
      revenueCents: revenue,
      expectedCents: bookings
          .where((b) => b.status == BookingStatus.confirmed)
          .fold(0, (s, b) => s + b.priceCents),
      perBarber: sorted(byBarber),
      perService: sorted(byService),
    );
  }
}

/// Stats for the last N days (plus anything already booked ahead).
final statsProvider = FutureProvider.family<ShopStats, int>((ref, days) async {
  final repo = ref.watch(staffRepositoryProvider);
  final from = DateUtils.dateOnly(
    DateTime.now(),
  ).subtract(Duration(days: days));
  final bookings = await repo.bookingsSince(from);
  final withVoucher = bookings
      .where((b) => b.voucherId != null && b.orderId != null)
      .map((b) => b.orderId!);
  final discounts = await repo.orderDiscounts(withVoucher);
  return ShopStats.from(bookings, discounts);
});
