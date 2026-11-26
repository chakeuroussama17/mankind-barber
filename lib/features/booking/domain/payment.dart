/// How the client pays. Only [cashAtShop] is enabled for now.
///
/// To add online payments later: add a value here, implement a
/// [PaymentGateway] for the provider (e.g. Stripe, Billplz, iPay88),
/// register it in [PaymentGateways], and set [PaymentMethod.available].
enum PaymentMethod {
  cashAtShop('cash_at_shop', available: true),
  online('online', available: false);

  const PaymentMethod(this.id, {required this.available});

  final String id;
  final bool available;

  static PaymentMethod parse(Object? v) =>
      values.firstWhere((m) => m.id == v, orElse: () => cashAtShop);
}

enum PaymentStatus { unpaid, paid, refunded }

class PaymentResult {
  const PaymentResult(this.status, {this.reference});
  final PaymentStatus status;
  final String? reference;
}

/// One implementation per payment provider.
abstract interface class PaymentGateway {
  PaymentMethod get method;

  /// Called after the booking is saved. Cash is settled at the shop, so it
  /// returns [PaymentStatus.unpaid] immediately.
  Future<PaymentResult> charge({
    required String orderId,
    required int amountCents,
  });
}

class CashAtShopGateway implements PaymentGateway {
  const CashAtShopGateway();

  @override
  PaymentMethod get method => PaymentMethod.cashAtShop;

  @override
  Future<PaymentResult> charge({
    required String orderId,
    required int amountCents,
  }) async => const PaymentResult(PaymentStatus.unpaid);
}

abstract final class PaymentGateways {
  static PaymentGateway forMethod(PaymentMethod method) => switch (method) {
    PaymentMethod.cashAtShop => const CashAtShopGateway(),
    // TODO(payments): plug in an online provider here.
    PaymentMethod.online => throw UnsupportedError(
      'Online payment is not available yet',
    ),
  };
}
