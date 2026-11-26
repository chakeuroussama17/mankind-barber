import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/working_hours.dart';
import '../../loyalty/domain/voucher.dart';
import '../data/booking_repository.dart';
import '../domain/booking.dart';
import '../domain/cart_item.dart';
import '../domain/order.dart';
import '../domain/payment.dart';

// ---------- cart ----------

final cartProvider = NotifierProvider<CartController, List<CartItem>>(
  CartController.new,
);

/// The client's cart, kept on the device until checkout. Items are kept
/// sorted by start time.
class CartController extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    // A different user signing in starts with an empty cart.
    ref.watch(authStateProvider.select((a) => a.value?.uid));
    return const [];
  }

  void add(CartItem item) {
    state = [...state, item]..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  void remove(String id) => state = state.where((i) => i.id != id).toList();

  void clear() => state = const [];
}

final cartTotalsProvider = Provider<({int cents, int minutes, int count})>((
  ref,
) {
  final items = ref.watch(cartProvider);
  return (
    cents: items.fold(0, (s, i) => s + i.priceCents),
    minutes: items.fold(0, (s, i) => s + i.durationMinutes),
    count: items.length,
  );
});

// ---------- availability ----------

/// Busy ranges of a barber on a day (from slot locks).
final barberBusyProvider =
    StreamProvider.family<List<TimeRange>, (String, DateTime)>((ref, key) {
      final step = ref.watch(shopSettingsProvider).value?.slotStepMinutes ?? 15;
      return ref
          .watch(bookingRepositoryProvider)
          .watchBusy(key.$1, key.$2, step);
    });

// ---------- my bookings ----------

final myBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(bookingRepositoryProvider).watchMyBookings(uid);
});

final orderProvider = StreamProvider.family<BookingOrder?, String>(
  (ref, id) => ref.watch(bookingRepositoryProvider).watchOrder(id),
);

// ---------- checkout ----------

final checkoutControllerProvider =
    AsyncNotifierProvider.autoDispose<CheckoutController, String?>(
      CheckoutController.new,
    );

/// State holds the new order id once checkout succeeds.
class CheckoutController extends AsyncNotifier<String?> {
  @override
  String? build() => null;

  Future<String?> checkout(PaymentMethod method, {Voucher? voucher}) async {
    final user = ref.read(currentUserProvider).value;
    final items = ref.read(cartProvider);
    if (user == null || items.isEmpty) return null;
    final step = ref.read(shopSettingsProvider).value?.slotStepMinutes ?? 15;

    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref
          .read(bookingRepositoryProvider)
          .checkout(
            user: user,
            items: items,
            paymentMethod: method,
            step: step,
            voucher: voucher,
          ),
    );
    if (!ref.mounted) return null;
    state = result;
    if (result case AsyncData(:final String value)) {
      ref.read(cartProvider.notifier).clear();
      return value;
    }
    return null;
  }
}
