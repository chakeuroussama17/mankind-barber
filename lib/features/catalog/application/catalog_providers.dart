import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';
import '../../auth/application/session.dart';
import '../../auth/data/user_repository.dart';
import '../data/catalog_repository.dart';
import '../domain/barber.dart';
import '../domain/service.dart';
import '../domain/shop_settings.dart';

final servicesProvider = StreamProvider<List<Service>>(
  (ref) => ref.watch(catalogRepositoryProvider).watchActiveServices(),
);

final servicesByIdProvider = Provider<Map<String, Service>>((ref) {
  final services = ref.watch(servicesProvider).value ?? const [];
  return {for (final s in services) s.id: s};
});

final barbersProvider = StreamProvider<List<Barber>>(
  (ref) => ref.watch(catalogRepositoryProvider).watchActiveBarbers(),
);

final barberProvider = StreamProvider.family<Barber?, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).watchBarber(id),
);

final shopSettingsProvider = StreamProvider<ShopSettings>(
  (ref) => ref.watch(catalogRepositoryProvider).watchSettings(),
);

// ---------- search ----------

/// Free-text search typed on the Search tab.
final searchQueryProvider = NotifierProvider<_StringNotifier, String>(
  _StringNotifier.new,
);

/// Selected service filter on the Search tab (null = all services).
final serviceFilterProvider =
    NotifierProvider<_NullableStringNotifier, String?>(
      _NullableStringNotifier.new,
    );

class _StringNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

class _NullableStringNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? value) => state = value;
}

/// Barbers matching the search text (name or any offered service, in any
/// language) and the selected service filter.
final searchResultsProvider = Provider<AsyncValue<List<Barber>>>((ref) {
  final query = ref.watch(searchQueryProvider).trim();
  final serviceId = ref.watch(serviceFilterProvider);
  final servicesById = ref.watch(servicesByIdProvider);

  return ref.watch(barbersProvider).whenData((barbers) {
    return filterBarbers(
      barbers,
      query: query,
      serviceId: serviceId,
      serviceNames: {for (final e in servicesById.entries) e.key: e.value.name},
    );
  });
});

/// Services whose name or description matches the search text.
final serviceSearchResultsProvider = Provider<AsyncValue<List<Service>>>((ref) {
  final q = ref.watch(searchQueryProvider).trim();
  return ref
      .watch(servicesProvider)
      .whenData(
        (all) => q.isEmpty
            ? all
            : all
                  .where((s) => s.name.contains(q) || s.description.contains(q))
                  .toList(),
      );
});

/// Pure filter, unit-tested in test/catalog_test.dart.
List<Barber> filterBarbers(
  List<Barber> barbers, {
  String query = '',
  String? serviceId,
  Map<String, LocalizedText> serviceNames = const {},
}) {
  final q = query.trim().toLowerCase();
  return barbers.where((b) {
    if (serviceId != null && !b.serviceIds.contains(serviceId)) return false;
    if (q.isEmpty) return true;
    if (b.name.toLowerCase().contains(q)) return true;
    return b.serviceIds.any((id) => serviceNames[id]?.contains(q) ?? false);
  }).toList();
}

// ---------- favourites ----------

final favoriteIdsProvider = Provider<Set<String>>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user?.favoriteBarberIds.toSet() ?? const {};
});

final favoriteBarbersProvider = Provider<AsyncValue<List<Barber>>>((ref) {
  final ids = ref.watch(favoriteIdsProvider);
  return ref
      .watch(barbersProvider)
      .whenData((all) => all.where((b) => ids.contains(b.id)).toList());
});

final favoritesControllerProvider = Provider<FavoritesController>(
  FavoritesController.new,
);

class FavoritesController {
  FavoritesController(this._ref);
  final Ref _ref;

  Future<void> toggle(String barberId) async {
    final user = _ref.read(currentUserProvider).value;
    if (user == null) return;
    final isFav = user.favoriteBarberIds.contains(barberId);
    await _ref
        .read(userRepositoryProvider)
        .setFavorite(user.uid, barberId, favorite: !isFav);
  }
}
