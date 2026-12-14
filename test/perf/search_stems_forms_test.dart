// How a query of several words finds the notes that hold each word or a form
// of it (#1508): the alternatives measured, on two full-text tables of
// `NIMAN_SCALE` notes (200 000 by default; 1 000 000 is the gate).
//
// Full-text cannot AND across two tables in one `MATCH`, so the question is
// sets of rowids. Two forms were built:
//
//  * **sets**: for each word the union of its rowids in both tables, the words
//    intersected, the first 20 000 in rowid order scored by `bm25` in one pass
//    over each table (`rowid <= max` and `+rowid IN (candidates)`);
//  * **chained `IN`**: the first word's set, each of the others asked as
//    `id IN (set)`. SQLite asks the full-text table once per row of the first
//    set, as `NOT EXISTS` and a `NEAR` per note did before it (35 s at a
//    million notes): it is here to say how much, and is not run past 300 000.
//
// The numbers are printed; the sets form is held to the design's ceiling on a
// run that asks for it (`NIMAN_PERF=1`) and to a backstop three times as wide
// otherwise.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 40))
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final int _scale =
    int.tryParse(Platform.environment['NIMAN_SCALE'] ?? '') ?? 200000;

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The ceiling of a query of a million notes, in milliseconds.
const double _ceiling = 1500;

/// A word as the two tables are asked it: its expression for the exact table
/// and for the stem table.
typedef _Word = ({String exact, String stem});

void main() {
  late Database db;

  setUpAll(() {
    db = sqlite3.openInMemory()
      ..execute(
        'CREATE VIRTUAL TABLE notes_fts USING fts5(title, aliases, headings, '
        "tags, body, content = '', contentless_delete = 1, "
        "tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4')",
      )
      ..execute(
        'CREATE VIRTUAL TABLE stems_fts USING fts5(title_stem, headings_stem, '
        "body_stem, content = '', contentless_delete = 1, "
        "tokenize = 'unicode61 remove_diacritics 2')",
      )
      ..execute(
        'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
        'WHERE i < $_scale) '
        'INSERT INTO notes_fts (rowid, title, aliases, headings, tags, body) '
        "SELECT i, 'Note ' || i, '', '', '', "
        "'alpha beta word' || (i % 1000) || "
        "CASE WHEN i % 5 < 3 THEN ' common context code' ELSE '' END || "
        "CASE WHEN i % 100 = 0 THEN ' zebra' ELSE '' END || "
        "CASE WHEN i % 2 = 0 THEN ' sun' ELSE ' moon' END || "
        "CASE WHEN i % 20000 = 0 THEN ' casa' ELSE '' END FROM g",
      )
      // `cas` in a fifth of the notes, `sun` and `moon` in a third.
      ..execute(
        'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
        'WHERE i < $_scale) '
        'INSERT INTO stems_fts (rowid, title_stem, headings_stem, body_stem) '
        "SELECT i, '', '', "
        "CASE WHEN i % 5 = 0 THEN 'cas ' ELSE '' END || "
        "CASE WHEN i % 3 = 0 THEN 'sun moon' ELSE '' END FROM g "
        'WHERE i % 5 = 0 OR i % 3 = 0',
      );
  });

  tearDownAll(() => db.close());

  const casa = (exact: '"casa" OR "cas"', stem: '"cas"');
  const zebra = (exact: '"zebra"', stem: '"zebra"');
  const context = (exact: '"context"', stem: '"context"');
  const sun = (exact: '"sun"', stem: '"sun"');
  const moon = (exact: '"moon"', stem: '"moon"');
  const queries = <String, List<_Word>>{
    'casa': [casa],
    'zebra casa': [zebra, casa],
    'context casa': [context, casa],
    'moon casa': [moon, casa],
    'sun moon': [sun, moon],
  };

  String union(_Word word) =>
      'SELECT rowid AS id FROM notes_fts '
      "WHERE notes_fts MATCH '${word.exact}' "
      'UNION SELECT rowid FROM stems_fts '
      "WHERE stems_fts MATCH '${word.stem}'";

  /// The sets form: the words intersected, the candidates scored.
  String sets(List<_Word> words) {
    final found = words
        .map((word) => 'SELECT id FROM (${union(word)})')
        .join(' INTERSECT ');
    final exact = words.map((w) => w.exact).join(' OR ');
    final stem = words.map((w) => w.stem).join(' OR ');
    const range =
        'rowid <= (SELECT max(id) FROM candidates) '
        'AND +rowid IN (SELECT id FROM candidates)';
    return 'WITH candidates AS MATERIALIZED ( '
        'SELECT id FROM ($found) WHERE id NOT IN (1, 2, 3) '
        'ORDER BY id LIMIT 20000), '
        'exact AS MATERIALIZED (SELECT rowid AS id, '
        'bm25(notes_fts, 10, 8, 4, 3, 1) AS s FROM notes_fts '
        "WHERE notes_fts MATCH '$exact' AND $range), "
        'stemmed AS MATERIALIZED (SELECT rowid AS id, '
        'bm25(stems_fts, 4, 1.5, 0.4) AS s FROM stems_fts '
        "WHERE stems_fts MATCH '$stem' AND $range) "
        'SELECT candidates.id, COALESCE(exact.s, 0) + COALESCE(stemmed.s, 0) '
        'AS score FROM candidates '
        'LEFT JOIN exact ON exact.id = candidates.id '
        'LEFT JOIN stemmed ON stemmed.id = candidates.id '
        'ORDER BY score LIMIT 400';
  }

  /// The chained form: the first set, the others as `id IN (set)`.
  String chained(List<_Word> words) {
    final first = 'SELECT id FROM (${union(words.first)}) WHERE 1';
    final rest = words.skip(1).map((w) => ' AND id IN (${union(w)})').join();
    return '$first$rest ORDER BY id LIMIT 20000';
  }

  int time(String sql) {
    final clock = Stopwatch()..start();
    db.select(sql);
    return clock.elapsedMilliseconds;
  }

  test('the words of a query, each in either table', () {
    final bar = (_referenceHost ? _ceiling : _ceiling * 3) * _scale / 1000000;
    final slow = <String>[];
    print('--- $_scale notes');
    for (final MapEntry(:key, :value) in queries.entries) {
      time(sets(value));
      final setsMs = time(sets(value));
      final chainedMs = _scale <= 300000 ? time(chained(value)) : null;
      print(
        '${key.padRight(14)} sets ${setsMs.toString().padLeft(5)} ms, '
        'chained IN ${chainedMs == null ? 'not run' : '$chainedMs ms'}',
      );
      // The ceiling is the million-note one; a smaller index is held to its
      // share, with a floor for the fixed cost of a statement.
      if (setsMs > bar.clamp(100, _ceiling * 3)) slow.add('$key: $setsMs ms');
    }
    expect(slow, isEmpty);
  });
}
