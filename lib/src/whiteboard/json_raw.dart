/// JSON written by hand, value by value (#1608): what an edit puts in place
/// of the spans it changes.
library;

import 'dart:convert';

/// A value that keeps the text it was written with, so that a field taken
/// from another device's file arrives as that device wrote it: its numbers,
/// its escapes, and `null`, which is not the same as no field.
final class JsonRaw {
  /// The [value] written as [source].
  const new(this.source, this.value);

  /// The JSON as it was written.
  final String source;

  /// The decoded value.
  final Object? value;
}

/// [value] as JSON on one line.
String encodeJson(Object? value) => switch (value) {
  // On more than one line it has the indentation of another file.
  JsonRaw(:final source, value: final decoded) =>
    source.contains('\n') ? encodeJson(decoded) : source,
  double() when value == value.truncateToDouble() && value.abs() < _exact =>
    value.toInt().toString(),
  _ => jsonEncode(value),
};

/// Up to here a double holds every whole number, and an `int` all of them.
const double _exact = 9007199254740992;

/// Whether [a] and [b] are the same JSON: numbers by their value, objects
/// whatever the order of their keys.
bool sameJson(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is int && b is int) return a == b;
  // As doubles, which is how a place is read: an integer past what a double
  // holds is the double it was read as.
  if (a is num && b is num) return a.toDouble() == b.toDouble();
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!sameJson(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!sameJson(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}
