/// The notes a query of filters names, as a source for a scan (#1502).
library;

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/search_query.dart';

/// Runs [statement] on [db].
Future<List<QueryRow>> runQueryStatement(
  IndexDatabase db,
  QueryStatement statement,
) => db
    .customSelect(
      statement.sql,
      variables: [
        for (final arg in statement.args)
          switch (arg) {
            final int value => Variable<int>(value),
            final String value => Variable<String>(value),
            _ => throw ArgumentError('cannot bind $arg'),
          },
      ],
    )
    .get();

/// The folders typed in the `in:` filters of [query], as the library has
/// them: any case of a folder's name finds it (`Projects`, `projects`,
/// `Été`, `ete`), folded as the word index folds, over the folder rows alone
/// — `is_dir = 1` through `notes_dir_path`, a few thousand rows at a million
/// notes. A folder the library has no row for maps to none.
Future<Map<String, List<String>>> resolveFolders(
  IndexDatabase db,
  SearchQuery query,
) async {
  final typed = {
    for (final filter in query.filters)
      if (filter.kind == FilterKind.folder) filter.value,
  };
  if (typed.isEmpty) return const {};
  final byFold = <String, List<String>>{};
  for (final name in typed) {
    byFold.putIfAbsent(foldForIndex(name), () => []).add(name);
  }
  final folders = {for (final name in typed) name: <String>[]};
  final rows = await runQueryStatement(db, (
    sql: 'SELECT path FROM notes WHERE is_dir = 1',
    args: const [],
  ));
  for (final row in rows) {
    final path = row.read<String>('path');
    for (final name in byFold[foldForIndex(path)] ?? const <String>[]) {
      folders[name]!.add(path);
    }
  }
  return folders;
}

/// [query] compiled for the library of [db]: its folders resolved first.
Future<CompiledQuery> compileFor(IndexDatabase db, SearchQuery query) async =>
    compileQuery(query, folders: await resolveFolders(db, query));

/// The Markdown notes a query without words names, in path order, a page at
/// a time off the index: what a Contains search or a replace reads when
/// filters narrow it, never the whole library listed at once. A left-out word
/// is asked of the word index once per page.
final class QueryNoteSource implements NoteSource {
  /// The notes [_query] names in [_db].
  new(this._db, this._query);

  final IndexDatabase _db;
  final CompiledQuery _query;

  @override
  Future<int> count() async {
    final rows = await runQueryStatement(_db, _query.count(markdownOnly: true));
    return rows.single.read<int>('c');
  }

  @override
  Future<List<ScanRow>> page(String after, int limit) async {
    final rows = await runQueryStatement(
      _db,
      _query.listed(limit: limit, after: after, markdownOnly: true),
    );
    return [
      for (final row in rows)
        (
          id: row.read<int>('id'),
          path: row.read<String>('path'),
          name: row.read<String>('name'),
          title: row.read<String?>('title'),
        ),
    ];
  }
}
