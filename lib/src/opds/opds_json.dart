/// Reading the JSON of an OPDS 2.0 document the way servers write it.
library;

/// Lookups that take a value in any of the shapes the Readium Web
/// Publication Manifest allows, and say nothing when it is none of them.
///
/// The model lets a title be a string or a map of languages, an author a
/// string, an object or a list of either, a relation a string or a list:
/// every reader here accepts all of them, and a value of another shape is
/// absent rather than an error.
abstract final class OpdsJson {
  /// [value] as an object, or null.
  static Map<String, Object?>? map(Object? value) {
    if (value is! Map) return null;
    return {
      for (final entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }

  /// [value] as a list: a list as it is, nothing as empty, anything else as a
  /// list of that one value.
  static List<Object?> list(Object? value) => switch (value) {
    null => const [],
    final List<Object?> items => items,
    _ => [value],
  };

  /// The text [value] says: a string, trimmed; a map of languages, its
  /// English text, else the first it has; an object with a `name`. Null when
  /// it says nothing.
  static String? text(Object? value) {
    switch (value) {
      case final String text:
        final trimmed = text.trim();
        return trimmed.isEmpty ? null : trimmed;
      case final Map<Object?, Object?> object:
        final named = text(object['name']);
        if (named != null) return named;
        for (final language in const ['en', 'und']) {
          final found = text(object[language]);
          if (found != null) return found;
        }
        for (final entry in object.values) {
          final found = entry is String ? text(entry) : null;
          if (found != null) return found;
        }
        return null;
      default:
        return null;
    }
  }

  /// The texts [value] lists: one, or each of a list's, with the empty ones
  /// left out.
  static List<String> texts(Object? value) => [
    for (final item in list(value)) ?text(item),
  ];

  /// [value] as a whole number, from a number or a string.
  static int? integer(Object? value) => switch (value) {
    final int number => number,
    final num number when number == number.truncate() => number.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };
}
