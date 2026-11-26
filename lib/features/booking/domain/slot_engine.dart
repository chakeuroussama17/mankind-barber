import '../../../core/format/formatters.dart';
import '../../catalog/domain/working_hours.dart';

/// Pure time-slot logic. Times are minutes since midnight in shop-local time.
///
/// A barber's day is split into [step]-minute blocks. A booking occupies
/// every block it touches; each occupied block is stored as a lock document
/// (`barbers/{id}/slotLocks/{yyyyMMdd_HHmm}`) so two bookings can never claim
/// the same block, and so clients can see availability without reading other
/// clients' bookings.
abstract final class SlotEngine {
  /// Start times at which a service of [durationMinutes] fits inside the
  /// working [day], avoiding its breaks and every [busy] range.
  ///
  /// [earliestStart] hides slots before that minute (used for "today").
  static List<int> availableStarts({
    required DaySchedule day,
    required int durationMinutes,
    int step = 15,
    List<TimeRange> busy = const [],
    int? earliestStart,
  }) {
    final hours = day.hours;
    if (hours == null || durationMinutes <= 0 || step <= 0) return const [];
    final occupied = roundUp(durationMinutes, step);
    final blocked = [...day.breaks, ...busy];

    final result = <int>[];
    for (var s = hours.start; s + durationMinutes <= hours.end; s += step) {
      if (earliestStart != null && s < earliestStart) continue;
      final range = TimeRange(s, s + occupied);
      if (!blocked.any(range.overlaps)) result.add(s);
    }
    return result;
  }

  /// Rounds [minutes] up to a whole number of [step] blocks.
  static int roundUp(int minutes, int step) =>
      ((minutes + step - 1) ~/ step) * step;

  /// Lock document IDs for a booking: one per [step]-minute block.
  /// e.g. 2026-11-25 14:30 for 30 min -> [20261125_1430, 20261125_1445].
  static List<String> lockIds(
    DateTime date,
    int startMinute,
    int durationMinutes, {
    int step = 15,
  }) {
    final day = Formatters.dateKey(date).replaceAll('-', '');
    final end = startMinute + roundUp(durationMinutes, step);
    return [
      for (var m = startMinute; m < end; m += step)
        '${day}_${Formatters.timeOfDay(m).replaceAll(':', '')}',
    ];
  }

  /// The first minute a client may book today: now + lead time, rounded up
  /// to the next block.
  static int earliestToday(
    DateTime now, {
    int leadMinutes = 30,
    int step = 15,
  }) => roundUp(now.hour * 60 + now.minute + leadMinutes, step);
}
