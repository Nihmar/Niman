import 'package:flutter/foundation.dart';

/// A number the activity record keeps for a day (#1576), under [key] in
/// `.niman/activity.json`.
enum ActivityNumber {
  /// Minutes read, in books, PDFs and comics.
  read('read'),

  /// Minutes of study.
  study('study'),

  /// Cards reviewed.
  cards('cards'),

  /// Words written, over all notes.
  words('words'),

  /// Notes created.
  notes('notes');

  const ActivityNumber(this.key);

  /// The number's name in the file.
  final String key;
}

/// What was recorded of some time: a day, a month, a year.
@immutable
final class ActivityTotals {
  /// The numbers of [_values]; one it lacks is zero.
  const new([this._values = const {}]);

  /// A day's entry as the file holds it. What is not a whole number, or is
  /// below zero, is left out.
  factory fromJson(Object? json) => ActivityTotals({
    if (json is Map)
      for (final number in ActivityNumber.values)
        if (json[number.key] case final int value when value > 0) number: value,
  });

  final Map<ActivityNumber, int> _values;

  /// The value of [number].
  int operator [](ActivityNumber number) => _values[number] ?? 0;

  /// Whether every number is zero.
  bool get isEmpty => _values.values.every((value) => value == 0);

  /// Both, number by number.
  ActivityTotals operator +(ActivityTotals other) => ActivityTotals({
    for (final number in ActivityNumber.values)
      if (this[number] + other[number] case final sum when sum != 0)
        number: sum,
  });

  @override
  bool operator ==(Object other) =>
      other is ActivityTotals &&
      ActivityNumber.values.every((number) => this[number] == other[number]);

  @override
  int get hashCode => Object.hashAll([
    for (final number in ActivityNumber.values) this[number],
  ]);

  @override
  String toString() => 'ActivityTotals($_values)';
}
