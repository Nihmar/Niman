/// Reads the whiteboards waiting in `whiteboard_index` for their links
/// (#1612), as the Shelf reads its books: queued, one at a time, each written
/// through the content store's link resolver and dangling-link store.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/whiteboard_index_table.dart';
import 'package:niman/src/whiteboard/whiteboard_links.dart';
import 'package:path/path.dart' as p;

/// The link index of the library's whiteboards.
final class WhiteboardLinkIndex {
  /// Creates the reader over [_db], with the content store's link writer.
  new(this._db, this._store, this._dao);

  final IndexDatabase _db;
  final IndexContentStore _store;
  final NoteDao _dao;

  /// Reads every waiting whiteboard whose path is in [only] (all when null),
  /// newest first as the files' rows stand. Call inside the indexer's mutex.
  Future<void> refresh(String root, {Iterable<String>? only}) async {
    await ensureWhiteboardIndex(_db);
    final wanted = only?.toSet();
    final rows = await _db
        .customSelect(
          'SELECT n.id AS id, n.path AS path FROM $whiteboardIndexTable w '
          'JOIN notes n ON n.id = w.id '
          'WHERE w.state = $whiteboardWaiting '
          'ORDER BY n.modified DESC, n.id DESC',
        )
        .get();
    for (final row in rows) {
      final path = row.read<String>('path');
      if (wanted != null && !wanted.contains(path)) continue;
      final note = await _dao.find(path);
      if (note == null) {
        await _db.customUpdate(
          'DELETE FROM $whiteboardIndexTable WHERE id = ?',
          variables: [Variable<int>(row.read<int>('id'))],
        );
        continue;
      }
      final read = await readWhiteboardLinks(p.join(root, path), path);
      await _store.writeWhiteboardLinks(note, read.links);
      await _db.customUpdate(
        'UPDATE $whiteboardIndexTable SET state = $whiteboardRead WHERE id = ?',
        variables: [Variable<int>(note.id)],
        updates: {_db.notes},
      );
    }
    await _store.dangling.flush();
  }
}
