/// The notes that hold another form of the words, after the notes that hold
/// the words themselves (#1508).
library;

import 'package:drift/drift.dart' show QueryRow;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/note_rank.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_note_source.dart';

/// The best [need] notes of [compiled] that hold a form of each word and are
/// not among [skip], the rows of `CompiledQuery.signals`, in the order the
/// ranking gives them. Empty when the query has no word with a stem.
///
/// The index picks twice as many notes as are wanted by the weighted `bm25`
/// of both tables, over the first [cap] matches in its own order, and the
/// signals of `note_rank.dart` put those in order, as they do the exact
/// matches: the closeness of the words is not one of them, since a form of a
/// word is no word to stand beside another.
Future<List<QueryRow>> stemmedNotes(
  IndexDatabase db,
  CompiledQuery compiled, {
  required int need,
  required Set<int> skip,
  required int cap,
  required DateTime now,
}) async {
  final stemmed = compiled.stemmed;
  if (stemmed == null || need <= 0) return const [];
  final best = await runQueryStatement(
    db,
    stemmed.best(limit: need * 2, exclude: skip, cap: cap),
  );
  if (best.isEmpty) return const [];
  final scores = {
    for (final row in best) row.read<int>('id'): -row.read<double>('score'),
  };
  final rows = {
    for (final row in await runQueryStatement(
      db,
      CompiledQuery.signals(scores.keys, mostLinks: mostLinks),
    ))
      row.read<int>('id'): row,
  };
  final order = rankNotes([
    for (final MapEntry(key: id, value: row) in rows.entries)
      NoteRank(
        id: id,
        score: scores[id]!,
        modified: row.read<DateTime>('modified'),
        links: row.read<int>('links'),
      ),
  ], now: now);
  return [for (final id in order.take(need)) rows[id]!];
}
