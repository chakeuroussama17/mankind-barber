// In-memory Firebase replacement for demo/preview runs:
//
//   flutter run -d chrome --dart-define=DEMO=true
//
// No emulators, no Java, no Firebase project. Data comes from
// assets/demo/demo_data.json (also used by tool/seed), lives in memory and
// resets on every restart. Security rules are NOT enforced in this mode.
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format/formatters.dart';
import '../features/auth/domain/app_user.dart';
import '../features/booking/domain/slot_engine.dart';
import '../features/catalog/domain/working_hours.dart';

class DemoAccount {
  const DemoAccount({
    required this.uid,
    required this.email,
    required this.password,
    required this.name,
    required this.role,
  });

  final String uid;
  final String email;
  final String password;
  final String name;
  final UserRole role;
}

/// Accounts that can sign in (users with a password in the JSON).
/// Overridden in demo mode; empty otherwise.
final demoAccountsProvider = Provider<List<DemoAccount>>((_) => const []);

class DemoBackend {
  DemoBackend._(this.auth, this.firestore, this.accounts);

  final DemoFirebaseAuth auth;
  final FirebaseFirestore firestore;
  final List<DemoAccount> accounts;

  static Future<DemoBackend> load() async {
    final raw = await rootBundle.loadString('assets/demo/demo_data.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final accounts = [
      for (final u in (data['users'] as List).cast<Map<String, dynamic>>())
        if (u['password'] != null)
          DemoAccount(
            uid: u['uid'] as String,
            email: u['email'] as String,
            password: u['password'] as String,
            name: u['name'] as String,
            role: UserRole.parse(u['role']),
          ),
    ];
    final db = FakeFirebaseFirestore();
    await _seed(db, data);
    return DemoBackend._(DemoFirebaseAuth(accounts), db, accounts);
  }
}

/// [MockFirebaseAuth] only knows one user; this keeps an account list and
/// checks passwords so every role can be tried.
class DemoFirebaseAuth extends MockFirebaseAuth {
  DemoFirebaseAuth(List<DemoAccount> accounts)
    : _accounts = {for (final a in accounts) a.email: a},
      super(signedIn: false);

  final Map<String, DemoAccount> _accounts;

  static const _googleDemo = DemoAccount(
    uid: 'google-demo-uid',
    email: 'google.demo@gmail.com',
    password: '',
    name: 'Google Demo',
    role: UserRole.client,
  );

  MockUser _userFor(DemoAccount a) =>
      _DemoUser(uid: a.uid, email: a.email, displayName: a.name);

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _latency();
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    mockUser = _userFor(account);
    return super.signInWithCredential(null);
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _latency();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw FirebaseAuthException(code: 'email-already-in-use');
    }
    if (password.length < 6) {
      throw FirebaseAuthException(code: 'weak-password');
    }
    final account = DemoAccount(
      uid: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      email: key,
      password: password,
      name: '',
      role: UserRole.client,
    );
    _accounts[key] = account;
    mockUser = _userFor(account);
    return super.signInWithCredential(null);
  }

  @override
  Future<UserCredential> signInWithPopup(AuthProvider provider) async {
    await _latency();
    mockUser = _userFor(_googleDemo);
    return super.signInWithCredential(null);
  }

  @override
  Future<UserCredential> signInWithProvider(AuthProvider provider) async {
    await _latency();
    mockUser = _userFor(_googleDemo);
    return super.signInWithCredential(null);
  }

  /// Makes loading states visible, like a real network call.
  Future<void> _latency() =>
      Future<void>.delayed(const Duration(milliseconds: 600));
}

/// [MockUser.photoURL] falls back to a remote sample image; demo users have
/// no photo, so the app shows initials like it will for real new users.
// ignore: must_be_immutable
class _DemoUser extends MockUser {
  _DemoUser({super.uid, super.email, super.displayName});

  String? _photo;

  @override
  String? get photoURL => _photo;

  @override
  Future<void> updatePhotoURL(String? value) async => _photo = value;
}

Future<void> _seed(FirebaseFirestore db, Map<String, dynamic> data) async {
  final batch = db.batch();
  final now = Timestamp.now();

  batch.set(db.doc('settings/app'), data['settings'] as Map<String, dynamic>);

  final services = (data['services'] as List).cast<Map<String, dynamic>>();
  final priceOf = <String, int>{};
  for (var i = 0; i < services.length; i++) {
    final s = Map<String, dynamic>.of(services[i]);
    final id = s.remove('id') as String;
    priceOf[id] = s['priceCents'] as int;
    batch.set(db.doc('services/$id'), {...s, 'active': true, 'sortOrder': i});
  }

  final schedules = data['schedules'] as Map<String, dynamic>;
  final barbers = (data['barbers'] as List).cast<Map<String, dynamic>>();
  for (var i = 0; i < barbers.length; i++) {
    final b = Map<String, dynamic>.of(barbers[i]);
    final id = b.remove('id') as String;
    final template = b.remove('schedule') as String;
    final serviceIds = (b['serviceIds'] as List).cast<String>();
    batch.set(db.doc('barbers/$id'), {
      ...b,
      'photoUrl': null,
      'active': true,
      'sortOrder': i,
      'workingHours': schedules[template],
      'startingPriceCents': serviceIds
          .map((s) => priceOf[s]!)
          .reduce((a, c) => a < c ? a : c),
    });
  }

  for (final u in (data['users'] as List).cast<Map<String, dynamic>>()) {
    batch.set(db.doc('users/${u['uid']}'), {
      'name': u['name'],
      'email': u['email'],
      'role': u['role'],
      'barberId': u['barberId'],
      'phone': u['phone'],
      'photoUrl': null,
      'completedCuts': u['completedCuts'] ?? 0,
      'favoriteBarberIds': u['favoriteBarberIds'] ?? <String>[],
      'createdAt': now,
    });
  }

  for (final inv
      in (data['barberInvites'] as List).cast<Map<String, dynamic>>()) {
    batch.set(db.doc('barberInvites/${inv['email']}'), {
      ...inv,
      'createdAt': now,
    });
  }

  _seedSampleBookings(batch, db, data, now);

  final today = DateTime.now();
  for (final v
      in (data['vouchers'] as List? ?? const []).cast<Map<String, dynamic>>()) {
    if (!v.containsKey('code')) continue; // _comment entry
    batch.set(db.collection('vouchers').doc(), {
      'clientId': v['clientUid'],
      'code': v['code'],
      'percent': v['percent'],
      'source': v['source'],
      'status': v['status'],
      'note': v['note'],
      'expiresAt': Timestamp.fromDate(
        today.add(Duration(days: v['expiresInDays'] as int)),
      ),
      'createdAt': Timestamp.fromDate(today.subtract(const Duration(days: 3))),
    });
  }
  await batch.commit();
}

/// Sample bookings relative to today, so some slots show as taken and the
/// demo client has upcoming and past bookings. Each lands on the barber's
/// nearest working day.
void _seedSampleBookings(
  WriteBatch batch,
  FirebaseFirestore db,
  Map<String, dynamic> data,
  Timestamp now,
) {
  const step = 15;
  final schedules = data['schedules'] as Map<String, dynamic>;
  final services = {
    for (final s in (data['services'] as List).cast<Map<String, dynamic>>())
      s['id'] as String: s,
  };
  final barbers = {
    for (final b in (data['barbers'] as List).cast<Map<String, dynamic>>())
      b['id'] as String: b,
  };
  final users = {
    for (final u in (data['users'] as List).cast<Map<String, dynamic>>())
      u['uid'] as String: u,
  };
  final today = DateUtils.dateOnly(DateTime.now());

  bool works(Map<String, dynamic> barber, DateTime d) {
    final week = schedules[barber['schedule']] as Map<String, dynamic>;
    final day = week['${d.weekday}'] as Map<String, dynamic>?;
    final off = (barber['daysOff'] as List).contains(Formatters.dateKey(d));
    return day?['open'] == true && !off;
  }

  var n = 0;
  for (final sample
      in (data['sampleBookings'] as List).cast<Map<String, dynamic>>()) {
    if (!sample.containsKey('barberId')) continue; // _comment entry
    n++;
    final barber = barbers[sample['barberId']]!;
    final service = services[sample['serviceId']]!;
    final client = users[sample['clientUid']]!;
    final offset = sample['dayOffset'] as int;
    var date = today.add(Duration(days: offset));
    for (var i = 0; i < 14 && !works(barber, date); i++) {
      date = date.add(Duration(days: offset < 0 ? -1 : 1));
    }
    final start = TimeRange.parseTime(sample['time'])!;
    final duration = service['durationMinutes'] as int;
    final startAt = date.add(Duration(minutes: start));
    final endAt = startAt.add(Duration(minutes: duration));
    final status = sample['status'] as String? ?? 'confirmed';
    final lockIds = SlotEngine.lockIds(date, start, duration, step: step);
    final bookingId = 'sample-booking-$n';
    final orderId = 'sample-order-$n';
    final code = 'BA-DEMO${n.toString().padLeft(2, '0')}';

    if (status == 'confirmed') {
      for (final id in lockIds) {
        batch.set(db.doc('barbers/${barber['id']}/slotLocks/$id'), {
          'bookingId': bookingId,
          'clientId': client['uid'],
          'date': Formatters.dateKey(date),
          'minute':
              int.parse(id.substring(9, 11)) * 60 +
              int.parse(id.substring(11, 13)),
        });
      }
    }
    final line = {
      'bookingId': bookingId,
      'serviceId': service['id'],
      'serviceName': service['name'],
      'barberId': barber['id'],
      'barberName': barber['name'],
      'startAt': Timestamp.fromDate(startAt),
      'endAt': Timestamp.fromDate(endAt),
      'priceCents': service['priceCents'],
      'durationMinutes': duration,
    };
    batch.set(
      db.doc('bookings/$bookingId'),
      {
        ...line,
        'orderId': orderId,
        'code': code,
        'clientId': client['uid'],
        'clientName': client['name'],
        'clientPhone': client['phone'],
        'dateKey': Formatters.dateKey(date),
        'lockIds': lockIds,
        'status': status,
        'paymentMethod': 'cash_at_shop',
        'paymentStatus': status == 'completed' ? 'paid' : 'unpaid',
        'createdAt': now,
      }..remove('bookingId'),
    );
    batch.set(db.doc('orders/$orderId'), {
      'code': code,
      'clientId': client['uid'],
      'clientName': client['name'],
      'status': status,
      'paymentMethod': 'cash_at_shop',
      'paymentStatus': status == 'completed' ? 'paid' : 'unpaid',
      'subtotalCents': service['priceCents'],
      'discountCents': 0,
      'totalCents': service['priceCents'],
      'totalMinutes': duration,
      'items': [line],
      'createdAt': now,
    });
  }
}
