import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  client,
  barber,
  admin;

  /// Unknown or missing values fall back to the least-privileged role.
  static UserRole parse(Object? value) => switch (value) {
    'admin' => UserRole.admin,
    'barber' => UserRole.barber,
    _ => UserRole.client,
  };

  bool get isStaff => this == UserRole.barber || this == UserRole.admin;
}

/// Mirror of `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
    this.barberId,
    this.completedCuts = 0,
    this.favoriteBarberIds = const [],
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? photoUrl;

  /// Set for barbers/admins: the linked `barbers/{barberId}` profile.
  final String? barberId;

  /// Written only by staff when a booking is marked completed.
  final int completedCuts;
  final List<String> favoriteBarberIds;
  final DateTime? createdAt;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return AppUser(
      uid: doc.id,
      name: (d['name'] as String?) ?? '',
      email: (d['email'] as String?) ?? '',
      role: UserRole.parse(d['role']),
      phone: d['phone'] as String?,
      photoUrl: d['photoUrl'] as String?,
      barberId: d['barberId'] as String?,
      completedCuts: (d['completedCuts'] as num?)?.toInt() ?? 0,
      favoriteBarberIds: List<String>.from(
        (d['favoriteBarberIds'] as List?) ?? const [],
      ),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
