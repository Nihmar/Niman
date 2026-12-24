/// Reading the library's notes themselves, a few at a time, as a stream
/// (#1038, #1463).
///
/// The index keeps no copy of a note's text to look through for a substring
/// or a regular expression, so the Contains search and the Contains/regex
/// replace read the notes. Both read them the same way: listed in path order
/// a batch at a time, each batch read on an isolate of its own with a few
/// side by side, and a step of them done before the question whether the
/// scan is still wanted is asked again. What is read for in each batch is
/// the caller's; the walk — the listing, the isolates, the progress, the
/// stopping — is this.
///
/// A scan ends when its stream is cancelled (a consumer that breaks out of
/// its `await for`, or cancels its subscription) or when [scanNotes]'s
/// `isCurrent` says it is no longer wanted: within a step of either, never
/// in the middle of a read.
library;

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:niman/src/db/index_database.dart';

/// A note a scan reads: its library-relative path and what the index calls it.
typedef ScanRow = ({int id, String path, String name, String? title});

/// The condition on `notes` for the Markdown files, with the [whiteboards] or
/// without.
String textFilesSql({bool whiteboards = false}) => whiteboards
    ? "(lower(substr(notes.name, -3)) = '.md' "
          "OR lower(substr(notes.name, -7)) = '.canvas')"
    : "lower(substr(notes.name, -3)) = '.md'";

/// Where a scan gets the notes to read, in path order.
abstract interface class NoteSource {
  /// How many notes the scan reads in all.
  Future<int> count();

  /// Up to [limit] notes whose path is after [after], in path order.
  Future<List<ScanRow>> page(String after, int limit);
}

/// Every Markdown note of the library's index.
final class IndexNoteSource implements NoteSource {
  /// The notes of [_db], and its [whiteboards] too for a scan that reads their
  /// cards (#1614): a replace never does.
  const new(this._db, {this.whiteboards = false});

  final IndexDatabase _db;

  /// Whether the whiteboards are among them.
  final bool whiteboards;

  String get _files =>
      'is_dir = 0 AND ${textFilesSql(whiteboards: whiteboards)}';

  @override
  Future<int> count() async =>
      (await _db
              .customSelect('SELECT count(*) AS c FROM notes WHERE $_files')
              .getSingle())
          .read<int>('c');

  @override
  Future<List<ScanRow>> page(String after, int limit) async {
    final rows = await _db
        .customSelect(
          'SELECT id, path, name, title FROM notes WHERE $_files '
          'AND path > ?1 ORDER BY path LIMIT ?2',
          variables: [Variable<String>(after), Variable<int>(limit)],
        )
        .get();
    return [for (final row in rows) _rowOf(row)];
  }

  static ScanRow _rowOf(QueryRow row) => (
    id: row.read<int>('id'),
    path: row.read<String>('path'),
    name: row.read<String>('name'),
    title: row.read<String?>('title'),
  );
}

/// The notes at `paths`, given already (a replace's candidates from the
/// full-text index): listed in path order like the index's.
final class ListNoteSource implements NoteSource {
  /// The notes at the library-relative `paths`.
  new(Iterable<String> paths) : _paths = ([...paths]..sort());

  final List<String> _paths;

  @override
  Future<int> count() async => _paths.length;

  @override
  Future<List<ScanRow>> page(String after, int limit) async {
    final rows = <ScanRow>[];
    for (final path in _paths) {
      if (path.compareTo(after) <= 0) continue;
      final slash = path.lastIndexOf('/');
      rows.add((
        id: 0,
        path: path,
        name: slash < 0 ? path : path.substring(slash + 1),
        title: null,
      ));
      if (rows.length == limit) break;
    }
    return rows;
  }
}

/// One step of a scan: what its batches found, and how far the scan is.
final class ScanStep<T> {
  /// A step that read the notes of [results] (path order); [scanned] of
  /// [total] notes have been read in all.
  const new({
    required this.results,
    required this.scanned,
    required this.total,
    this.done = false,
  });

  /// What [scanNotes]'s `read` answered for each note of this step, in path
  /// order; empty for the first step, which only tells the total.
  final List<(ScanRow, T)> results;

  /// How many notes have been read.
  final int scanned;

  /// How many notes the scan reads in all.
  final int total;

  /// Whether this is the last step: every note has been read.
  final bool done;
}

/// How many notes one batch lists, and so one isolate reads.
const int scanBatch = 200;

/// How many batches a step reads side by side.
const int scanWorkers = 4;

/// Reads the notes of [source] a step at a time: up to [workers] batches of
/// [batch] notes listed in path order, each handed to [read] — which reads
/// them on an isolate and answers one result per note, in order — side by
/// side, then a [ScanStep] of what they found.
///
/// The first step carries only the total, before any note is read. The scan
/// stops, without a last step, when [isCurrent] answers false after a step,
/// or when the stream is cancelled; a note that cannot be listed ends it
/// with the error.
Stream<ScanStep<T>> scanNotes<T>(
  NoteSource source, {
  required Future<List<T>> Function(List<ScanRow> rows) read,
  bool Function()? isCurrent,
  int batch = scanBatch,
  int workers = scanWorkers,
}) async* {
  final total = await source.count();
  yield ScanStep<T>(results: const [], scanned: 0, total: total);
  var after = '';
  var scanned = 0;
  var exhausted = false;
  var finished = false;
  while (!exhausted) {
    if (isCurrent?.call() == false) return;
    final batches = <List<ScanRow>>[];
    while (batches.length < workers) {
      final rows = await source.page(after, batch);
      if (rows.isEmpty) {
        exhausted = true;
        break;
      }
      after = rows.last.path;
      batches.add(rows);
      if (rows.length < batch) {
        exhausted = true;
        break;
      }
    }
    if (batches.isEmpty) break;
    final answers = await Future.wait([for (final rows in batches) read(rows)]);
    if (isCurrent?.call() == false) return;
    final results = <(ScanRow, T)>[];
    for (var b = 0; b < batches.length; b++) {
      scanned += batches[b].length;
      for (var i = 0; i < batches[b].length; i++) {
        results.add((batches[b][i], answers[b][i]));
      }
    }
    finished = exhausted;
    yield ScanStep<T>(
      results: results,
      scanned: scanned,
      total: total,
      done: exhausted,
    );
  }
  // The listing ran dry on a step's edge: nothing more to read, said once.
  if (!finished) {
    yield ScanStep<T>(
      results: const [],
      scanned: scanned,
      total: total,
      done: true,
    );
  }
}
