import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Formatting helpers. Amounts are stored as integers in the smallest unit
/// (sen for MYR) to avoid floating-point rounding.
abstract final class Formatters {
  /// RM 35 -> "RM35", RM 35.50 -> "RM35.50".
  static String money(int cents, {String locale = 'en', String symbol = 'RM'}) {
    final whole = cents % 100 == 0;
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: whole ? 0 : 2,
    ).format(cents / 100);
  }

  /// 30 -> "30 min", 60 -> "1 h", 90 -> "1 h 30 min" (localized).
  static String duration(int minutes, AppLocalizations l10n) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return l10n.durationMinutes(m);
    if (m == 0) return l10n.durationHours(h);
    return l10n.durationHoursMinutes(h, m);
  }

  /// "2026-11-25" key used for days off and slot locks.
  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// e.g. "Wed, 25 Nov" / "Rab, 25 Nov".
  static String longDate(DateTime d, String languageCode) =>
      DateFormat.MMMEd(languageCode).format(d);

  /// DateTime -> "14:30".
  static String clock(DateTime d) => timeOfDay(d.hour * 60 + d.minute);

  /// Minutes since midnight -> "09:30".
  static String timeOfDay(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';
}

extension FormattersX on BuildContext {
  String get _lang => Localizations.localeOf(this).languageCode;

  String money(int cents) => Formatters.money(cents, locale: _lang);

  String duration(int minutes) => Formatters.duration(minutes, l10n);

  /// Short weekday, e.g. "Mon" / "Isn".
  String weekdayShort(DateTime d) => DateFormat.E(_lang).format(d);

  /// Short weekday from ISO weekday number (1 = Monday).
  String weekdayShortOf(int isoWeekday) => DateFormat.E(
    _lang,
  ).format(DateTime(2024, 1, isoWeekday)); // 2024-01-01 = Mon

  /// e.g. "25 Nov".
  String dayMonth(DateTime d) => DateFormat.MMMd(_lang).format(d);
}
