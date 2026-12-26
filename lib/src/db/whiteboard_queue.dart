/// The whiteboards that have to be read, or read again (#1612, #1614).
library;

import 'package:drift/drift.dart';
import 'package:niman/src/db/dao.dart' show subtreePathRange;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/whiteboard_index_table.dart';
import 'package:niman/src/links/link_kind.dart';

/// A whiteboard to read: its row id, its library-relative path and its size.
typedef WaitingWhiteboard = ({int id, String path, int size});

/// The rows of `whiteboard_index`, over the index.
///
/// A whiteboard is queued by SQLite when its row is made or changes
/// (`whiteboard_index_table.dart`). What this class adds is the other half:
/// the path of a card names whichever file answers it best
/// (`whiteboard_targets.dart`), so a file that comes or goes can change what
/// it names, and the whiteboards that name a file of that name are queued
/// again. They are few, and reading one is reading a small file.
///
/// On a file from before the queue nothing is asked of it, until [ensure].
final class WhiteboardQueue {
  /// The queue of [_db].
  new(this._db);

  final IndexDatabase _db;

  bool _there = false;

  /// Whether the file has the queue.
  Future<bool> get exists async =>
      _there = _there || await hasWhiteboardIndex(_db);

  /// Makes the queue where it is missing.
  Future<void> ensure() async {
    if (_there) return;
    await ensureWhiteboardIndex(_db);
    _there = true;
  }

  /// The rows at [path] and under it are about to go: the whiteboards with an
  /// edge to one of them are read again. A card then waits for its file, or
  /// finds another one of the name.
  Future<void> going(String path) async {
    if (!await exists) return;
    await _queue(
      'SELECT l.from_note FROM notes n JOIN note_links l ON l.to_note = n.id '
      'WHERE (n.path = ?1 OR (n.path >= ?2 AND n.path < ?3)) '
      'AND l.kind IN ${LinkKind.canvasSql}',
      _range(path),
    );
  }

  /// Files named [stems] came to be, or came to be elsewhere: the whiteboards
  /// with a path that ends in one of those names are read again.
  Future<void> came(Iterable<String> stems) async {
    final all = stems.toList(growable: false);
    if (all.isEmpty || !await exists) return;
    await _queue(
      'SELECT note_id FROM dangling_links '
      'WHERE stem IN (${List.filled(all.length, '?').join(', ')}) '
      'AND kind IN ${LinkKind.canvasPathsSql}',
      [for (final stem in all) Variable<String>(stem)],
    );
  }

  /// The files under [folder] came with it from another path: as [came], by
  /// the names they have in the index.
  Future<void> cameWith(String folder) async {
    if (!await exists) return;
    await _queue(
      'SELECT d.note_id FROM dangling_links d '
      'WHERE d.kind IN ${LinkKind.canvasPathsSql} AND EXISTS '
      '(SELECT 1 FROM note_stems s JOIN notes n ON n.id = s.note_id '
      'WHERE s.stem = d.stem '
      'AND (n.path = ?1 OR (n.path >= ?2 AND n.path < ?3)))',
      _range(folder),
    );
  }

  /// More files came than were kept count of: every whiteboard with a path in
  /// it is read again.
  Future<void> cameMany() async {
    if (!await exists) return;
    await _queue(
      'SELECT note_id FROM dangling_links '
      'WHERE kind IN ${LinkKind.canvasPathsSql}',
      const [],
    );
  }

  /// Every whiteboard is read again: the languages their words are stemmed in
  /// changed.
  Future<void> all() async {
    if (!await exists) return;
    await _queue('SELECT id FROM $whiteboardIndexTable', const []);
  }

  /// The whiteboards to read, the last changed first: those of [only], or all
  /// when null.
  Future<List<WaitingWhiteboard>> waiting({Iterable<String>? only}) async {
    if (!await exists) return const [];
    final rows = await _db
        .customSelect(
          'SELECT n.id AS id, n.path AS path, n.size AS size '
          'FROM $whiteboardIndexTable w '
          'JOIN notes n ON n.id = w.id '
          'WHERE w.state <> $whiteboardRead '
          'ORDER BY n.modified DESC, n.id DESC',
        )
        .get();
    final wanted = only?.toSet();
    return [
      for (final row in rows)
        if (row.read<String>('path') case final path
            when wanted == null || wanted.contains(path))
          (id: row.read<int>('id'), path: path, size: row.read<int>('size')),
    ];
  }

  static int _takes = 0;

  /// Marks the whiteboards [ids] as being read, before their files are, and
  /// answers the mark. A change of a whiteboard puts it back in the queue, and
  /// another reader marks it as its own: either way what was read under this
  /// mark is not to be written ([taken]).
  Future<int> take(Iterable<int> ids) async {
    final mark = -++_takes;
    await _db.customUpdate(
      'UPDATE $whiteboardIndexTable SET state = $mark '
      'WHERE state <> $whiteboardRead AND id IN (${ids.join(', ')})',
    );
    return mark;
  }

  /// The whiteboards that still have [mark].
  Future<Set<int>> taken(int mark) async {
    final rows = await _db
        .customSelect(
          'SELECT id FROM $whiteboardIndexTable WHERE state = $mark',
        )
        .get();
    return {for (final row in rows) row.read<int>('id')};
  }

  /// The whiteboard with row id [id] is in the index.
  Future<void> read(int id) => _db.customStatement(
    'UPDATE $whiteboardIndexTable SET state = $whiteboardRead WHERE id = ?',
    [id],
  );

  Future<void> _queue(String ids, List<Variable<Object>> variables) =>
      _db.customUpdate(
        'UPDATE $whiteboardIndexTable SET state = $whiteboardWaiting '
        'WHERE state <> $whiteboardWaiting AND id IN ($ids)',
        variables: variables,
      );

  static List<Variable<Object>> _range(String path) {
    final range = subtreePathRange(path);
    return [
      Variable<String>(path),
      Variable<String>(range.from),
      Variable<String>(range.to),
    ];
  }
}
