import 'dart:convert';

import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/journal/journal_days.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/todo_store_blocking.dart';

/// What the library's own files say was done each day (#1576): counted from
/// them each time and never copied, so all their past is there.
final class FileActivity {
  /// The counts by day; a feature that is off has none.
  const new({
    this.tasks = const {},
    this.journal = const {},
    this.books = const {},
  });

  /// The tasks done, by the day their line says.
  final Map<DateTime, int> tasks;

  /// The days with a journal entry, one each.
  final Map<DateTime, int> journal;

  /// The files finished, by the day their companion note says.
  final Map<DateTime, int> books;

  /// Counts the files of the library [session] has open, for the [features]
  /// that are on.
  static Future<FileActivity> read(
    LibrarySession session,
    Features features,
  ) async {
    final root = session.root;
    if (root == null) return const FileActivity();
    final (tasks, journal, books) = await (
      features.isOn(LibraryFeature.todo) ? tasksDone(root) : _none,
      features.isOn(LibraryFeature.journal) ? _journalDays(session) : _none,
      features.isOn(LibraryFeature.readers) ? _finished(session) : _none,
    ).wait;
    return FileActivity(tasks: tasks, journal: journal, books: books);
  }

  static Future<Map<DateTime, int>> get _none async => const {};

  /// The tasks done in the library at [root], by day: the completed lines of
  /// `done.txt`, and those still in `todo.txt`. Years of them are read and
  /// parsed on an isolate; a line with no day it was done on counts nowhere.
  static Future<Map<DateTime, int>> tasksDone(String root) =>
      runApart(() => _tasksDone(root));

  static Map<DateTime, int> _tasksDone(String root) {
    final counts = <DateTime, int>{};
    for (final bytes in readTodoFiles(root)) {
      if (bytes == null) continue;
      final text = utf8.decode(bytes, allowMalformed: true);
      for (final line in const LineSplitter().convert(text)) {
        final day = parseTodoLine(line).completionDate;
        if (day != null) counts[day] = (counts[day] ?? 0) + 1;
      }
    }
    return counts;
  }

  static Future<Map<DateTime, int>> _journalDays(LibrarySession session) async {
    final ops = session.ops;
    if (ops == null) return const {};
    final settings = await ops.journal;
    final paths = await ops.notePathsUnder(settings.folder);
    return {for (final day in journalDays(settings, paths)) day: 1};
  }

  /// Each file once, whatever the notes about it: the first companion is the
  /// one its verdict is written to.
  static Future<Map<DateTime, int>> _finished(LibrarySession session) async {
    final fields = await session.fieldSource;
    if (fields == null) return const {};
    final (finished, annotates) = await (
      fields.fieldValues(FileVerdict.finishedKey),
      fields.fieldValues(CompanionNotes.key),
    ).wait;
    final days = {
      for (final (:note, :value) in finished)
        note.id: ?FileVerdict.ofFields({
          FileVerdict.finishedKey: [value],
        }).finished,
    };
    final counts = <DateTime, int>{};
    final files = <String>{};
    for (final (:note, :value) in annotates) {
      final file = CompanionNotes.queryOf(value, from: note.path).target;
      if (!files.add(file)) continue;
      if (days[note.id] case final day?) counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }
}
