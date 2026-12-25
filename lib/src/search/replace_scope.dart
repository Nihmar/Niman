/// The notes a replace reaches when the search it follows had filters (#1502).
///
/// A replace goes through whatever set of notes the query found: the words
/// the filters leave, the tag's notes, a folder's. Whole words ask the index
/// for the notes the full query names; Contains and a regular expression read
/// the notes the filters name — the words are what they look for, and the
/// index cannot say which notes hold them.
library;

import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/query/query_note_source.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The notes [scope] names, as a source to read: all of them for a query of
/// filters, paged off the index; those the full query matches for [words],
/// listed at once like the phrase lookup of an unfiltered replace.
Future<NoteSource> replaceScopeSource(
  IndexDatabase db,
  SearchQuery scope, {
  required bool words,
}) async {
  final compiled = await compileFor(db, words ? scope : scope.withoutWords);
  if (compiled.match == null) {
    return QueryNoteSource(db, compiled, whiteboards: true);
  }
  final rows = await runQueryStatement(db, compiled.paths());
  return ListNoteSource([for (final row in rows) row.read<String>('path')]);
}

/// The library-relative paths of the notes [scope] names, in path order.
Future<List<String>> replaceScopePaths(
  IndexDatabase db,
  SearchQuery scope, {
  required bool words,
}) async {
  final source = await replaceScopeSource(db, scope, words: words);
  final paths = <String>[];
  var after = '';
  while (true) {
    final rows = await source.page(after, scanBatch);
    if (rows.isEmpty) break;
    paths.addAll([for (final row in rows) row.path]);
    after = rows.last.path;
  }
  return paths;
}
