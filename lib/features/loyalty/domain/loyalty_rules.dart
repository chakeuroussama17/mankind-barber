import 'dart:math';

/// Pure loyalty maths, unit-tested in test/loyalty_test.dart.
///
/// TODO(cloud-functions): the reward is issued client-side by staff inside
/// the "mark completed" transaction, guarded by security rules. Move it to a
/// Firestore trigger on bookings/{id} once the project is on the Blaze plan.
abstract final class LoyaltyRules {
  /// True when reaching [newCount] completed cuts earns a reward.
  static bool rewardDue(int newCount, int cutsPerReward) =>
      cutsPerReward > 0 && newCount > 0 && newCount % cutsPerReward == 0;

  /// Cuts done in the current cycle (0..cutsPerReward-1) and cuts remaining.
  static ({int done, int remaining}) progress(
    int completedCuts,
    int cutsPerReward,
  ) {
    if (cutsPerReward <= 0) return (done: 0, remaining: 0);
    final done = completedCuts % cutsPerReward;
    return (done: done, remaining: cutsPerReward - done);
  }

  /// Discount in sen, rounded down so the shop never gives more than promised.
  static int discountCents(int subtotalCents, int percent) =>
      (subtotalCents * percent.clamp(0, 100)) ~/ 100;

  /// "LOYAL-7K3Q" / "GIFT-7K3Q" style voucher codes.
  static String voucherCode({required bool loyalty, Random? random}) {
    const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final r = random ?? Random.secure();
    final body = List.generate(
      4,
      (_) => alphabet[r.nextInt(alphabet.length)],
    ).join();
    return '${loyalty ? 'LOYAL' : 'GIFT'}-$body';
  }
}
