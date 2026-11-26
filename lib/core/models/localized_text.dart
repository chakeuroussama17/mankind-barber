import 'package:flutter/widgets.dart';

/// Text stored in Firestore in several languages, e.g.
/// `{ "en": "Haircut", "ms": "Potong Rambut" }`.
/// A plain string is accepted too and treated as English.
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  static const empty = LocalizedText({});

  factory LocalizedText.from(Object? raw) {
    if (raw is String) return LocalizedText({'en': raw});
    if (raw is Map) {
      return LocalizedText({
        for (final e in raw.entries)
          if (e.value is String) e.key.toString(): e.value as String,
      });
    }
    return empty;
  }

  final Map<String, String> values;

  /// The text in [languageCode], falling back to English, then to any value.
  String resolve(String languageCode) =>
      values[languageCode] ??
      values['en'] ??
      (values.isEmpty ? '' : values.values.first);

  /// Case-insensitive match against every language, so searching works
  /// whichever language the user types in.
  bool contains(String query) {
    final q = query.toLowerCase();
    return values.values.any((v) => v.toLowerCase().contains(q));
  }

  Map<String, String> toJson() => values;

  @override
  bool operator ==(Object other) =>
      other is LocalizedText &&
      other.values.length == values.length &&
      other.values.entries.every((e) => values[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

extension LocalizedTextX on BuildContext {
  /// Resolves [text] in the current app language.
  String tr(LocalizedText text) =>
      text.resolve(Localizations.localeOf(this).languageCode);
}
