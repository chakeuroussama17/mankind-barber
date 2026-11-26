import 'package:flutter/foundation.dart';

/// A span of the day in minutes since midnight, [start] inclusive, [end]
/// exclusive.
@immutable
class TimeRange {
  const TimeRange(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start;

  bool overlaps(TimeRange other) => start < other.end && other.start < end;

  /// Parses `{start: "09:00", end: "18:00"}`; returns null if invalid.
  static TimeRange? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final s = parseTime(raw['start']);
    final e = parseTime(raw['end']);
    if (s == null || e == null || e <= s) return null;
    return TimeRange(s, e);
  }

  /// "09:30" -> 570. Returns null for anything malformed.
  static int? parseTime(Object? raw) {
    if (raw is! String) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 24 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  @override
  bool operator ==(Object other) =>
      other is TimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TimeRange($start-$end)';
}

/// Opening hours for one weekday.
@immutable
class DaySchedule {
  const DaySchedule({required this.hours, this.breaks = const []});

  static const closed = DaySchedule(hours: null);

  /// Null when the barber doesn't work that weekday.
  final TimeRange? hours;
  final List<TimeRange> breaks;

  bool get isOpen => hours != null;

  factory DaySchedule.fromMap(Object? raw) {
    if (raw is! Map || raw['open'] != true) return closed;
    final hours = TimeRange.fromMap(raw);
    if (hours == null) return closed;
    final breaks = [
      for (final b in (raw['breaks'] as List?) ?? const [])
        ?TimeRange.fromMap(b),
    ];
    return DaySchedule(hours: hours, breaks: breaks);
  }
}

/// Weekly schedule keyed by ISO weekday (1 = Monday ... 7 = Sunday),
/// matching [DateTime.weekday].
@immutable
class WeeklySchedule {
  const WeeklySchedule(this.days);

  final Map<int, DaySchedule> days;

  factory WeeklySchedule.fromMap(Object? raw) {
    final map = raw is Map ? raw : const {};
    return WeeklySchedule({
      for (var wd = 1; wd <= 7; wd++)
        wd: DaySchedule.fromMap(map['$wd'] ?? map[wd]),
    });
  }

  DaySchedule forWeekday(int weekday) => days[weekday] ?? DaySchedule.closed;
}
