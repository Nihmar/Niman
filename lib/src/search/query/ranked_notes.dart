/// The notes a query's words match, the most relevant first (#1506).
library;

import 'package:drift/drift.dart' show QueryRow;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/note_rank.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_note_source.dart';
import 'package:niman/src/search/query/stemmed_notes.dart';
import 'package:path/path.dart' as p;

/// How many notes named exactly as the query are looked up at most: a
/// library may have a `README` in every folder.
const int _mostNamed = 50;

/// The best [limit] notes of [compiled], the rows of `CompiledQuery.signals`.
///
/// bm25 picks twice as many notes as are wanted, over all the matches or,
/// when the query ends in a short prefix, the first [rankedMatches] of them
/// (#1039). The signals of `note_rank.dart` are read for those alone and put
/// them in order, so what they cost does not grow with the matches. The
/// notes [name] is the whole title, file name or alias of are looked up
/// beside them, and go first wherever bm25 or the cut would have left them.
///
/// Notes that hold a form of a word, not the word (#1508), come after all of
/// those, and are asked for only when they fall short of [limit]: the second
/// statement fills what the first leaves, never reading the notes it gave.
/// The cut of a short prefix (#1039) bounds them too.
Future<List<QueryRow>> rankedNotes(
  IndexDatabase db,
  CompiledQuery compiled, {
  required int limit,
  required int rankedMatches,
  required String name,
  required DateTime now,
}) async {
  // The matches come off the index in rowid order and the first query stops
  // after the cap, so it is cheap however broad the query is. Short of the
  // cap, nothing is left out; at it, the ranking sees the matches up to the
  // cap-th one.
  final edge = !compiled.endsInShortPrefix
      ? const <QueryRow>[]
      : await runQueryStatement(db, compiled.edge(rankedMatches));
  final upTo = edge.isEmpty ? null : edge.single.read<int>('rowid');

  final best = await runQueryStatement(
    db,
    compiled.best(limit: limit * 2, upTo: upTo),
  );
  final scores = {
    for (final row in best) row.read<int>('id'): -row.read<double>('score'),
  };
  final nearStatement = compiled.near(scores.keys, upTo: upTo);
  final near = nearStatement == null
      ? const <int>{}
      : _ids(await runQueryStatement(db, nearStatement));
  final words = nameWords(name);
  final named = words.isEmpty
      ? const <int>{}
      : _ids(
          await runQueryStatement(
            db,
            compiled.named(name.trim(), limit: _mostNamed),
          ),
        );

  final ids = {...scores.keys, ...named};
  if (ids.isEmpty) {
    return await stemmedNotes(
      db,
      compiled,
      need: limit,
      skip: const {},
      cap: rankedMatches,
      now: now,
    );
  }
  final rows = {
    for (final row in await runQueryStatement(
      db,
      CompiledQuery.signals(ids, mostLinks: mostLinks),
    ))
      row.read<int>('id'): row,
  };
  final order = rankNotes([
    for (final MapEntry(key: id, value: row) in rows.entries)
      NoteRank(
        id: id,
        score: scores[id] ?? 0,
        modified: row.read<DateTime>('modified'),
        links: row.read<int>('links'),
        near: near.contains(id),
        exact: named.contains(id) || _isNamed(row, words),
      ),
  ], now: now);
  final given = [for (final id in order.take(limit)) rows[id]!];
  return [
    ...given,
    ...await stemmedNotes(
      db,
      compiled,
      need: limit - given.length,
      skip: {for (final row in given) row.read<int>('id')},
      cap: rankedMatches,
      now: now,
    ),
  ];
}

Set<int> _ids(List<QueryRow> rows) => {
  for (final row in rows) row.read<int>('id'),
};

/// Whether [words] (`nameWords`) are the title or the file name of [row]:
/// what the lookup by name, which compares the characters, does not see —
/// accents, a dash for a space.
bool _isNamed(QueryRow row, String words) {
  if (words.isEmpty) return false;
  final title = row.read<String?>('title');
  return (title != null && nameWords(title) == words) ||
      nameWords(p.basenameWithoutExtension(row.read<String>('name'))) == words;
}
