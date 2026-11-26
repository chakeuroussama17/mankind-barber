import 'dart:math';

import 'package:barber_app/core/models/localized_text.dart';
import 'package:barber_app/features/booking/domain/booking.dart';
import 'package:barber_app/features/booking/domain/order.dart';
import 'package:barber_app/features/booking/domain/slot_engine.dart';
import 'package:barber_app/features/catalog/domain/working_hours.dart';
import 'package:flutter_test/flutter_test.dart';

int t(String hhmm) => TimeRange.parseTime(hhmm)!;
String fmt(int m) =>
    '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

void main() {
  // 10:00–13:00 with a 11:00–11:30 break.
  final day = DaySchedule(
    hours: TimeRange(t('10:00'), t('13:00')),
    breaks: [TimeRange(t('11:00'), t('11:30'))],
  );

  List<String> slots({
    int duration = 30,
    List<TimeRange> busy = const [],
    int? earliest,
    DaySchedule? on,
  }) => SlotEngine.availableStarts(
    day: on ?? day,
    durationMinutes: duration,
    busy: busy,
    earliestStart: earliest,
  ).map(fmt).toList();

  group('SlotEngine.availableStarts', () {
    test('working hours minus breaks', () {
      expect(slots(), [
        '10:00', '10:15', '10:30', // 10:45 would overlap the break
        '11:30', '11:45', '12:00', '12:15', '12:30', // 12:30–13:00 fits exactly
      ]);
    });

    test('longer services need a long enough gap', () {
      expect(slots(duration: 60), ['10:00', '11:30', '11:45', '12:00']);
    });

    test('existing bookings are excluded', () {
      final busy = [TimeRange(t('12:00'), t('12:30'))];
      expect(slots(busy: busy), ['10:00', '10:15', '10:30', '11:30', '12:30']);
    });

    test('earliest start hides past times today', () {
      expect(slots(earliest: t('12:00')), ['12:00', '12:15', '12:30']);
    });

    test('durations are rounded up to whole blocks', () {
      // 20 min occupies two 15-min blocks, so 10:30 (-> 11:00) still fits
      // but a booking at 10:45 would hit the 11:00 break.
      expect(slots(duration: 20).take(3), ['10:00', '10:15', '10:30']);
      expect(
        slots(duration: 20, busy: [TimeRange(t('10:45'), t('11:00'))]),
        isNot(contains('10:30')),
      );
    });

    test('closed day and invalid durations give nothing', () {
      expect(slots(on: DaySchedule.closed), isEmpty);
      expect(slots(duration: 0), isEmpty);
      expect(slots(duration: 240), isEmpty);
    });
  });

  group('SlotEngine helpers', () {
    test('lock ids cover every block', () {
      expect(SlotEngine.lockIds(DateTime(2026, 11, 25), t('14:30'), 30), [
        '20261125_1430',
        '20261125_1445',
      ]);
      expect(SlotEngine.lockIds(DateTime(2026, 1, 5), t('09:00'), 20), [
        '20260105_0900',
        '20260105_0915',
      ]);
    });

    test('earliest today = now + lead, rounded up', () {
      expect(SlotEngine.earliestToday(DateTime(2026, 1, 1, 10, 5)), t('10:45'));
      expect(SlotEngine.earliestToday(DateTime(2026, 1, 1, 10, 0)), t('10:30'));
    });
  });

  group('Booking.canCancel', () {
    Booking booking(
      DateTime start, {
      BookingStatus status = BookingStatus.confirmed,
    }) => Booking(
      id: 'b',
      clientId: 'c',
      barberId: 'x',
      barberName: 'X',
      serviceId: 's',
      serviceName: LocalizedText.empty,
      priceCents: 100,
      durationMinutes: 30,
      startAt: start,
      endAt: start.add(const Duration(minutes: 30)),
      status: status,
    );
    final now = DateTime(2026, 11, 25, 12);

    test('allowed with enough notice', () {
      expect(booking(DateTime(2026, 11, 25, 14)).canCancel(now, 2), isTrue);
    });
    test('blocked inside the notice period', () {
      expect(
        booking(DateTime(2026, 11, 25, 13, 59)).canCancel(now, 2),
        isFalse,
      );
    });
    test('only confirmed bookings', () {
      expect(
        booking(
          DateTime(2026, 11, 30),
          status: BookingStatus.completed,
        ).canCancel(now, 2),
        isFalse,
      );
    });
  });

  test('receipt codes are short and unambiguous', () {
    final code = ReceiptCode.generate(Random(1));
    expect(code, matches(RegExp(r'^BA-[A-HJKMNP-Z2-9]{6}$')));
  });
}
