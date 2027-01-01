/// File store over `todo.txt` / `done.txt` (T-TD-02,
/// migration + change probing in T-TD-03).
///
/// The two files at the library root are the source of truth; the store
/// keeps no cached state (every mutation re-reads inside the writer
/// chain, so concurrent ops serialize and external edits are
/// last-write-wins, per the plan's conflict rules). Untouched lines are
/// written back from [TodoTask.toLine], so they stay byte-identical;
/// each file keeps its dominant line ending and its trailing-newline
/// state across rewrites.
///
/// Isolate discipline (the Android FUSE rule): file *content* and stats
/// are read off the UI isolate via [Isolate.run]; parsing the returned
/// bytes is pure CPU work and stays on the caller. Writes are single
/// small atomic renames through `core/files.dart`, like the note ops.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/recurring_line.dart';
import 'package:niman/src/todo/task_line_edit.dart';
import 'package:niman/src/todo/task_link.dart' show TaskFile;
import 'package:niman/src/todo/todo_file_names.dart';
import 'package:niman/src/todo/todo_files.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/todo/todo_store_blocking.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/todo/todo_file_names.dart';

/// One task with its 0-based line index in its file.
///
/// The UI filters entries for display (e.g. hiding blank lines) and
/// passes [lineIndex] back to the store ops, so display order never
/// disturbs file order.
///
/// An entry is told apart by **identity**, on purpose: it knows neither its
/// file nor anything else that would make two lookalikes (the same index and
/// text in `todo.txt` and `done.txt`) the same task, so it has no `==`.
final class TodoEntry {
  /// Creates an entry for [task] at file line [lineIndex].
  const new({required this.lineIndex, required this.task});

  /// The 0-based line index in `todo.txt` or `done.txt`.
  final int lineIndex;

  /// The parsed line.
  final TodoTask task;
}

/// The parsed contents of both files: every line (including blank ones,
/// in file order) paired with its line index.
final class TodoSnapshot {
  /// Creates a snapshot of the open ([todo]) and completed ([done]) tasks.
  const new({required this.todo, required this.done});

  /// The `todo.txt` lines, in file order.
  final List<TodoEntry> todo;

  /// The `done.txt` lines, in file order.
  final List<TodoEntry> done;
}

/// Existence + size + mtime of one todo file, read off the UI isolate
/// ([TodoStore.probe]).
///
/// The tab's revision-driven refresh compares these before reloading: a
/// session event that did not move either file (any note edit anywhere)
/// costs two stats and no content read.
@immutable
final class TodoFileProbe {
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
    return other is TodoFileProbe &&
        other.exists == exists &&
        other.size == size &&
        other.modified == modified;
  }

  @override
  int get hashCode => Object.hash(exists, size, modified);
}

/// Reads and writes `todo.txt` / `done.txt` under [root].
///
/// Stateless: each mutation re-reads both files at the head of the
/// serialized writer chain, applies its transform, and atomically
/// rewrites the files whose lines changed (a file whose lines did not
/// change is left alone, so its mtime never churns the watcher).
final class TodoStore implements TodoSource {
  /// Creates a store over the library root at [root] (absolute path).
  new({required this.root});

  /// The absolute library root path.
  final String root;

  /// Serialized writer chain: every mutation runs inside [_synchronized],
  /// so concurrent ops apply one at a time in call order (the same
  /// pattern the note ops use).
  Future<void> _chain = Future<void>.value();

  static const AppLogger _log = AppLogger(name: 'todo');

  /// Loads both files (missing files read as empty) and parses every
  /// line. Not chained: atomic renames make torn reads impossible, so a
  /// load racing a mutation sees either the old or the new file, never
  /// a mix.
  @override
  Future<TodoSnapshot> load() async {
    final snapshot = await _readSnapshot(root);
    _log.debug(
      'todo load: ${snapshot.todo.length} open, ${snapshot.done.length} done',
    );
    return snapshot;
  }

  /// Appends [line] to `todo.txt`, creating both files empty when
  /// missing. Returns the fresh snapshot.
  ///
  /// Throws [ArgumentError] when [line] holds more than one line.
  @override
  Future<TodoSnapshot> add(String line) async {
    _requireSingleLine(line);
    return await _mutate(
      op: 'add',
      ensureFiles: true,
      allowCreate: true,
      apply: (todo, done) => todo.add(line),
    );
  }

  /// Probes both files' existence + size + mtime off the UI isolate.
  ///
  /// The tab's revision-driven refresh calls this first and only reloads
  /// content when the probes moved.
  @override
  Future<({TodoFileProbe todo, TodoFileProbe done})> probe() async {
    final raw = await _probeFiles(root);
    return (todo: _fileProbe(raw[0], raw[1]), done: _fileProbe(raw[2], raw[3]));
  }

  /// Moves every completed (`x`) line from `todo.txt` to the end of
  /// `done.txt`, preserving order on both sides (the T-TD-03 migration:
  /// self-heals after external tools write `x` lines back into
  /// `todo.txt`). Returns the fresh snapshot.
  ///
  /// Idempotent: with nothing to archive neither file is rewritten (and
  /// no file is created). A missing `done.txt` is created when lines
  /// actually move.
  @override
  Future<TodoSnapshot> migrateCompleted() {
    return _mutate(
      op: 'migrate',
      allowCreate: true,
      apply: (todo, done) {
        // The frontmatter block stays where it is: it is not a task, so
        // it is not something the archive can move.
        final start = frontmatterLineCount(todo);
        final archived = <String>[];
        var line = start;
        while (line < todo.length) {
          if (isCompletedTodoLine(todo[line])) {
            archived.add(todo.removeAt(line));
          } else {
            line++;
          }
        }
        done.addAll(archived);
      },
    );
  }

  /// Replaces the `todo.txt` line at [lineIndex] with [line] (edit).
  /// Returns the fresh snapshot.
  ///
  /// Throws [ArgumentError] when [line] holds more than one line and
  /// [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> updateTodoAt(int lineIndex, String line) async {
    _requireSingleLine(line);
    return await _mutate(
      op: 'edit-todo',
      apply: (todo, done) => todo[lineIndex] = line,
    );
  }

  /// Replaces the `done.txt` line at [lineIndex] with [line] (edit from
  /// the done view). Returns the fresh snapshot.
  ///
  /// Throws [ArgumentError] when [line] holds more than one line and
  /// [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> updateDoneAt(int lineIndex, String line) async {
    _requireSingleLine(line);
    return await _mutate(
      op: 'edit-done',
      apply: (todo, done) => done[lineIndex] = line,
    );
  }

  /// Removes the `todo.txt` line at [lineIndex] outright (no trash —
  /// these are todo.txt lines, not notes). Returns the fresh snapshot.
  ///
  /// Throws [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> deleteTodoAt(int lineIndex) {
    return _mutate(
      op: 'delete-todo',
      apply: (todo, done) => todo.removeAt(lineIndex),
    );
  }

  /// Removes the `done.txt` line at [lineIndex] outright. Returns the
  /// fresh snapshot.
  ///
  /// Throws [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> deleteDoneAt(int lineIndex) {
    return _mutate(
      op: 'delete-done',
      apply: (todo, done) => done.removeAt(lineIndex),
    );
  }

  /// Puts [line] back at [lineIndex] of its file, or at the end of one that
  /// is shorter by now. Returns the fresh snapshot.
  ///
  /// Throws [ArgumentError] when [line] holds more than one line.
  @override
  Future<TodoSnapshot> insertAt(
    int lineIndex,
    String line, {
    required bool done,
  }) async {
    _requireSingleLine(line);
    return await _mutate(
      op: 'insert@$lineIndex',
      allowCreate: true,
      apply: (todoLines, doneLines) {
        final lines = done ? doneLines : todoLines;
        lines.insert(min(lineIndex, lines.length), line);
      },
    );
  }

  /// Replaces the lines [edits] name (the rename rewrite of the links in
  /// the tasks, #1152). Both files are read again here, inside the writer
  /// chain, so an edit lands on the line as it is now: an edit finds its line
  /// by its old text ([applyLineEdits]), and a line another tool changed or
  /// removed is left alone. Every other line is written back byte-identical,
  /// and a file no edit changed is not written. Returns the fresh snapshot.
  @override
  Future<TodoSnapshot> replaceLines(List<TaskLineEdit> edits) {
    return _mutate(
      op: 'replace-lines',
      apply: (todo, done) {
        applyLineEdits(todo, [
          for (final edit in edits)
            if (edit.file == TaskFile.todo) edit,
        ]);
        applyLineEdits(done, [
          for (final edit in edits)
            if (edit.file == TaskFile.done) edit,
        ]);
      },
    );
  }

  /// Appends the [todo] lines to `todo.txt` and the [done] lines to
  /// `done.txt` in one pass, creating either file when missing (Move to
  /// tasks, #1152). `todo.txt` is written first: a failure between the two
  /// files leaves tasks in the note and in the file, never in neither.
  ///
  /// Throws [ArgumentError] when a line holds more than one line.
  @override
  Future<TodoSnapshot> addLines({
    required List<String> todo,
    required List<String> done,
  }) async {
    [...todo, ...done].forEach(_requireSingleLine);
    return await _mutate(
      op: 'add-lines',
      ensureFiles: true,
      allowCreate: true,
      apply: (todoLines, doneLines) {
        todoLines.addAll(todo);
        doneLines.addAll(done);
      },
    );
  }

  /// Removes the last line equal to each of [todo] and [done] from its file
  /// ([removeLastEqual]): Undo of [addLines].
  @override
  Future<TodoSnapshot> removeLines({
    required List<String> todo,
    required List<String> done,
  }) {
    return _mutate(
      op: 'remove-lines',
      apply: (todoLines, doneLines) {
        removeLastEqual(todoLines, todo);
        removeLastEqual(doneLines, done);
      },
    );
  }

  /// Checks the `todo.txt` line at [lineIndex] on [today]: removes it
  /// from `todo.txt` and appends the completed line to the end of
  /// `done.txt` ([completeTodoLine], so priority and the creation date
  /// are kept). Either file is created empty when missing. A task with a
  /// readable `rec:` also gets its next copy appended to `todo.txt`
  /// ([nextRecurringLine]), in the same write as the archive. Returns the
  /// fresh snapshot.
  ///
  /// Checking an already-completed line still archives it to `done.txt`.
  /// Throws [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> checkAt(int lineIndex, DateTime today) {
    return _mutate(
      op: 'check@$lineIndex',
      ensureFiles: true,
      allowCreate: true,
      apply: (todo, done) {
        final raw = todo.removeAt(lineIndex);
        done.add(completeTodoLine(raw, today));
        final next = nextRecurringLine(raw, today);
        if (next != null) todo.add(next);
      },
    );
  }

  /// Unchecks the `done.txt` line at [lineIndex]: removes it from
  /// `done.txt` and appends the reopened line to the end of `todo.txt`
  /// ([uncompleteTodoLine], so priority and the creation date are kept).
  /// Either file is created empty when missing. Returns the fresh
  /// snapshot.
  ///
  /// Throws [RangeError] when [lineIndex] is out of range.
  @override
  Future<TodoSnapshot> uncheckAt(int lineIndex) {
    return _mutate(
      op: 'uncheck@$lineIndex',
      ensureFiles: true,
      allowCreate: true,
      apply: (todo, done) {
        final raw = done.removeAt(lineIndex);
        todo.add(uncompleteTodoLine(raw));
      },
    );
  }

  /// Runs [apply] against fresh copies of both files' lines inside the
  /// writer chain, rewrites the files whose lines changed, and returns
  /// the fresh snapshot. With [ensureFiles], missing files are created
  /// empty even when their lines did not change (first add); with
  /// [allowCreate], a missing file is created when [apply] actually
  /// changed its lines (check/uncheck/migrate), while other ops hitting
  /// a missing file throw a [StateError]. [op] names the mutation in the
  /// debug log.
  Future<TodoSnapshot> _mutate({
    required String op,
    required void Function(List<String> todo, List<String> done) apply,
    bool ensureFiles = false,
    bool allowCreate = false,
  }) {
    return _synchronized(() async {
      final (:todoFile, :doneFile) = await _readFiles(root);
      final todoLines = <String>[...todoFile.lines];
      final doneLines = <String>[...doneFile.lines];
      apply(todoLines, doneLines);
      // Unchanged files are left alone (no mtime churn for the watcher);
      // [ensureFiles] additionally creates missing files (first add).
      final next = await _prepared(
        todoLines,
        doneLines,
        todoFile:
            !_sameLines(todoLines, todoFile.lines) ||
                (ensureFiles && !todoFile.exists)
            ? todoFile
            : null,
        doneFile:
            !_sameLines(doneLines, doneFile.lines) ||
                (ensureFiles && !doneFile.exists)
            ? doneFile
            : null,
      );
      if (next.todo case final bytes?) {
        await _writeFile(
          todoFileName,
          bytes,
          allowCreate: ensureFiles || allowCreate,
        );
      }
      if (next.done case final bytes?) {
        await _writeFile(
          doneFileName,
          bytes,
          allowCreate: ensureFiles || allowCreate,
        );
      }
      _log.info(
        'todo $op: open ${todoFile.lines.length}->${todoLines.length}, '
        'done ${doneFile.lines.length}->${doneLines.length}',
      );
      return next.snapshot;
    });
  }

  /// Enqueues [fn] behind the writer chain; errors reach the caller
  /// without breaking the chain.
  Future<T> _synchronized<T>(Future<T> Function() fn) {
    final next = _chain.then((_) => fn());
    _chain = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// Atomically rewrites [name] with [bytes]. A missing file is
  /// only created with [allowCreate]; any other op hitting a missing
  /// file throws a [StateError].
  Future<void> _writeFile(
    String name,
    Uint8List bytes, {
    required bool allowCreate,
  }) async {
    final target = File(p.join(root, name));
    if (!allowCreate && !await target.exists()) {
      throw StateError('Missing todo file: "$name"');
    }
    await writeFileAtomically(target, bytes);
  }
}

/// Builds a [TodoFileProbe] from a ([size], [mtimeUs]) pair ([size] < 0 =
/// missing file).
TodoFileProbe _fileProbe(int size, int mtimeUs) {
  if (size < 0) {
    return const TodoFileProbe(exists: false, size: -1, modified: null);
  }
  return TodoFileProbe(
    exists: true,
    size: size,
    modified: DateTime.fromMicrosecondsSinceEpoch(mtimeUs),
  );
}

// Everything below that reads, splits, parses or joins the files whole runs in
// an isolate: `done.txt` only grows, and twenty thousand done tasks took 350 ms
// of parsing at every reload and every check of a box. Each is a top-level
// function, so its [Isolate.run] closure captures the sendable arguments
// alone: the store itself holds an unsendable future chain.

/// Reads both files and splits them into their lines.
Future<({TodoFileContent todoFile, TodoFileContent doneFile})> _readFiles(
  String root,
) => Isolate.run(() {
  final [todo, done] = readTodoFiles(root);
  return (todoFile: splitTodoFile(todo), doneFile: splitTodoFile(done));
});

/// Reads both files and parses their tasks.
Future<TodoSnapshot> _readSnapshot(String root) => Isolate.run(() {
  final [todo, done] = readTodoFiles(root);
  return _snapshotOf(splitTodoFile(todo).lines, splitTodoFile(done).lines);
});

/// The snapshot of the two files' new lines, and the bytes of each file that
/// is to be written (the ones given; null for the others).
Future<({TodoSnapshot snapshot, Uint8List? todo, Uint8List? done})> _prepared(
  List<String> todoLines,
  List<String> doneLines, {
  required TodoFileContent? todoFile,
  required TodoFileContent? doneFile,
}) => Isolate.run(() {
  Uint8List? bytesOf(TodoFileContent? file, List<String> lines) => file == null
      ? null
      : utf8.encode(joinTodoFile(file.copyWith(lines: lines)));
  return (
    snapshot: _snapshotOf(todoLines, doneLines),
    todo: bytesOf(todoFile, todoLines),
    done: bytesOf(doneFile, doneLines),
  );
});

/// Stats both files.
Future<List<int>> _probeFiles(String root) =>
    Isolate.run(() => probeTodoFiles(root));

TodoSnapshot _snapshotOf(List<String> todo, List<String> done) =>
    TodoSnapshot(todo: _parseEntries(todo), done: _parseEntries(done));

/// Parses content [lines] into snapshot entries with line indices.
///
/// A leading frontmatter block is not made of tasks: its fences and keys
/// were showing up in the list as three tasks called `---`, `title: …`
/// and `---`. The lines are skipped, not removed — [TodoEntry.lineIndex]
/// addresses the real file line, and every edit, delete and archive
/// writes through it, so the block has to keep its place in the file.
List<TodoEntry> _parseEntries(List<String> lines) {
  final start = frontmatterLineCount(lines);
  return <TodoEntry>[
    for (var i = start; i < lines.length; i++)
      TodoEntry(lineIndex: i, task: parseTodoLine(lines[i])),
  ];
}

/// Whether two line lists hold the same lines in the same order.
bool _sameLines(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// Throws [ArgumentError] when [line] holds more than one line (an op
/// argument must never smuggle extra lines into a file).
void _requireSingleLine(String line) {
  if (line.contains('\n') || line.contains('\r')) {
    throw ArgumentError('A task must be a single line');
  }
}
