import 'dart:math' show min;

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/referrer_dao.dart';
import 'package:niman/src/db/rename_dao.dart';
import 'package:niman/src/db/tree_pager.dart';

/// Paths per `WHERE path IN (…)` statement: SQLite binds 999 variables by
/// default (32766 since 3.32), so a whole candidate set is looked up in
/// statement-sized chunks rather than in one (#360).
const _pathChunk = 500;

/// The rows a read of a whole folder takes at once: the UI isolate reads them
/// one by one, and a thousand is a part of a frame.
const _rowPage = 1000;

/// Query helpers over the materialized notes tree.
final class NoteDao {
  /// Creates the DAO backed by the given [IndexDatabase].
  new(this._db);

  final IndexDatabase _db;

  /// Who links to a note: the reverse lookups over the link edges.
  late final ReferrerDao referrers = ReferrerDao(_db);

  /// What a rename by rules needs to know of the files.
  late final RenameDao renames = RenameDao(_db, this);

  /// Rows directly under the library root (parent id 0), directories first.
  Future<List<Note>> topLevel() {
    return (_db.select(_db.notes)
          ..where((t) => t.parent.equals(0))
          ..orderBy([
            (t) => OrderingTerm.desc(t.isDir),
            (t) => OrderingTerm.asc(t.nameKey),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  /// Children of the row with id [parentId], in [sort]'s order (#726):
  /// directories first whatever the field, then the field in its own
  /// direction, the name breaking ties.
  Future<List<Note>> children(
    int parentId, {
    TreeSort sort = TreeSort.nameAsc,
  }) async {
    // The order first, as one value, then the rows a part at a time: a row
    // costs the UI isolate its reading whatever it holds, and a folder of
    // twenty thousand notes read at once was four frames.
    final order = [
      for (final term in _treeOrder(sort)) _termSql(term(_db.notes)),
    ].join(', ');
    final row = await _db
        .customSelect(
          'SELECT group_concat(id ORDER BY $order) AS ids FROM notes '
          'WHERE parent = ?',
          variables: [Variable.withInt(parentId)],
          readsFrom: {_db.notes},
        )
        .getSingle();
    final ids = [
      for (final id in row.read<String?>('ids')?.split(',') ?? const <String>[])
        int.parse(id),
    ];
    final rows = <Note>[];
    for (var i = 0; i < ids.length; i += _pathChunk) {
      final part = ids.sublist(i, min(i + _pathChunk, ids.length));
      final found = await (_db.select(
        _db.notes,
      )..where((t) => t.id.isIn(part))).get();
      final byId = {for (final note in found) note.id: note};
      rows.addAll([for (final id in part) ?byId[id]]);
    }
    return rows;
  }

  static String _termSql(OrderingTerm term) =>
      '${(term.expression as GeneratedColumn).name} '
      '${term.mode == OrderingMode.desc ? 'DESC' : 'ASC'}';

  /// The reads by position in the tree's order: pages, ranks, counts.
  late final TreePager _pager = TreePager(_db);

  /// One page of the children of [parentId], in [sort]'s order: at most
  /// [limit] rows, the ones after [after] (a row of the previous page) — a
  /// keyset, not an offset, so the page after the hundred-thousandth row
  /// is as cheap as the first (#1064). With [before] instead, the [limit]
  /// rows immediately before it, still in the tree's order (#1200); giving
  /// both is an error.
  ///
  /// The cursor compares the sort's terms one after the other, in their own
  /// directions: folders first, then the field, then the name key and the
  /// name — the terms of `notes_tree` for a name order, which then reads
  /// `limit` index entries and sorts nothing.
  Future<List<Note>> childrenPage(
    int parentId, {
    required int limit,
    TreeSort sort = TreeSort.nameAsc,
    Note? after,
    Note? before,
  }) {
    return _pager.page(
      parentId,
      limit: limit,
      sort: sort,
      after: after,
      before: before,
    );
  }

  /// How many children the row with id [parentId] has (#1200).
  Future<int> childCount(int parentId) => _pager.childCount(parentId);

  /// How many siblings of [note] sort before it in [sort]'s order: its
  /// position among its parent's children (#1200). The same comparison
  /// [childrenPage] pages by, counted.
  Future<int> rankOf(Note note, {TreeSort sort = TreeSort.nameAsc}) =>
      _pager.rankOf(note, sort: sort);

  /// [limit] children of [parentId] from position [offset] on in [sort]'s
  /// order (#1200): for a page with no loaded neighbour to page from, an
  /// O(offset) walk of the index.
  Future<List<Note>> childrenAt(
    int parentId, {
    required int offset,
    required int limit,
    TreeSort sort = TreeSort.nameAsc,
  }) => _pager.at(parentId, offset: offset, limit: limit, sort: sort);

  /// Prepares the read the tree's first page runs, off the critical path
  /// (#315, #1135): one row of the root in [sort]'s order, through
  /// [childrenAt] at offset 0, which is how `TreePages` reads a page that has
  /// no loaded neighbour, the first one of every folder. It is that call and
  /// not a copy of its statement, so the two cannot drift apart
  /// (`note_dao_window_test.dart` holds them to the same SQL, and
  /// `tree_pages_test.dart` holds `TreePages` to `childrenAt`).
  Future<void> warmUpTree({TreeSort sort = TreeSort.nameAsc}) async {
    await childrenAt(0, offset: 0, limit: 1, sort: sort);
  }

  /// The first child of [parentId], in [sort]'s order and after [after] when
  /// given, whose name starts with [foldedPrefix] as `foldName` folds names
  /// (#1200): the tree's type-ahead, asked of the index.
  Future<Note?> firstChildStartingWith(
    int parentId,
    String foldedPrefix, {
    TreeSort sort = TreeSort.nameAsc,
    Note? after,
  }) => _pager.firstChildStartingWith(
    parentId,
    foldedPrefix,
    sort: sort,
    after: after,
  );

  /// Every note that belongs to the root or to one of the [expandedPaths],
  /// in tree order — [sort]'s order the same way [children] reads it.
  ///
  /// Used for single-query tree flattening: one round-trip to the database
  /// returns every potentially visible row.
  Future<List<Note>> tree(
    Iterable<String> expandedPaths, {
    TreeSort sort = TreeSort.nameAsc,
  }) async {
    final ids = await _expandedIds(expandedPaths);
    return await treeQuery(ids, sort: sort).get();
  }

  /// The ids of the folders at [paths]: a seek on the unique path each.
  Future<List<int>> _expandedIds(Iterable<String> paths) async {
    if (paths.isEmpty) return const [];
    final query = _db.selectOnly(_db.notes)
      ..addColumns([_db.notes.id])
      ..where(_db.notes.path.isIn(paths));
    return [for (final row in await query.get()) row.read(_db.notes.id)!];
  }

  /// The statement behind [tree]: the children of the root and of the folders
  /// with the ids [expandedIds], parent by parent.
  ///
  /// Ordered by `parent` first, then by the tree's terms, so a name order
  /// walks the `notes_tree` index one parent after the other and sorts
  /// nothing (#1064, #1070); the previous `parent = 0 OR parent IN (…)`
  /// could not use it and sorted every row of every open folder in a
  /// temporary b-tree. The rows of one parent come out in the same order as
  /// before, which is all the caller groups them by.
  @visibleForTesting
  SimpleSelectStatement<$NotesTable, Note> treeQuery(
    Iterable<int> expandedIds, {
    TreeSort sort = TreeSort.nameAsc,
  }) {
    return _db.select(_db.notes)
      ..where((t) => t.parent.isIn([0, ...expandedIds]))
      ..orderBy([(t) => OrderingTerm.asc(t.parent), ..._treeOrder(sort)]);
  }

  /// The tree's own order terms for [sort] (#726): folders first, then the
  /// field — the name breaking ties where the field cannot (a folder's
  /// size is 0, two files saved in the same second share a time).
  static OrderingTerm _nameTie(Expression<Object> column, TreeSort sort) =>
      sort.order == TreeOrder.name && sort.descending
      ? OrderingTerm.desc(column)
      : OrderingTerm.asc(column);

  static List<OrderingTerm Function($NotesTable)> _treeOrder(TreeSort sort) {
    OrderingTerm by(Expression<Object> column) =>
        sort.descending ? OrderingTerm.desc(column) : OrderingTerm.asc(column);
    return [
      (t) => OrderingTerm.desc(t.isDir),
      switch (sort.order) {
        TreeOrder.name => (t) => by(t.nameKey),
        TreeOrder.modified => (t) => by(t.modified),
        TreeOrder.created => (t) => by(t.created),
        TreeOrder.size => (t) => by(t.size),
      },
      // The name key breaks ties of another field, and the name itself the
      // ties of the key (names that differ in case only). In a name order
      // the field already is the key: the tie-break goes the same way, or a
      // second ascending term would undo a descending order.
      if (sort.order != TreeOrder.name) (t) => OrderingTerm.asc(t.nameKey),
      (t) => _nameTie(t.name, sort),
    ];
  }

  /// The row at library-relative `path`, or null when absent.
  Future<Note?> find(String path) async {
    final rows = await (_db.select(
      _db.notes,
    )..where((t) => t.path.equals(path))).get();
    return rows.isEmpty ? null : rows.first;
  }

  /// The directory row whose path spells [path], or null: the folder
  /// `NoteOps.ensureFolder` reuses rather than making a second one under a
  /// different spelling (#847).
  ///
  /// The exact spelling wins (#857: a library holding `Journal/` and
  /// `journal/` must not have one redirected into the other), and it is the
  /// only lookup the `notes_dir_path` index can serve (#858). Only a miss
  /// falls back to a case-insensitive scan, which walks every folder row;
  /// of several that differ only by case, the first by path is taken.
  Future<Note?> folderIgnoringCase(String path) async {
    final exact =
        await (_db.select(_db.notes)
              ..where((t) => t.path.equals(path) & t.isDir.equals(true)))
            .getSingleOrNull();
    if (exact != null) return exact;
    final rows = await _db
        .customSelect(
          'SELECT * FROM notes WHERE is_dir = 1 AND path = ? COLLATE NOCASE '
          'ORDER BY path LIMIT 1',
          variables: [Variable.withString(path)],
          readsFrom: {_db.notes},
        )
        .get();
    return rows.isEmpty ? null : _db.notes.map(rows.first.data);
  }

  /// The folder [parent] holds named [name] — one path segment — as the
  /// library spells it, or null when it holds none (#1246).
  ///
  /// The exact spelling wins (#857) and is a point lookup on the unique
  /// `path`; otherwise the first folder whose name differs only in case is
  /// taken, by path, from the parent's children in `notes_tree` — where
  /// [folderIgnoringCase] would walk every folder row.
  ///
  /// Case folds as SQLite's `lower()` does, ASCII only, the way
  /// `COLLATE NOCASE` folds there: a capital outside A–Z is another name.
  Future<Note?> folderChild(Note? parent, String name) async {
    assert(!name.contains('/'), 'folderChild takes one segment: "$name"');
    final parentPath = parent?.path ?? '';
    final exact =
        await (_db.select(_db.notes)..where(
              (t) =>
                  t.path.equals(resolvePath(parentPath, name)) &
                  t.isDir.equals(true),
            ))
            .getSingleOrNull();
    if (exact != null) return exact;
    // `lower()` is SQLite's, ASCII only, matching `COLLATE NOCASE` above;
    // `name_key` cannot answer "the same name": it also folds accents and
    // zero-strips digit runs, so `2` and `02` share one.
    final rows = await _db
        .customSelect(
          'SELECT * FROM notes WHERE parent = ? AND is_dir = 1 '
          'AND lower(name) = lower(?) ORDER BY path LIMIT 1',
          variables: [
            Variable.withInt(parent?.id ?? 0),
            Variable.withString(name),
          ],
          readsFrom: {_db.notes},
        )
        .get();
    return rows.isEmpty ? null : _db.notes.map(rows.first.data);
  }

  /// The rows at [paths], keyed by path, one `WHERE path IN (…)` per
  /// [_pathChunk] paths (a path the index does not hold is absent from the
  /// map, which is what [missingAmong] reads backwards).
  ///
  /// A candidate set is looked up whole: pairing a batch's new paths
  /// against its vanished ones used to ask for one gone row at a time,
  /// `SELECT … WHERE path = ?` per (live × gone) pair — a 1000-note folder
  /// move ran in the order of 10⁶ statements inside one batch (#360).
  Future<Map<String, Note>> byPaths(Iterable<String> paths) async {
    final wanted = paths.toSet().toList(growable: false);
    if (wanted.isEmpty) return const {};
    final rows = <String, Note>{};
    for (var i = 0; i < wanted.length; i += _pathChunk) {
      final end = i + _pathChunk < wanted.length
          ? i + _pathChunk
          : wanted.length;
      final batch = wanted.sublist(i, end);
      final found = await (_db.select(
        _db.notes,
      )..where((t) => t.path.isIn(batch))).get();
      for (final row in found) {
        rows[row.path] = row;
      }
    }
    return rows;
  }

  /// Which of [paths] the index does not hold, in one query: the notes a
  /// caller keeps open that the tree no longer has (#289).
  Future<Set<String>> missingAmong(Iterable<String> paths) async {
    final wanted = paths.toSet();
    if (wanted.isEmpty) return const <String>{};
    final path = _db.notes.path;
    final asked = wanted.toList(growable: false);
    // A chunk at a time: SQLite refuses a statement of more than 32766
    // variables, and a selection can mark more rows than that.
    for (var i = 0; i < asked.length; i += _pathChunk) {
      final end = min(i + _pathChunk, asked.length);
      final rows =
          await (_db.selectOnly(_db.notes)
                ..addColumns([path])
                ..where(path.isIn(asked.sublist(i, end))))
              .get();
      for (final row in rows) {
        wanted.remove(row.read(path));
      }
    }
    return wanted;
  }

  /// The [limit] notes modified last, newest first, leaving out the ones
  /// under [excludeFolder] (the templates): the Home's recently modified
  /// tile (#535).
  ///
  /// `is_dir = 0` and the order on `modified` are what the `notes_recent`
  /// index holds (`IndexDatabase`), so the query walks that index from its
  /// end and stops after [limit] rows, whatever the library's size.
  Future<List<Note>> recentlyModified({
    int limit = 8,
    String excludeFolder = '',
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM notes WHERE is_dir = 0${_outside(excludeFolder)} '
          'ORDER BY modified DESC LIMIT ?',
          variables: [..._outsideArgs(excludeFolder), Variable.withInt(limit)],
          readsFrom: {_db.notes},
        )
        .get();
    return [for (final row in rows) _db.notes.map(row.data)];
  }

  /// A note picked at random, outside [excludeFolder], or null when there
  /// is none: the Home's random note tile (#535).
  ///
  /// A random id and the first note at or after it: one seek on the
  /// primary key. `ORDER BY random()` would read every row to pick one.
  /// Notes after a gap of deleted ids come up more often, which a tile
  /// that only wants something to reread can live with. The sign bit is
  /// masked rather than `abs()`ed: `abs` of the smallest integer throws.
  ///
  /// The id is drawn once, in a scalar subquery, and `+is_dir` keeps the
  /// planner off `notes_recent`: with the index on hand it scanned it,
  /// drew a fresh threshold per row, and the lowest ids always won (#666).
  Future<Note?> randomNote({String excludeFolder = ''}) async {
    final where = '+is_dir = 0${_outside(excludeFolder)}';
    final args = _outsideArgs(excludeFolder);
    final picked = await _db
        .customSelect(
          'SELECT * FROM notes WHERE $where AND id >= '
          '(SELECT (random() & 9223372036854775807) % (max(id) + 1) '
          'FROM notes) ORDER BY id LIMIT 1',
          variables: args,
          readsFrom: {_db.notes},
        )
        .getSingleOrNull();
    final row =
        picked ??
        await _db
            .customSelect(
              'SELECT * FROM notes WHERE $where ORDER BY id LIMIT 1',
              variables: args,
              readsFrom: {_db.notes},
            )
            .getSingleOrNull();
    return row == null ? null : _db.notes.map(row.data);
  }

  /// The SQL that keeps a row out of [folder]'s subtree; empty for none.
  static String _outside(String folder) =>
      folder.isEmpty ? '' : ' AND NOT (path >= ? AND path < ?)';

  static List<Variable<Object>> _outsideArgs(String folder) {
    if (folder.isEmpty) return const [];
    final range = subtreePathRange(folder);
    return [Variable.withString(range.from), Variable.withString(range.to)];
  }

  /// All directory rows, path-ordered (for move-target pickers).
  ///
  /// `is_dir = 1` rather than the bare column: SQLite matches an index on
  /// an equality, not on a truthiness test, and the difference at a
  /// million notes is a scan of every row against a walk of the folders
  /// (T-M6-01).
  Future<List<Note>> folders() async {
    final folders = <Note>[];
    while (true) {
      final after = folders.isEmpty ? null : folders.last.path;
      final page =
          await (_db.select(_db.notes)
                ..where(
                  (t) =>
                      t.isDir.equals(true) &
                      (after == null
                          ? const Constant(true)
                          : t.path.isBiggerThanValue(after)),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.path)])
                ..limit(_rowPage))
              .get();
      folders.addAll(page);
      if (page.length < _rowPage) return folders;
    }
  }

  /// The paths of the notes (files, not folders) under [folder], at any
  /// depth; every note's for the root (empty).
  ///
  /// A range on the path, like [subtreeRows], so a folder is an index
  /// seek however large the library: the journal's calendar reads a
  /// month's entries this way (#7).
  Future<List<String>> filePathsUnder(String folder) async {
    final path = _db.notes.path;
    final range = folder.isEmpty ? null : subtreePathRange(folder);
    final paths = <String>[];
    while (true) {
      final query = _db.selectOnly(_db.notes)
        ..addColumns([path])
        ..where(_db.notes.isDir.equals(false))
        ..orderBy([OrderingTerm.asc(path)])
        ..limit(_rowPage);
      if (range != null) query.where(path.isSmallerThanValue(range.to));
      if (paths.isNotEmpty) {
        query.where(path.isBiggerThanValue(paths.last));
      } else if (range != null) {
        query.where(path.isBiggerOrEqualValue(range.from));
      }
      final rows = await query.get();
      paths.addAll([for (final row in rows) row.read(path)!]);
      if (rows.length < _rowPage) return paths;
    }
  }

  /// How many files are under [folder], at any depth, counted no further than
  /// [atMost]: what a folder of a million costs is what the asker can use.
  Future<int> fileCountUnder(String folder, {required int atMost}) async {
    final range = folder.isEmpty ? null : subtreePathRange(folder);
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS files FROM (SELECT 1 FROM notes '
          'WHERE is_dir = 0 '
          '${range == null ? '' : 'AND path >= ? AND path < ? '}'
          'LIMIT ?)',
          variables: [
            if (range != null) ...[
              Variable.withString(range.from),
              Variable.withString(range.to),
            ],
            Variable.withInt(atMost),
          ],
        )
        .getSingle();
    return row.read<int>('files');
  }

  /// Every indexed row: O(the library) in memory, a few hundred MB at a
  /// million notes. For the tests, which check what the index holds; the
  /// app reads rows a directory or a page at a time (#1201).
  @visibleForTesting
  Future<List<Note>> allRows() {
    return _db.select(_db.notes).get();
  }

  /// Whether any of [stems] (lowercased file stems, as `noteStem` writes
  /// them) is also a stem or an alias of a note other than the ones with ids
  /// [own]: the names a link to one of them could be mistaken for a link to
  /// the other (#919).
  ///
  /// Asked in statement-sized chunks of stems, each an index lookup on the
  /// stem, and stops at the first chunk that finds one: a folder of a
  /// hundred thousand files is hundreds of statements, not one per file.
  Future<bool> stemsHeldBeyond(Iterable<String> stems, Set<int> own) async {
    final wanted = stems.toSet().toList(growable: false);
    for (var i = 0; i < wanted.length; i += _pathChunk) {
      final end = i + _pathChunk < wanted.length
          ? i + _pathChunk
          : wanted.length;
      final query = _db.selectOnly(_db.noteStems, distinct: true)
        ..addColumns([_db.noteStems.noteId])
        ..where(_db.noteStems.stem.isIn(wanted.sublist(i, end)));
      for (final row in await query.get()) {
        if (!own.contains(row.read(_db.noteStems.noteId))) return true;
      }
    }
    return false;
  }

  /// Whether the index holds any row at all: the first index's own
  /// precondition, answered without loading a row (`Indexer.indexTreeFirst`).
  Future<bool> hasRows() async {
    final row = await _db
        .customSelect('SELECT 1 AS one FROM notes LIMIT 1')
        .getSingleOrNull();
    return row != null;
  }

  /// The highest row id, or 0 when the index is empty: rows above it were
  /// inserted since, which is how a scan finds the notes it just added.
  Future<int> maxId() async {
    final row = await _db
        .customSelect('SELECT max(id) AS m FROM notes')
        .getSingle();
    return row.read<int?>('m') ?? 0;
  }

  /// How many notes (files, not folders) the index holds — the
  /// denominator a scan's progress reports against.
  Future<int> noteCount() async {
    final row = await _db
        .customSelect('SELECT count(*) AS c FROM notes WHERE is_dir = 0')
        .getSingle();
    return row.read<int>('c');
  }

  /// Deletes the row at `path` and every descendant row, returning the
  /// number of rows deleted.
  ///
  /// The subtree's dependent rows (FTS by `rowid`, stems/tags/links by
  /// note id) are wiped in the same transaction, through subqueries over
  /// the still-present notes rows — so a subtree of any size costs a
  /// constant number of statements, never an argument-list per note.
  Future<int> deleteSubtree(String path) {
    // Every statement binds the same three arguments.
    const where = 'path = ? OR (path >= ? AND path < ?)';
    final range = subtreePathRange(path);
    final args = [path, range.from, range.to];
    return _db.transaction(() async {
      // Dependents first (they select the ids from notes), then the notes
      // rows themselves.
      await _db.customStatement(
        'DELETE FROM notes_fts WHERE rowid IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM stems_fts WHERE rowid IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_anchors_fts WHERE rowid IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_headings WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_blocks WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_stems WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_tags WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM frontmatter_fields WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM pending_links WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM dangling_links WHERE note_id IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_links WHERE from_note IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      await _db.customStatement(
        'DELETE FROM note_links WHERE to_note IN '
        '(SELECT id FROM notes WHERE $where)',
        args,
      );
      return await _db.customUpdate(
        'DELETE FROM notes WHERE $where',
        variables: [for (final arg in args) Variable<String>(arg)],
        updates: {_db.notes},
      );
    });
  }

  /// The row at `path` and every descendant row (the directory subtree).
  ///
  /// Never the library's: [path] is not empty (#1201).
  Future<List<Note>> subtreeRows(String path) async {
    assert(path.isNotEmpty, 'the library is not read whole as a subtree');
    final range = subtreePathRange(path);
    return await (_db.select(_db.notes)..where(
          (t) =>
              t.path.equals(path) |
              (t.path.isBiggerOrEqualValue(range.from) &
                  t.path.isSmallerThanValue(range.to)),
        ))
        .get();
  }
}

/// The half-open path range holding everything under [path].
///
/// A subtree used to be found with `LIKE 'path/%'`, which reads every row
/// in the table: SQLite's LIKE is case-insensitive by default, and an
/// index built on the default collation cannot answer it. A range on the
/// same prefix is an index seek instead — a second saved per deleted
/// folder at a million notes (T-M6-01).
///
/// `to` is the prefix with its trailing `/` replaced by the next
/// character in the alphabet, `0`, which is the first string that sorts
/// after every descendant.
({String from, String to}) subtreePathRange(String path) =>
    (from: '$path/', to: '${path}0');

/// Escapes SQL `LIKE` wildcards in [s] so it can be used safely with an
/// `ESCAPE '\'` clause. Public: the contains search (T-M3-08) builds its
/// pattern with it.
String sqlLikeEscape(String s) {
  return s
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
