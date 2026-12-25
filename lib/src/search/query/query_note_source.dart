/// The notes a query of filters names, as a source for a scan (#1502).
library;

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/query/folder_index.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_stems.dart';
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
            final double value => Variable<double>(value),
            final String value => Variable<String>(value),
            _ => throw ArgumentError('cannot bind $arg'),
          },
      ],
    )
    .get();

/// The folders typed in the `in:` filters of [query], as the library has
/// them (`FolderIndex`), read afresh.
Future<Map<String, List<String>>> resolveFolders(
  IndexDatabase db,
  SearchQuery query,
) => FolderIndex(db).resolve(query);

/// [query] compiled for the library of [db]: its folders resolved first, from
/// [folders] when it is given (kept between queries), and its words standing
/// for [wordsExpression] when that is (`compileQuery`).
///
/// With [stems], its words are also asked of the index as those stems
/// (`compileQuery`).
Future<CompiledQuery> compileFor(
  IndexDatabase db,
  SearchQuery query, {
  FolderIndex? folders,
  String? wordsExpression,
  QueryStems? stems,
}) async => compileQuery(
  query,
  folders: await (folders ?? FolderIndex(db)).resolve(query),
  wordsExpression: wordsExpression,
  stems: stems,
);

/// The Markdown notes a query without words names, in path order, a page at
/// a time off the index: what a Contains search or a replace reads when
/// filters narrow it, never the whole library listed at once. A left-out word
/// is asked of the word index once per page.
final class QueryNoteSource implements NoteSource {
  /// The notes [_query] names in [_db], and its [whiteboards] too for a scan
  /// that reads their cards ([IndexNoteSource.whiteboards]).
  new(this._db, this._query, {this.whiteboards = false});

  /// Whether the whiteboards are among them.
  final bool whiteboards;

  final IndexDatabase _db;
  final CompiledQuery _query;

  @override
  Future<int> count() async {
    final rows = await runQueryStatement(
      _db,
      _query.count(textOnly: true, whiteboards: whiteboards),
    );
    return rows.single.read<int>('c');
  }

  @override
  Future<List<ScanRow>> page(String after, int limit) async {
    final rows = await runQueryStatement(
      _db,
      _query.listed(
        limit: limit,
        after: (id: 0, orderKey: after),
        textOnly: true,
        whiteboards: whiteboards,
      ),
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
