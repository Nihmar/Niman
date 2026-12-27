/// What the index says of the files a person renames by rules.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/core/files.dart' show parentOf;
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/rename/rename_file.dart';

/// The files at some paths, and the names their folders hold besides theirs.
typedef RenameFiles = ({
  List<RenameFile> files,
  Map<String, Set<String>> others,
});

/// Reads the files to rename, a batch of ids to a query.
final class RenameDao {
  /// Reads from the given index.
  const new(this._db, this._dao);

  final IndexDatabase _db;
  final NoteDao _dao;

  /// Under SQLite's limit of variables in a statement.
  static const int _chunk = 400;

  /// The files at [paths] that are there, by folder and then by name: who
  /// wrote each, the date in its properties and how many notes link to it.
  Future<RenameFiles> read(Iterable<String> paths) async {
    final rows = (await _dao.byPaths(paths)).values.toList();
    final folders = {
      for (final row in rows) row: nameSortKey(parentOf(row.path)),
    };
    rows.sort((a, b) {
      final folder = folders[a]!.compareTo(folders[b]!);
      if (folder != 0) return folder;
      final key = a.nameKey.compareTo(b.nameKey);
      return key != 0 ? key : a.path.compareTo(b.path);
    });
    final ids = [for (final row in rows) row.id];
    final authors = {
      ...await _texts(
        'SELECT id, authors AS text FROM $shelfBooksTable '
        'WHERE authors IS NOT NULL AND id IN',
        ids,
      ),
      // A note's own word, over what its book says.
      ...await _texts(
        'SELECT note_id AS id, min(value) AS text FROM frontmatter_fields '
        "WHERE key IN ('author', 'authors') AND note_id IN",
        ids,
        after: 'GROUP BY note_id',
      ),
    };
    final links = await _texts(
      'SELECT to_note AS id, '
      'group_concat(DISTINCT from_note) AS text FROM note_links '
      'WHERE from_note <> to_note AND to_note IN',
      ids,
      after: 'GROUP BY to_note',
    );
    final files = [
      for (final row in rows)
        RenameFile(
          row.path,
          isDir: row.isDir,
          author: (authors[row.id] ?? '').trim(),
          date: row.date,
          linkedBy: {
            if (links[row.id] case final notes?)
              for (final note in notes.split(',')) int.parse(note),
          },
        ),
    ];
    final renamed = {for (final row in rows) row.path};
    final parents = {
      for (final (index, row) in rows.indexed) row.parent: files[index].parent,
    };
    final others = <String, Set<String>>{};
    for (final MapEntry(key: id, value: parent) in parents.entries) {
      final names = await _db
          .customSelect(
            'SELECT name FROM notes WHERE parent = ?',
            variables: [Variable.withInt(id)],
            readsFrom: {_db.notes},
          )
          .get();
      final prefix = parent.isEmpty ? '' : '$parent/';
      others[parent] = {
        for (final row in names)
          if (row.read<String>('name') case final name
              when !renamed.contains('$prefix$name'))
            name,
      };
    }
    return (files: files, others: others);
  }

  Future<Map<int, String>> _texts(
    String select,
    List<int> ids, {
    String after = '',
  }) async {
    final texts = <int, String>{};
    for (var at = 0; at < ids.length; at += _chunk) {
      final some = ids.skip(at).take(_chunk).toList();
      final rows = await _db
          .customSelect(
            '$select (${List.filled(some.length, '?').join(', ')}) $after',
            variables: [for (final id in some) Variable.withInt(id)],
          )
          .get();
      for (final row in rows) {
        texts[row.read<int>('id')] = row.read<String>('text');
      }
    }
    return texts;
  }
}
