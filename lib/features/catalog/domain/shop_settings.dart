import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/localized_text.dart';

class LoyaltySettings {
  const LoyaltySettings({
    this.enabled = true,
    this.cutsPerReward = 5,
    this.rewardPercent = 20,
    this.voucherValidityDays = 30,
  });

  final bool enabled;
  final int cutsPerReward;
  final int rewardPercent;
  final int voucherValidityDays;

  factory LoyaltySettings.fromMap(Object? raw) {
    final m = raw is Map ? raw : const {};
    int i(String k, int fallback) => (m[k] as num?)?.toInt() ?? fallback;
    return LoyaltySettings(
      enabled: (m['enabled'] as bool?) ?? true,
      cutsPerReward: i('cutsPerReward', 5),
      rewardPercent: i('rewardPercent', 20),
      voucherValidityDays: i('voucherValidityDays', 30),
    );
  }
}

class PromoBanner {
  const PromoBanner({
    required this.active,
    required this.title,
    required this.subtitle,
    this.imageUrl,
  });

  final bool active;
  final LocalizedText title;
  final LocalizedText subtitle;
  final String? imageUrl;

  factory PromoBanner.fromMap(Object? raw) {
    final m = raw is Map ? raw : const {};
    return PromoBanner(
      active: (m['active'] as bool?) ?? false,
      title: LocalizedText.from(m['title']),
      subtitle: LocalizedText.from(m['subtitle']),
      imageUrl: m['imageUrl'] as String?,
    );
  }
}

/// Mirror of `settings/app`. Every field has a sensible default so the app
/// works before the admin has saved anything.
class ShopSettings {
  const ShopSettings({
    this.shopName = 'BarberApp',
    this.timezone = 'Asia/Kuala_Lumpur',
    this.currency = 'MYR',
    this.slotStepMinutes = 15,
    this.bookingWindowDays = 30,
    this.minCancelNoticeHours = 2,
    this.minLeadMinutes = 30,
    this.loyalty = const LoyaltySettings(),
    this.promoBanner,
  });

  final String shopName;
  final String timezone;
  final String currency;
  final int slotStepMinutes;
  final int bookingWindowDays;
  final int minCancelNoticeHours;

  /// How soon before a slot a client can still book it today.
  final int minLeadMinutes;
  final LoyaltySettings loyalty;
  final PromoBanner? promoBanner;

  factory ShopSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    if (d == null) return const ShopSettings();
    int i(String k, int fallback) => (d[k] as num?)?.toInt() ?? fallback;
    return ShopSettings(
      shopName: (d['shopName'] as String?) ?? 'BarberApp',
      timezone: (d['timezone'] as String?) ?? 'Asia/Kuala_Lumpur',
      currency: (d['currency'] as String?) ?? 'MYR',
      slotStepMinutes: i('slotStepMinutes', 15),
      bookingWindowDays: i('bookingWindowDays', 30),
      minCancelNoticeHours: i('minCancelNoticeHours', 2),
      minLeadMinutes: i('minLeadMinutes', 30),
      loyalty: LoyaltySettings.fromMap(d['loyalty']),
      promoBanner: d['promoBanner'] == null
          ? null
          : PromoBanner.fromMap(d['promoBanner']),
    );
  }
}
