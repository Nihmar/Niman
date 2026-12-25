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
import 'package:niman/src/db/index_work.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';

/// Makes the stems of the notes again.
final class IndexRestem {
  /// Creates the pass over [_db], reading through [_tree] and writing
  /// through [_store], its writes the steps of [_work].
  new(this._db, this._tree, this._store, this._work, this.beforeWrite)
    : _log = const AppLogger(name: 'indexer');

  final IndexDatabase _db;
  final IndexTree _tree;
  final IndexContentStore _store;
  final IndexWork _work;
  final AppLogger _log;

  /// How many notes are read and written per chunk.
  static const int chunk = 200;

  /// The notes the pass reads: Markdown, and not too big to be stemmed — a
  /// note past that has no stem row, and would be read whole for nothing.
  static const String _notes =
      "is_dir = 0 AND lower(substr(name, -3)) = '.md' "
      'AND size <= $maxStemmedBytes';

  /// Awaited between a chunk's read and its write (the indexer's test hook).
  final Future<void> Function() beforeWrite;

  bool _running = false;

  /// Runs the pass if one is owed; answers how many notes it made again. Its
  /// writes take the indexer's lock a step at a time, and the reads go on
  /// without it. [stopped], or the index closing, ends the pass between two
  /// steps.
  Future<int> run(String root, {bool Function()? stopped}) async {
    if (_running) return 0;
    _running = true;
    try {
      return await _run(root, stopped);
    } finally {
      _running = false;
    }
  }

  Future<int> _run(String root, bool Function()? stopped) async {
    final state = _store.stemState;
    final clock = Stopwatch()..start();
    final total = await _work.step(() async {
      final pass = await state.pass;
      if (pass == null) return -1;
      // The whiteboards are read by their queue, once the notes are done.
      await _store.dangling.whiteboards.all();
      final row = await _db
          .customSelect(
            'SELECT count(*) AS c FROM notes WHERE id > ? AND $_notes',
            variables: [Variable.withInt(pass.cursor)],
          )
          .getSingle();
      return row.read<int>('c');
    });
    if (total < 0) return 0;
    _log.info('stems: making them again for $total note(s)');
    var done = 0;
    while (true) {
      if (_work.stopping || (stopped?.call() ?? false)) return done;
      final taken = await _work.step(() async {
        final pass = await state.pass;
        if (pass == null) return null;
        final page = await _db
            .customSelect(
              'SELECT id, path, sha256 FROM notes '
              'WHERE id > ? AND $_notes ORDER BY id LIMIT $chunk',
              variables: [Variable.withInt(pass.cursor)],
            )
            .get();
        // The step that finds no note left is the one that ends the pass:
        // nothing can be written between the two.
        if (page.isEmpty) await state.finish();
        return (pass: pass, page: page);
      });
      if (taken == null || taken.page.isEmpty) break;
      final rows = taken.page;
      final contents = await _work.cancellable(
        (cancel) => _tree.readRelContents(
          root,
          [for (final row in rows) row.read<String>('path')],
          total: total,
          doneBase: done,
          cancel: cancel,
        ),
      );
      // Cut short, maybe: a note missing here is not one no one can read.
      if (_work.stopping) return done;
      await beforeWrite();
      final wrote = await _work.step(
        () => _db.transaction(() async {
          // The languages changed while the chunk was read: the pass it was
          // read for is another one, which starts from its own cursor, and
          // moving that on would skip every note up to this chunk's last.
          final now = await state.pass;
          if (now == null ||
              now.signature != taken.pass.signature ||
              now.cursor != taken.pass.cursor ||
              // Changed and changed back: the pass looks the same, and the
              // notes were read with the languages in between.
              contents.values.any(
                (content) => content.columns.signature != now.signature,
              )) {
            return false;
          }
          for (final row in rows) {
            final content = contents[row.read<String>('path')];
            if (content == null) {
              // The note could not be read now (gone, or locked). Its row
              // loses its digest, which makes every scan try that note again
              // until one reads it: the pass does not wait for it, or a note
              // no one can read would have it start over at every open.
              await _db.customStatement(
                'UPDATE notes SET sha256 = NULL WHERE id = ?',
                <Object?>[row.read<int>('id')],
              );
              continue;
            }
            // A note changed since it was read has been indexed again, with
            // the languages now in effect.
            if (content.sha256 != row.read<String?>('sha256')) continue;
            await _store.writeStems(row.read<int>('id'), content.columns);
          }
          await state.advance(rows.last.read<int>('id'));
          return true;
        }),
      );
      if (wrote) done += rows.length;
      await Future<void>.delayed(Duration.zero);
    }
    _log.info(
      'stems: $done note(s) made again in ${clock.elapsedMilliseconds} ms',
    );
    return done;
  }
}
