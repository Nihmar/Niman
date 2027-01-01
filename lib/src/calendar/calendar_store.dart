/// File store over `calendar.txt` (#730): reads it off the UI isolate and
/// parses it here.
///
/// One file at the library root, a constant rather than a setting: it
/// travels and syncs with the library, and `grep +thesis` over both it and
/// `todo.txt` — the format's own promise — keeps working. No file, nothing
/// shown; phase 3's first Add event creates it.
///
/// Isolate discipline (the Android FUSE rule): the bytes and the stat are
/// read via [Isolate.run]; parsing them is pure CPU work and stays on the
/// caller, as the todo store does.
library;

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/calendar/calendar_entry.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_occurrences.dart';
import 'package:niman/src/calendar/calendar_source.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:niman/src/calendar/parser.dart';
import 'package:niman/src/calendar/weekdays.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/calendar/calendar_entry.dart';

/// The calendar file at the library root.
const String calendarFileName = 'calendar.txt';

/// Existence + size + mtime of [calendarFileName], read off the UI
/// isolate ([CalendarStore.probe]).
///
/// The journal's revision-driven refresh compares these before reloading:
/// a session event that did not move the file (any note edit anywhere)
/// costs one stat and no content read.
@immutable
final class CalendarFileProbe {
  /// Creates a probe: [exists] false means the file is missing (then
  /// [size] is -1 and [modified] null).
  const new({required this.exists, required this.size, required this.modified});

  /// Whether the file exists on disk.
  final bool exists;

  /// The file size in bytes (-1 when missing).
  final int size;

  /// The file mtime (null when missing).
  final DateTime? modified;

  @override
  bool operator ==(Object other) {
    return other is CalendarFileProbe &&
        other.exists == exists &&
        other.size == size &&
        other.modified == modified;
  }

  @override
  int get hashCode => Object.hash(exists, size, modified);

  @override
  String toString() =>
      'CalendarFileProbe(exists: $exists, size: $size, modified: $modified)';
}

/// The parsed contents of `calendar.txt`.
final class CalendarSnapshot {
  /// Creates a snapshot of [file]'s [entries] (its lines, in order).
  new({required this.file, required this.entries})
    : _occurrences = CalendarOccurrences.of(entries);

  /// The file as it is on disk: the raw lines with their own endings, which
  /// a write splices into and [offsetOfLine] measures.
  final CalendarFileContent file;

  /// The file's lines, in order (blank and unrecognised ones included:
  /// the editor and the writer address them by index).
  final List<CalendarEntry> entries;

  /// Whether the file exists on disk.
  bool get exists => file.exists;

  /// Whether the file decoded as UTF-8 (false means it is shown and never
  /// written).
  bool get validUtf8 => file.validUtf8;

  /// Whether the file starts with a byte-order mark (kept on a rewrite).
  bool get bom => file.bom;

  /// The character offset line [index] starts at: where the editor's caret
  /// goes when an event's line is opened (#730).
  int offsetOfLine(int index) {
    var at = 0;
    for (var line = 0; line < index && line < file.lines.length; line++) {
      at += file.lines[line].raw.length;
    }
    return at;
  }

  /// The events by day, and the rules among them expanded on demand.
  final CalendarOccurrences _occurrences;

  /// The days the file writes an event on. A rule event's later
  /// occurrences are not here: ask [eventDaysIn] for a range.
  Set<DateTime> get daysWithEvents => _occurrences.writtenDays;

  /// The days from [from] to [to] (inclusive) with at least one event, the
  /// occurrences of every `rec:` event among them (#1190): the calendar's
  /// second dot for the month on screen.
  Set<DateTime> eventDaysIn(DateTime from, DateTime to) =>
      _occurrences.daysIn(from, to);

  /// The parsed lines, in order.
  List<CalendarLine> get lines => [for (final entry in entries) entry.line];

  /// Whether the file holds nothing shown at all.
  bool get isEmpty =>
      entries.every((entry) => entry.line.kind == CalendarLineKind.other);

  /// Every event on [date], from every line that carries one (a hand edit
  /// or another tool's merge can leave two), in time order — an event with
  /// no time written last, in the order the line writes them.
  ///
  /// An event with a `rec:` is here on every day its rule reaches (#1190):
  /// each one is the same event on the same line, shown on that day.
  List<CalendarEntryEvent> eventsFor(DateTime date) =>
      _occurrences.eventsOn(date);

  /// The goals that apply to [date], in the order the journal shows them:
  /// the week's, the month's, the year's.
  List<CalendarEntry> goalsFor(DateTime date) {
    final byLine = {for (final entry in entries) entry.line: entry};
    return [for (final line in calendarGoalsFor(lines, date)) ?byLine[line]];
  }

  /// Whether [date] has any event at all, a rule's occurrence included.
  bool hasEventsOn(DateTime date) => eventsFor(date).isNotEmpty;
}

/// Parses [file] into a snapshot: the store's own parse, and what an
/// in-memory fake source answers a widget test with.
CalendarSnapshot calendarSnapshotOf(CalendarFileContent file) {
  return CalendarSnapshot(
    file: file,
    entries: [
      for (var at = 0; at < file.lines.length; at++)
        CalendarEntry(
          lineIndex: at,
          line: parseCalendarLine(
            file.lines[at].text,
            weekdays: calendarWeekdays,
          ),
        ),
    ],
  );
}

/// A file of plain [lines], each ending in `\n`: what a test writes and a
/// fake source holds.
CalendarFileContent calendarFileOf(
  List<String> lines, {
  bool exists = true,
  bool validUtf8 = true,
  bool bom = false,
}) => CalendarFileContent(
  lines: [for (final line in lines) CalendarRawLine(line, '\n')],
  exists: exists,
  validUtf8: validUtf8,
  bom: bom,
);

/// Reads and writes `calendar.txt` under [root].
///
/// Stateless: every write re-reads the file inside its own chain, applies
/// the splice to what is there then and writes the result in one atomic
/// rename, as the todo store does — an external writer's change between a
/// read and a write is last-write-wins, and a file the app cannot write
/// (not UTF-8, or unreadable) is refused rather than guessed at.
final class CalendarStore implements CalendarSource {
  /// Creates a store over the library root at [root] (absolute path).
  new({required this.root});

  /// The absolute library root path.
  final String root;

  static const AppLogger _log = AppLogger(name: 'calendar');

  /// Loads and parses the file (a missing file reads as empty).
  @override
  Future<CalendarSnapshot> load() async {
    final snapshot = await _isolateLoad(root);
    _log.debug('calendar load: ${snapshot.entries.length} lines');
    return snapshot;
  }

  /// Probes the file's existence + size + mtime off the UI isolate.
  @override
  Future<CalendarFileProbe> probe() async {
    final raw = await Isolate.run(() => _probeCalendarFile(root));
    return _fileProbe(raw[0], raw[1]);
  }

  /// Adds [event] to [day], making the file and the day's line when they
  /// are missing.
  @override
  Future<CalendarSnapshot> addEvent(DateTime day, CalendarEventDraft event) {
    return _splice(
      'add@${_dayText(day)}',
      (file) => addCalendarEvent(file, day, draft: event),
    );
  }

  /// Replaces the event [ref] names with [event].
  @override
  Future<CalendarSnapshot> updateEvent(
    CalendarEventRef ref,
    CalendarEventDraft event,
  ) {
    return _splice(
      'edit@${ref.line}:${ref.start}',
      (file) => updateCalendarEvent(file, ref, event),
    );
  }

  /// Takes the event [ref] names out.
  @override
  Future<CalendarSnapshot> deleteEvent(CalendarEventRef ref) {
    return _splice(
      'delete@${ref.line}:${ref.start}',
      (file) => deleteCalendarEvent(file, ref),
    );
  }

  /// Skips [occurrence] of the repeating event [ref] names (#1191).
  @override
  Future<CalendarSnapshot> skipOccurrence(
    CalendarEventRef ref,
    DateTime occurrence,
  ) {
    return _splice(
      'skip@${ref.line}:${ref.start}:${_dayText(occurrence)}',
      (file) => skipCalendarOccurrence(file, ref, occurrence),
    );
  }

  /// Changes [occurrence] of the repeating event [ref] names, as [scope]
  /// says (#1191).
  @override
  Future<CalendarSnapshot> updateOccurrence(
    CalendarEventRef ref,
    DateTime occurrence,
    CalendarEventDraft event,
    CalendarOccurrenceScope scope,
  ) {
    return _splice(
      'edit@${ref.line}:${ref.start}:${_dayText(occurrence)}:${scope.name}',
      (file) => updateCalendarOccurrence(file, ref, occurrence, event, scope),
    );
  }

  /// Deletes [occurrence] of the repeating event [ref] names, as [scope]
  /// says (#1191).
  @override
  Future<CalendarSnapshot> deleteOccurrence(
    CalendarEventRef ref,
    DateTime occurrence,
    CalendarOccurrenceScope scope,
  ) {
    return _splice(
      'delete@${ref.line}:${ref.start}:${_dayText(occurrence)}:${scope.name}',
      (file) => deleteCalendarOccurrence(file, ref, occurrence, scope),
    );
  }

  /// Reads the file, applies [splice] to it and writes the result back —
  /// unless the splice found nothing to do (the file moved under the
  /// screen, or was never there), in which case nothing is written.
  /// Answers the file as it stands after the call.
  Future<CalendarSnapshot> _splice(
    String label,
    CalendarFileContent? Function(CalendarFileContent) splice,
  ) async {
    final (:snapshot, :bytes) = await _isolateSplice(root, splice);
    if (!snapshot.validUtf8) {
      // Shown, never written: a lossy decode would drop the bytes a write
      // did not mean to drop.
      throw StateError('$calendarFileName is not UTF-8');
    }
    if (bytes == null) {
      _log.warning('calendar $label: the file no longer holds it');
      return snapshot;
    }
    await writeFileAtomically(File(p.join(root, calendarFileName)), bytes);
    _log.info('calendar $label: written (${snapshot.entries.length} lines)');
    return snapshot;
  }
}

/// [day] as `YYYY-MM-DD`, for a log line.
String _dayText(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}'
    '-${day.day.toString().padLeft(2, '0')}';

/// Reads and parses the file in an isolate, ten years of days being 56 ms of
/// parsing: a top-level function, so that the closure captures the sendable
/// [root] alone. A missing file reads as empty.
Future<CalendarSnapshot> _isolateLoad(String root) => Isolate.run(
  () => calendarSnapshotOf(splitCalendarFile(_readCalendarBytes(root))),
);

/// Reads the file, applies [splice] to it and parses the outcome, all in an
/// isolate. No bytes when there is nothing to write: the file is not UTF-8, or
/// the splice found nothing to do.
Future<({CalendarSnapshot snapshot, Uint8List? bytes})> _isolateSplice(
  String root,
  CalendarFileContent? Function(CalendarFileContent) splice,
) => Isolate.run(() {
  final file = splitCalendarFile(_readCalendarBytes(root));
  final next = file.validUtf8 ? splice(file) : null;
  return (
    snapshot: calendarSnapshotOf(next ?? file),
    bytes: next == null ? null : encodeCalendarFile(next),
  );
});

/// Reads the file's bytes on the isolate it is called on. Null = missing file.
Uint8List? _readCalendarBytes(String root) {
  final file = File(p.join(root, calendarFileName));
  return file.existsSync() ? file.readAsBytesSync() : null;
}

/// Stats the file on the isolate it is called on (`[size, mtimeUs]`,
/// -1 for a missing one).
List<int> _probeCalendarFile(String root) {
  final file = File(p.join(root, calendarFileName));
  if (!file.existsSync()) return const <int>[-1, -1];
  final stat = file.statSync();
  return <int>[stat.size, stat.modified.microsecondsSinceEpoch];
}

/// Builds a [CalendarFileProbe] from a (`size`, `mtimeUs`) pair.
CalendarFileProbe _fileProbe(int size, int mtimeUs) {
  if (size < 0) {
    return const CalendarFileProbe(exists: false, size: -1, modified: null);
  }
  return CalendarFileProbe(
    exists: true,
    size: size,
    modified: DateTime.fromMicrosecondsSinceEpoch(mtimeUs),
  );
}

/// The `+`/`@`/`#` tokens the file carries, sigil included and `key:value`
/// tags among them: what the Add event form suggests (#730) — but for those
/// its own rows write, which are one event's rule and reminder.
Set<String> calendarSnapshotTokens(CalendarSnapshot snapshot) {
  final tokens = <String>{};
  for (final entry in snapshot.entries) {
    for (final token in entry.line.tokens) {
      tokens.add(_tokenText(token));
    }
    for (final event in entry.line.events) {
      for (final token in event.tokens) {
        tokens.add(_tokenText(token));
      }
    }
  }
  return tokens..removeWhere(_formTag.hasMatch);
}

final _formTag = RegExp('^(rec|until|except|rem):');

String _tokenText(CalendarToken token) => switch (token.kind) {
  CalendarTokenKind.project => '+${token.value}',
  CalendarTokenKind.context => '@${token.value}',
  CalendarTokenKind.tag => '#${token.value}',
  CalendarTokenKind.keyValue => token.value,
};
