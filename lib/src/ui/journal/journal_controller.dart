/// What every view of the journal shares: the month shown, the day selected,
/// the days with an entry and the first words of the latest ones.
///
/// The phone's page and the dock's pane each draw from a controller of their
/// own; on a wide window the Journal's column and its day page share one, so
/// that choosing a day in the one is the other's day at once.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/journal/journal_summary.dart';

/// The journal's state, apart from how it is drawn.
///
/// Nothing is read while the journal is out of sight (see [watch]): a change
/// of the library waits for the moment it is shown.
final class JournalController extends ChangeNotifier {
  /// A controller on [today]'s month with [today] selected.
  ///
  /// [entryDays] reads the days with an entry, again whenever [revision]
  /// changes; [readEntry] reads a day's entry for its first words. [recent]
  /// is how many of the latest entries have theirs read.
  new({
    required this.entryDays,
    required this.readEntry,
    required this.today,
    this.recent = 5,
    this._revision = 0,
    bool Function()? isShown,
    Listenable? shownChanges,
  }) : _month = DateTime(today.year, today.month),
       _selected = today {
    watch(isShown: isShown, shownChanges: shownChanges);
  }

  /// The days with an entry, oldest first; null with no library open.
  final Future<List<DateTime>?> Function() entryDays;

  /// The text of a day's entry.
  final Future<String> Function(DateTime day) readEntry;

  /// How many of the latest entries have their first words read.
  final int recent;

  DateTime _month;
  DateTime _selected;
  int _revision;
  bool Function()? _isShown;
  Listenable? _shownChanges;
  List<DateTime> _days = const [];
  Set<DateTime> _daySet = const {};
  List<DateTime> _latest = const [];
  Map<DateTime, String> _summaries = const {};
  bool _loaded = false;
  bool _stale = false;
  bool _disposed = false;
  int _version = 0;
  int _reading = 0;

  /// The journal's day now. The owner sets it as it builds: it is an input,
  /// and moves nothing by itself.
  DateTime today;

  /// The first day of the month shown.
  DateTime get month => _month;

  /// The day the journal speaks for.
  DateTime get selected => _selected;

  /// The days with an entry, oldest first.
  List<DateTime> get days => _days;

  /// [days], as a set.
  Set<DateTime> get daySet => _daySet;

  /// The latest entries' days, newest first.
  List<DateTime> get latest => _latest;

  /// The first words of [day]'s entry, when it is one of the [latest] and
  /// has been read.
  String? summaryOf(DateTime day) => _summaries[day];

  /// Whether the days with an entry have been read. Until then only the
  /// calendar shows: what is under it would be drawn for a journal with no
  /// entries, and move when they arrive.
  bool get loaded => _loaded;

  /// How many times the entries have been read: what depends on them reads
  /// again when it changes.
  int get version => _version;

  /// The library's revision: a change reads the entries again.
  int get revision => _revision;
  set revision(int value) {
    if (value == _revision) return;
    _revision = value;
    refresh();
  }

  bool get _shown => _isShown?.call() ?? true;

  /// Follows [isShown] and [shownChanges] from now on, instead of what it
  /// followed before.
  void watch({bool Function()? isShown, Listenable? shownChanges}) {
    _isShown = isShown;
    if (!identical(_shownChanges, shownChanges)) {
      _shownChanges?.removeListener(_shownChanged);
      _shownChanges = shownChanges?..addListener(_shownChanged);
    }
  }

  /// Picks [day]; with [showMonth] its month is shown too.
  void select(DateTime day, {bool showMonth = false}) {
    final month = DateTime(day.year, day.month);
    if (day == _selected && (!showMonth || month == _month)) return;
    _selected = day;
    if (showMonth) _month = month;
    notifyListeners();
  }

  /// Shows [month], a day of it or its first.
  void showMonth(DateTime month) {
    final first = DateTime(month.year, month.month);
    if (first == _month) return;
    _month = first;
    notifyListeners();
  }

  /// Picks today and shows its month.
  void toToday() {
    _selected = today;
    _month = DateTime(today.year, today.month);
    notifyListeners();
  }

  /// Reads the entries again, once the journal is on screen.
  void refresh() {
    if (_disposed) return;
    if (!_shown) {
      _stale = true;
      return;
    }
    _stale = false;
    unawaited(_load());
  }

  void _shownChanged() {
    if (_stale && _shown) refresh();
  }

  /// Reads the entries. Only the latest reading asked for counts: one
  /// overtaken by a later library change is dropped whenever it ends, and one
  /// that fails keeps what was read before.
  Future<void> _load() async {
    final reading = ++_reading;
    bool current() => !_disposed && reading == _reading;
    List<DateTime>? days;
    try {
      days = await entryDays();
    } on Object catch (e) {
      const AppLogger(name: 'journal').warning('entry days not read: $e');
      if (!current()) return;
      if (!_loaded) {
        _loaded = true;
        notifyListeners();
      }
      return;
    }
    if (!current()) return;
    if (!_loaded) {
      _loaded = true;
      if (days == null) notifyListeners();
    }
    if (days == null) return;
    _days = days;
    _daySet = days.toSet();
    _latest = days.reversed.take(recent).toList();
    _version++;
    notifyListeners();
    final summaries = <DateTime, String>{};
    for (final day in _latest) {
      try {
        summaries[day] = journalSummary(await readEntry(day));
      } on Object {
        summaries[day] = '';
      }
    }
    if (!current()) return;
    _summaries = summaries;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _shownChanges?.removeListener(_shownChanged);
    super.dispose();
  }
}
