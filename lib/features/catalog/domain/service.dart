import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/localized_text.dart';

/// Mirror of `services/{id}`.
class Service {
  const Service({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.durationMinutes,
    this.description = LocalizedText.empty,
    this.iconKey,
    this.imageUrl,
    this.active = true,
    this.sortOrder = 0,
  });

  final String id;
  final LocalizedText name;
  final int priceCents;
  final int durationMinutes;
  final LocalizedText description;

  /// Name of a built-in illustration icon, used when there's no photo.
  final String? iconKey;
  final String? imageUrl;
  final bool active;
  final int sortOrder;

  factory Service.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Service(
      id: doc.id,
      name: LocalizedText.from(d['name']),
      priceCents: (d['priceCents'] as num?)?.toInt() ?? 0,
      durationMinutes: (d['durationMinutes'] as num?)?.toInt() ?? 0,
      description: LocalizedText.from(d['description']),
      iconKey: d['icon'] as String?,
      imageUrl: d['imageUrl'] as String?,
      active: (d['active'] as bool?) ?? true,
      sortOrder: (d['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
