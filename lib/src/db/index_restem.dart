/// The pass that makes the stems of every note again (#1508).
///
/// The stems of a note depend on the languages in effect when it was read, and
/// `stems_fts` is contentless: a stem cannot be changed without reading the
/// note again. When the library's languages change so that the set of
/// stemmers does, this reads the notes, in the order of their ids, and writes
/// the rows of the stem table alone — the exact columns do not depend on it —
/// as the content pass of a first index reads them, with its progress.
///
/// What is done is in the index (`StemState`): the cursor moves with each
/// chunk, in the same transaction as its rows, and the pass is finished only
/// by the step that finds no note left. A pass that is stopped — the library
/// closes, the app is killed — resumes at the next open from its cursor.
library;

import 'package:drift/drift.dart' show Variable;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_tree.dart';

/// Makes the stems of the notes again.
final class IndexRestem {
  /// Creates the pass over [_db], reading through [_tree] and writing
  /// through [_store].
  new(this._db, this._tree, this._store)
    : _log = const AppLogger(name: 'indexer');

  final IndexDatabase _db;
  final IndexTree _tree;
  final IndexContentStore _store;
  final AppLogger _log;

  /// How many notes are read and written per chunk.
  static const int chunk = 200;

  static const String _notes = "is_dir = 0 AND lower(substr(name, -3)) = '.md'";

  bool _running = false;

  /// Runs the pass if one is owed; answers how many notes it made again. Each
  /// [step] takes the indexer's lock for its writes, and the reads go on
  /// without it. [stopped] ends the pass between two chunks.
  Future<int> run(
    String root, {
    required Future<T> Function<T>(Future<T> Function() fn) step,
    bool Function()? stopped,
  }) async {
    if (_running) return 0;
    _running = true;
    try {
      return await _run(root, step, stopped);
    } finally {
      _running = false;
    }
  }

  Future<int> _run(
    String root,
    Future<T> Function<T>(Future<T> Function() fn) step,
    bool Function()? stopped,
  ) async {
    final state = _store.stemState;
    if (await step(() => state.pending) == null) return 0;
    final clock = Stopwatch()..start();
    final total = await step(() async {
      final row = await _db
          .customSelect(
            'SELECT count(*) AS c FROM notes WHERE id > ? AND $_notes',
            variables: [Variable.withInt(await state.cursor)],
          )
          .getSingle();
      return row.read<int>('c');
    });
    _log.info('stems: making them again for $total note(s)');
    var done = 0;
    while (true) {
      if (stopped?.call() ?? false) return done;
      final rows = await step(() async {
        final page = await _db
            .customSelect(
              'SELECT id, path, sha256 FROM notes '
              'WHERE id > ? AND $_notes ORDER BY id LIMIT $chunk',
              variables: [Variable.withInt(await state.cursor)],
            )
            .get();
        // The step that finds no note left is the one that ends the pass:
        // nothing can be written between the two.
        if (page.isEmpty) await state.finish();
        return page;
      });
      if (rows.isEmpty) break;
      final contents = await _tree.readRelContents(
        root,
        [for (final row in rows) row.read<String>('path')],
        total: total,
        doneBase: done,
      );
      await step(
        () => _db.transaction(() async {
          for (final row in rows) {
            final content = contents[row.read<String>('path')];
            // A note changed since it was read has been indexed again, with
            // the languages now in effect.
            if (content == null ||
                content.sha256 != row.read<String?>('sha256')) {
              continue;
            }
            await _store.writeStems(row.read<int>('id'), content.columns);
          }
          await state.advance(rows.last.read<int>('id'));
        }),
      );
      done += rows.length;
      await Future<void>.delayed(Duration.zero);
    }
    _log.info(
      'stems: $done note(s) made again in ${clock.elapsedMilliseconds} ms',
    );
    return done;
  }
}
