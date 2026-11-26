import 'package:barber_app/core/models/localized_text.dart';
import 'package:barber_app/features/auth/data/user_repository.dart';
import 'package:barber_app/features/auth/domain/app_user.dart';
import 'package:barber_app/features/booking/data/booking_repository.dart';
import 'package:barber_app/features/booking/domain/booking.dart';
import 'package:barber_app/features/booking/domain/cart_item.dart';
import 'package:barber_app/features/booking/domain/payment.dart';
import 'package:barber_app/features/catalog/domain/barber.dart';
import 'package:barber_app/features/catalog/domain/service.dart';
import 'package:barber_app/features/catalog/domain/shop_settings.dart';
import 'package:barber_app/features/loyalty/domain/loyalty_rules.dart';
import 'package:barber_app/features/loyalty/domain/voucher.dart';
import 'package:barber_app/features/staff/data/staff_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoyaltyRules', () {
    test('reward every N cuts', () {
      expect(LoyaltyRules.rewardDue(5, 5), isTrue);
      expect(LoyaltyRules.rewardDue(10, 5), isTrue);
      expect(LoyaltyRules.rewardDue(4, 5), isFalse);
      expect(LoyaltyRules.rewardDue(0, 5), isFalse);
      expect(LoyaltyRules.rewardDue(5, 0), isFalse);
    });

    test('progress within the current cycle', () {
      expect(LoyaltyRules.progress(3, 5), (done: 3, remaining: 2));
      expect(LoyaltyRules.progress(5, 5), (done: 0, remaining: 5));
      expect(LoyaltyRules.progress(12, 5), (done: 2, remaining: 3));
    });

    test('discount rounds down to the sen', () {
      expect(LoyaltyRules.discountCents(5000, 20), 1000);
      expect(LoyaltyRules.discountCents(3550, 15), 532); // 532.5 -> 532
      expect(LoyaltyRules.discountCents(1000, 150), 1000); // clamped
    });

    test('voucher codes', () {
      expect(LoyaltyRules.voucherCode(loyalty: true), startsWith('LOYAL-'));
      expect(LoyaltyRules.voucherCode(loyalty: false), startsWith('GIFT-'));
    });
  });

  group('Voucher status', () {
    final base = Voucher(
      id: 'v',
      clientId: 'c',
      code: 'X',
      percent: 20,
      source: VoucherSource.loyalty,
      status: VoucherStatus.active,
      expiresAt: DateTime(2026, 12, 1),
    );
    test('active until it expires', () {
      expect(base.isUsable(DateTime(2026, 11, 30)), isTrue);
      expect(
        base.effectiveStatus(DateTime(2026, 12, 2)),
        VoucherStatus.expired,
      );
    });
  });

  group('Staff + loyalty on the database', () {
    late FakeFirebaseFirestore db;
    late StaffRepository staff;
    late BookingRepository bookings;
    const loyalty = LoyaltySettings(
      cutsPerReward: 5,
      rewardPercent: 20,
      voucherValidityDays: 30,
    );

    final service = const Service(
      id: 'haircut',
      name: LocalizedText({'en': 'Haircut'}),
      priceCents: 5000,
      durationMinutes: 30,
    );
    late Barber barber;
    final user = const AppUser(
      uid: 'client-1',
      name: 'Nurul Aisyah',
      email: 'client@test.com',
      role: UserRole.client,
      completedCuts: 4,
    );

    setUp(() async {
      db = FakeFirebaseFirestore();
      staff = StaffRepository(db);
      bookings = BookingRepository(db);
      await db.doc('users/client-1').set({
        'name': user.name,
        'email': user.email,
        'role': 'client',
        'completedCuts': 4,
      });
      await db.doc('barbers/b1').set({
        'name': 'Asyraf',
        'serviceIds': ['haircut'],
        'workingHours': const {},
      });
      barber = Barber.fromDoc(await db.doc('barbers/b1').get());
    });

    Future<Booking> book({Voucher? voucher}) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final day = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      final orderId = await bookings.checkout(
        user: user,
        items: [
          CartItem(
            id: 'i1',
            service: service,
            barber: barber,
            date: day,
            startMinute: 600,
          ),
        ],
        paymentMethod: PaymentMethod.cashAtShop,
        step: 15,
        voucher: voucher,
      );
      final snap = await db
          .collection('bookings')
          .where('orderId', isEqualTo: orderId)
          .get();
      return Booking.fromDoc(snap.docs.single);
    }

    test('5th completed cut issues a loyalty voucher', () async {
      final b = await book();
      final result = await staff.markCompleted(
        b,
        loyalty: loyalty,
        staffUid: 'staff',
      );

      expect(result.newCount, 5);
      expect(result.rewardVoucherCode, startsWith('LOYAL-'));
      expect(
        (await db.doc('users/client-1').get()).data()!['completedCuts'],
        5,
      );
      expect(
        (await db.doc('bookings/${b.id}').get()).data()!['status'],
        'completed',
      );

      final vouchers = await db.collection('vouchers').get();
      expect(vouchers.docs, hasLength(1));
      final v = Voucher.fromDoc(vouchers.docs.single);
      expect(v.percent, 20);
      expect(v.clientId, 'client-1');
      expect(v.isUsable(DateTime.now()), isTrue);
    });

    test('completing twice is refused (no double counting)', () async {
      final b = await book();
      await staff.markCompleted(b, loyalty: loyalty, staffUid: 'staff');
      await expectLater(
        staff.markCompleted(b, loyalty: loyalty, staffUid: 'staff'),
        throwsA(isA<StateError>()),
      );
      expect(
        (await db.doc('users/client-1').get()).data()!['completedCuts'],
        5,
      );
    });

    test(
      'voucher: discounted at checkout, reserved, then used on completion',
      () async {
        final ref = await db.collection('vouchers').add({
          'clientId': 'client-1',
          'code': 'GIFT-TEST',
          'percent': 10,
          'source': 'manual',
          'status': 'active',
          'expiresAt': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: 5)),
          ),
          'createdAt': Timestamp.now(),
        });
        final voucher = Voucher.fromDoc(await ref.get());
        final b = await book(voucher: voucher);

        final order = (await db.doc('orders/${b.orderId}').get()).data()!;
        expect(order['subtotalCents'], 5000);
        expect(order['discountCents'], 500);
        expect(order['totalCents'], 4500);
        expect((await ref.get()).data()!['status'], 'reserved');

        await staff.markCompleted(b, loyalty: loyalty, staffUid: 'staff');
        expect((await ref.get()).data()!['status'], 'used');
      },
    );

    test('a reserved voucher cannot be applied again', () async {
      final ref = await db.collection('vouchers').add({
        'clientId': 'client-1',
        'code': 'GIFT-ONCE',
        'percent': 10,
        'source': 'manual',
        'status': 'active',
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 5)),
        ),
        'createdAt': Timestamp.now(),
      });
      final voucher = Voucher.fromDoc(await ref.get());
      await book(voucher: voucher);
      await expectLater(
        book(voucher: voucher),
        throwsA(isA<VoucherUnavailableException>()),
      );
    });

    test('no-show frees the slot and returns the voucher', () async {
      final ref = await db.collection('vouchers').add({
        'clientId': 'client-1',
        'code': 'GIFT-BACK',
        'percent': 10,
        'source': 'manual',
        'status': 'active',
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 5)),
        ),
        'createdAt': Timestamp.now(),
      });
      final b = await book(voucher: Voucher.fromDoc(await ref.get()));
      expect(
        (await db.collection('barbers/b1/slotLocks').get()).docs,
        hasLength(2),
      );

      await staff.markNotHappened(b, BookingStatus.noShow, staffUid: 'staff');
      expect(
        (await db.doc('bookings/${b.id}').get()).data()!['status'],
        'noShow',
      );
      expect((await db.collection('barbers/b1/slotLocks').get()).docs, isEmpty);
      expect((await ref.get()).data()!['status'], 'active');
      // No cut counted.
      expect(
        (await db.doc('users/client-1').get()).data()!['completedCuts'],
        4,
      );
    });

    test('the same slot cannot be booked twice', () async {
      await book();
      await expectLater(book(), throwsA(isA<SlotTakenException>()));
    });
  });

  group('Barber invites', () {
    test('signing up with an invited email creates a linked barber', () async {
      final db = FakeFirebaseFirestore();
      await db.doc('barbers/barber-amir').set({
        'name': 'Amir Hakim',
        'userId': null,
      });
      await db.doc('barberInvites/amir@barberapp.test').set({
        'email': 'amir@barberapp.test',
        'barberId': 'barber-amir',
        'status': 'pending',
      });
      final user = MockUser(
        uid: 'amir-uid',
        email: 'amir@barberapp.test',
        displayName: 'Amir',
      );
      await UserRepository(db).ensureUserDoc(user);

      final profile = (await db.doc('users/amir-uid').get()).data()!;
      expect(profile['role'], 'barber');
      expect(profile['barberId'], 'barber-amir');
      expect(
        (await db.doc('barbers/barber-amir').get()).data()!['userId'],
        'amir-uid',
      );
      expect(
        (await db.doc('barberInvites/amir@barberapp.test').get())
            .data()!['status'],
        'accepted',
      );
    });

    test('anyone else becomes a plain client', () async {
      final db = FakeFirebaseFirestore();
      final user = MockUser(uid: 'u', email: 'someone@test.com');
      await UserRepository(db).ensureUserDoc(user);
      final profile = (await db.doc('users/u').get()).data()!;
      expect(profile['role'], 'client');
      expect(profile['completedCuts'], 0);
    });
  });
}
