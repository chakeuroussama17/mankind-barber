import 'package:barber_app/core/format/formatters.dart';
import 'package:barber_app/core/models/localized_text.dart';
import 'package:barber_app/features/catalog/application/catalog_providers.dart';
import 'package:barber_app/features/catalog/domain/barber.dart';
import 'package:barber_app/features/catalog/domain/working_hours.dart';
import 'package:flutter_test/flutter_test.dart';

Barber _barber(
  String id,
  String name,
  List<String> services, {
  Set<String> daysOff = const {},
  WeeklySchedule? hours,
}) => Barber(
  id: id,
  name: name,
  bio: LocalizedText.empty,
  serviceIds: services,
  workingHours: hours ?? WeeklySchedule.fromMap(const {}),
  daysOff: daysOff,
);

void main() {
  group('LocalizedText', () {
    const t = LocalizedText({'en': 'Beard Trim', 'ms': 'Rapi Janggut'});

    test('resolves the requested language with English fallback', () {
      expect(t.resolve('ms'), 'Rapi Janggut');
      expect(t.resolve('en'), 'Beard Trim');
      expect(t.resolve('zh'), 'Beard Trim');
    });

    test('accepts a plain string as English', () {
      expect(LocalizedText.from('Haircut').resolve('ms'), 'Haircut');
    });

    test('missing or invalid input is empty', () {
      expect(LocalizedText.from(null).resolve('en'), '');
      expect(LocalizedText.from(42).resolve('en'), '');
    });

    test('contains matches any language, case-insensitively', () {
      expect(t.contains('JANGGUT'), isTrue);
      expect(t.contains('beard'), isTrue);
      expect(t.contains('perm'), isFalse);
    });
  });

  group('Formatters', () {
    test('money in RM, dropping .00', () {
      expect(Formatters.money(3500), 'RM35');
      expect(Formatters.money(3550), 'RM35.50');
      expect(Formatters.money(120000), 'RM1,200');
    });

    test('dateKey and timeOfDay', () {
      expect(Formatters.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(Formatters.timeOfDay(570), '09:30');
      expect(Formatters.timeOfDay(0), '00:00');
    });
  });

  group('working hours', () {
    test('parses times and rejects garbage', () {
      expect(TimeRange.parseTime('09:30'), 570);
      expect(TimeRange.parseTime('9:5'), 545);
      expect(TimeRange.parseTime('25:00'), isNull);
      expect(TimeRange.parseTime('abc'), isNull);
      expect(TimeRange.parseTime(null), isNull);
    });

    test('day with end before start is treated as closed', () {
      final d = DaySchedule.fromMap({
        'open': true,
        'start': '18:00',
        'end': '09:00',
      });
      expect(d.isOpen, isFalse);
    });

    test('weekly schedule with breaks', () {
      final w = WeeklySchedule.fromMap({
        '1': {'open': false},
        '5': {
          'open': true,
          'start': '10:00',
          'end': '21:00',
          'breaks': [
            {'start': '12:30', 'end': '14:30'},
            {'start': 'bad', 'end': '15:00'},
          ],
        },
      });
      expect(w.forWeekday(1).isOpen, isFalse);
      expect(w.forWeekday(3).isOpen, isFalse); // missing = closed
      final fri = w.forWeekday(5);
      expect(fri.hours, const TimeRange(600, 1260));
      expect(fri.breaks, [const TimeRange(750, 870)]); // invalid break dropped
    });

    test('statusOn: day off beats working day', () {
      final hours = WeeklySchedule.fromMap({
        '3': {'open': true, 'start': '10:00', 'end': '18:00'},
      });
      final b = _barber(
        'b',
        'B',
        const [],
        hours: hours,
        daysOff: {'2026-11-25'},
      );
      expect(b.statusOn(DateTime(2026, 11, 25)), DayStatus.dayOff); // Wed
      expect(b.statusOn(DateTime(2026, 12, 2)), DayStatus.open); // Wed
      expect(b.statusOn(DateTime(2026, 12, 3)), DayStatus.closed); // Thu
    });
  });

  group('filterBarbers', () {
    final barbers = [
      _barber('1', 'Asyraf', ['haircut', 'skin-fade']),
      _barber('2', 'Arjun Kumar', ['beard-trim']),
      _barber('3', 'Aiman Zulkifli', ['haircut', 'kids-haircut']),
    ];
    const names = {
      'haircut': LocalizedText({'en': 'Haircut', 'ms': 'Potong Rambut'}),
      'skin-fade': LocalizedText({'en': 'Skin Fade'}),
      'beard-trim': LocalizedText({'en': 'Beard Trim', 'ms': 'Rapi Janggut'}),
      'kids-haircut': LocalizedText({'en': 'Kids Haircut'}),
    };
    List<String> ids(List<Barber> r) => r.map((b) => b.id).toList();

    test('empty query returns everyone', () {
      expect(ids(filterBarbers(barbers)), ['1', '2', '3']);
    });
    test('matches barber name', () {
      expect(ids(filterBarbers(barbers, query: 'arj')), ['2']);
    });
    test('matches offered service in either language', () {
      expect(ids(filterBarbers(barbers, query: 'fade', serviceNames: names)), [
        '1',
      ]);
      expect(
        ids(filterBarbers(barbers, query: 'janggut', serviceNames: names)),
        ['2'],
      );
    });
    test('service filter combines with query', () {
      expect(ids(filterBarbers(barbers, serviceId: 'haircut')), ['1', '3']);
      expect(
        ids(filterBarbers(barbers, serviceId: 'haircut', query: 'aiman')),
        ['3'],
      );
    });
  });
}
