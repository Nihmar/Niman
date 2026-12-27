import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/activity/stretch_meter.dart';
import 'package:niman/src/core/background_time.dart';
import 'package:niman/src/core/exit_work.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/journal/journal_settings.dart';

/// Records the activity of the open library (#1576): it listens to
/// [ActivityFeed], adds up what the [rules] let it, and writes it to the
/// [ActivityStore].
///
/// What was counted is held here and written when the app goes to the
/// background or ends, when the day changes, and otherwise [writeEvery]
/// after the first thing not yet written: each write is a change the sync
/// has to carry.
final class ActivityRecorder implements LibraryActivity {
  /// Records the library at [root] in [store], under the id `device` gives,
  /// which is asked for at the first write; `answer` keeps the user's choice
  /// in the library's settings and `goals` the goals, which [rules] follow.
  new({
    required String root,
    required this.rules,
    required this._device,
    required this._answer,
    required this._goals,
    ActivityStore? store,
    DateTime Function()? clock,
  }) : _root = root,
       _store = store ?? ActivityStore(root),
       _now = clock ?? DateTime.now {
    _events = ActivityFeed.events.listen(_heard);
  }

  /// The longest something counted waits to be written.
  static const Duration writeEvery = Duration(minutes: 10);

  static const AppLogger _log = AppLogger(name: 'activity');

  final String _root;
  final ActivityStore _store;
  final Future<String> Function() _device;
  final Future<void> Function(ActivityChoice choice) _answer;
  final Future<void> Function(ActivityGoals goals) _goals;
  final DateTime Function() _now;

  @override
  final ValueListenable<ActivityRules> rules;

  late final StreamSubscription<ActivityEvent> _events;

  late final StretchMeter _reading = StretchMeter(
    (from, to) => _spent(ActivityNumber.read, from, to),
  );
  late final StretchMeter _study = StretchMeter(
    (from, to) => _spent(ActivityNumber.study, from, to),
  );

  /// What was counted and not written yet, by day: seconds for the times.
  final Map<DateTime, Map<ActivityNumber, int>> _unwritten = {};

  Timer? _timer;
  bool _closed = false;

  /// The writes and the reads of the file, one after the other.
  Future<void> _writing = Future<void>.value();

  static const Set<ActivityNumber> _times = {
    ActivityNumber.read,
    ActivityNumber.study,
  };

  void _heard(ActivityEvent event) {
    if (event.root != _root) return;
    final now = _now();
    switch (event) {
      case ReaderMoved(:final aloud):
        if (_records(ActivityKind.reading, _reading)) {
          _reading.moved(now, aloud: aloud);
        }
      case ReaderLeft():
        if (_records(ActivityKind.reading, _reading)) _reading.left(now);
      case StudyMoved():
        if (_records(ActivityKind.study, _study)) _study.moved(now);
      case StudyLeft():
        if (_records(ActivityKind.study, _study)) _study.left(now);
      case CardsReviewed(:final cards):
        _add(ActivityNumber.cards, cards, now);
      case WordsWritten(:final words):
        _add(ActivityNumber.words, words, now);
      case NoteMade():
        _add(ActivityNumber.notes, 1, now);
    }
  }

  /// Whether [kind] is recorded; when it is not, [meter] forgets where it
  /// was, so that nothing from before the switch is counted after it.
  bool _records(ActivityKind kind, StretchMeter meter) {
    if (rules.value.records(kind)) return true;
    meter.reset();
    return false;
  }

  void _add(ActivityNumber number, int count, DateTime at) {
    if (!rules.value.records(ActivityKind.of(number))) return;
    _credit(number, count, _dayOf(at));
  }

  /// The time from [from] to [to], each part to its own day.
  void _spent(ActivityNumber number, DateTime from, DateTime to) {
    var start = from;
    while (_dayOf(start) != _dayOf(to)) {
      final day = _dayOf(start);
      final next = DateTime(
        day.year,
        day.month,
        day.day + 1,
        rules.value.dayStartHour,
      );
      if (!next.isAfter(start)) break;
      _credit(number, next.difference(start).inMilliseconds, day);
      start = next;
    }
    _credit(number, to.difference(start).inMilliseconds, _dayOf(to));
  }

  DateTime _dayOf(DateTime at) =>
      JournalSettings(dayStartHour: rules.value.dayStartHour).today(at);

  void _credit(ActivityNumber number, int amount, DateTime day) {
    if (_closed || amount == 0) return;
    // The day changed: what is held of the last one is written now.
    if (_unwritten.isNotEmpty && !_unwritten.containsKey(day)) {
      unawaited(flush());
    }
    final numbers = _unwritten[day] ??= {};
    numbers[number] = (numbers[number] ?? 0) + amount;
    _owe();
  }

  void _owe() {
    if (_closed) return;
    ExitWork.owe(this, flush);
    _timer ??= Timer(writeEvery, () => unawaited(flush()));
  }

  /// The app came in sight, or went out of it: what was counted is written
  /// then, since the process may not come back. Completes once it is.
  Future<void> seen({required bool visible}) {
    final now = _now();
    for (final meter in [_reading, _study]) {
      visible ? meter.shown(now) : meter.hidden(now);
    }
    if (visible || _timer == null) return _writing;
    return withBackgroundTime('activity', flush);
  }

  @override
  Future<void> choose(Set<ActivityKind> kinds) => _answer(
    (rules.value.choice ?? const ActivityChoice()).recording(
      kinds,
      _dayOf(_now()),
    ),
  );

  @override
  Future<void> setGoals(ActivityGoals goals) => _goals(goals);

  /// What is not written yet is in the days too.
  @override
  Future<Map<DateTime, ActivityTotals>> days() {
    // In its turn among the writes, so that nothing is in neither place, or
    // in both.
    final reading = _writing.then((_) async {
      final held = _whole(_unwritten);
      final days = await _store.days();
      for (final MapEntry(key: day, value: totals) in held.entries) {
        days[day] = (days[day] ?? const ActivityTotals()) + totals;
      }
      return days;
    });
    _writing = reading.then<void>((_) {}, onError: (Object _) {});
    return reading;
  }

  /// Writes what was counted; completes once the disk holds it.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    return _writing = _writing.then((_) async {
      final written = _whole(_unwritten);
      if (written.isNotEmpty) {
        _take(written, -1);
        if (!await _write(written)) {
          // Kept for the next write: the file could not be opened now.
          _take(written, 1);
          _owe();
        }
      }
      if (_timer == null) ExitWork.settled(this);
    });
  }

  Future<bool> _write(Map<DateTime, ActivityTotals> totals) async {
    try {
      return await _store.add(await _device(), totals);
    } on Object catch (error) {
      _log.warning('activity not written ($error)');
      return false;
    }
  }

  /// Adds [totals] back to what is held, or takes them off it.
  void _take(Map<DateTime, ActivityTotals> totals, int sign) {
    for (final MapEntry(key: day, value: total) in totals.entries) {
      final numbers = _unwritten[day] ??= {};
      for (final number in ActivityNumber.values) {
        if (total[number] == 0) continue;
        numbers[number] = (numbers[number] ?? 0) + sign * _raw(number, total);
      }
      numbers.removeWhere((_, amount) => amount == 0);
    }
    _unwritten.removeWhere((_, numbers) => numbers.isEmpty);
  }

  static int _raw(ActivityNumber number, ActivityTotals totals) =>
      _times.contains(number)
      ? totals[number] * Duration.millisecondsPerMinute
      : totals[number];

  /// [held] in the units of the record. A time is rounded to the nearest
  /// minute and the rest, above or below, stays held: many short stretches
  /// add up to what they were.
  static Map<DateTime, ActivityTotals> _whole(
    Map<DateTime, Map<ActivityNumber, int>> held,
  ) {
    final whole = {
      for (final MapEntry(key: day, value: numbers) in held.entries)
        day: ActivityTotals({
          for (final MapEntry(key: number, value: amount) in numbers.entries)
            number: _times.contains(number)
                ? (amount / Duration.millisecondsPerMinute + 0.5).floor()
                : amount,
        }),
    };
    return whole..removeWhere((_, totals) => totals.isEmpty);
  }

  /// The library is closing: what is held is written, and nothing more is
  /// recorded.
  Future<void> close() async {
    final now = _now();
    if (!_closed) {
      _reading.left(now);
      _study.left(now);
    }
    final deaf = _events.cancel();
    final writing = flush();
    _closed = true;
    await Future.wait([deaf, writing]);
  }
}
