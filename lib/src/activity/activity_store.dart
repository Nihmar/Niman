/// The activity record (#1576), in `<library>/.niman/activity.json`:
///
/// ```json
/// { "2026-12/7f3a19c2": { "23": { "read": 42, "study": 10, "cards": 35 } } }
/// ```
///
/// One entry per month and device, one object per day in it. A device writes
/// only its own entries, so the sync's merge takes everyone's
/// (`mergeActivityJson`) and a day is the sum of them. Totals only: no title,
/// no path, no text. The past cannot be rebuilt from the notes, so this file
/// is the only copy of what it says, as `review.json` is.
library;

import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/core/run_apart.dart';

/// The activity record of the library at [root].
class ActivityStore {
  /// The record of the library whose absolute path is [root].
  const new(this.root);

  /// The library's absolute path.
  final String root;

  /// The file, library-relative: one of the sync's library state files.
  static const String filePath = '.niman/activity.json';

  /// The totals of every day recorded, all devices together, the days at
  /// midnight. Read and summed on a background isolate.
  Future<Map<DateTime, ActivityTotals>> days() {
    final library = root;
    return runApart(() => daysBlocking(library));
  }

  /// [days] for code already on a background isolate.
  static Map<DateTime, ActivityTotals> daysBlocking(String root) {
    final (:entries, problem: _) = LibraryStateFile.readBlocking(
      root,
      filePath,
    );
    final days = <DateTime, ActivityTotals>{};
    for (final MapEntry(:key, :value) in entries.entries) {
      final month = _month.firstMatch(key);
      if (month == null || value is! Map) continue;
      final (y, m) = (int.parse(month[1]!), int.parse(month[2]!));
      for (final MapEntry(key: day, value: totals) in value.entries) {
        final d = int.tryParse('$day');
        if (d == null) continue;
        final date = DateTime(y, m, d);
        // A 31st of April is no day.
        if (date.month != m || date.day != d) continue;
        final read = ActivityTotals.fromJson(totals);
        if (read.isEmpty) continue;
        days[date] = (days[date] ?? const ActivityTotals()) + read;
      }
    }
    return days;
  }

  static final RegExp _month = RegExp(r'^(\d{4})-(\d{2})/');

  /// Adds [added], by day, to the entries of [device]; a number never goes
  /// below zero. Says whether the file was written.
  Future<bool> add(String device, Map<DateTime, ActivityTotals> added) {
    final changes = [
      for (final MapEntry(key: day, value: totals) in added.entries)
        (
          entry: '${_two(day.year, 4)}-${_two(day.month)}/$device',
          day: _two(day.day),
          totals: {
            for (final number in ActivityNumber.values)
              if (totals[number] != 0) number.key: totals[number],
          },
        ),
    ];
    return LibraryStateFile(root, filePath).update((entries) {
      for (final (:entry, :day, :totals) in changes) {
        final month = _object(entries[entry]);
        final numbers = _object(month[day]);
        for (final MapEntry(:key, :value) in totals.entries) {
          final sum = (numbers[key] is int ? numbers[key]! as int : 0) + value;
          if (sum > 0) {
            numbers[key] = sum;
          } else {
            numbers.remove(key);
          }
        }
        if (numbers.isNotEmpty) month[day] = numbers;
        if (month.isNotEmpty) entries[entry] = month;
      }
      return true;
    });
  }

  static String _two(int value, [int width = 2]) =>
      '$value'.padLeft(width, '0');

  static Map<String, Object?> _object(Object? value) => {
    if (value is Map)
      for (final entry in value.entries) '${entry.key}': entry.value,
  };
}
