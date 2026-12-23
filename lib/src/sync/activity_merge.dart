/// Merges for the activity record and the answer that turns it on (#1576),
/// over decoded JSON: `state_merge.dart` reads and writes the text.
///
/// Pure, as every merge of the library's state files.
library;

import 'dart:convert';
import 'dart:math' as math;

/// The entries of `.niman/activity.json` merged over [base], what both sides
/// last agreed on (null when there is none).
///
/// An entry is a month of one device, which only that device writes, so the
/// entries of both sides are in and their sum is the day's. One that both
/// have is the side's that changed it since [base]. Where both changed it, or
/// nothing says which did — a copy of the library put on both sides by other
/// means — each number of each day is the larger: a day's totals grow.
Map<String, Object?> mergeActivityEntries({
  required Map<String, Object?>? base,
  required Map<String, Object?> local,
  required Map<String, Object?> remote,
}) => {
  for (final key in {...local.keys, ...remote.keys})
    key: _entry(base?[key], local[key], remote[key]),
};

Object? _entry(Object? base, Object? mine, Object? theirs) {
  if (theirs == null || _same(mine, theirs)) return mine;
  if (mine == null) return theirs;
  if (base != null) {
    if (_same(mine, base)) return theirs;
    if (_same(theirs, base)) return mine;
  }
  return _larger(mine, theirs);
}

/// The larger of two numbers, and of two objects key by key.
Object? _larger(Object? a, Object? b) => switch ((a, b)) {
  (final num x, final num y) => math.max(x, y),
  (final Map<Object?, Object?> x, final Map<Object?, Object?> y) => {
    for (final key in {...x.keys, ...y.keys}) '$key': _larger(x[key], y[key]),
  },
  _ => a ?? b,
};

/// The day a kind has been recorded since, when the `activity` of
/// `.niman/settings.json` was answered on both sides: [picked], the answer
/// the settings' own merge took, with the earlier day of [mine] and [theirs]
/// for each kind. Null when a side is not an object.
///
/// Two devices that say yes on different days, before a sync, say the same:
/// only what they turned on or off differently is a question for the user.
Map<String, Object?>? mergeActivityChoice(
  Object? mine,
  Object? theirs,
  Object? Function(String kind) picked,
) {
  if (mine is! Map || theirs is! Map) return null;
  return {
    for (final kind in {...mine.keys, ...theirs.keys})
      '$kind': _since(mine[kind], theirs[kind], picked('$kind')),
  };
}

Object? _since(Object? mine, Object? theirs, Object? on) {
  String? day(Object? kind) =>
      kind is Map && kind['since'] is String ? kind['since'] as String : null;
  final days = [?day(mine), ?day(theirs)]..sort();
  return {'on': on, if (days.isNotEmpty) 'since': days.first};
}

bool _same(Object? a, Object? b) => jsonEncode(a) == jsonEncode(b);
