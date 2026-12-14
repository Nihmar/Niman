// The ranking of the phase-2 index when the stems live in a table of their
// own (docs/design/search/index-v2.md): `notes_fts` for the words as written,
// `stems_fts` for the stems that differ from their word, ranked by the sum of
// the two tables' weighted `bm25` in one statement, an exact hit before a
// stem one.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/stem_columns.dart';

const String _exactCols = 'title, aliases, headings, tags, body';
const String _exactFilter = '{title aliases headings tags body}';

/// A note: title, headings and body.
typedef _Doc = ({String title, String headings, String body});

final WordStemmer _italian = StemLanguage.italian.createStemmer();

/// The two tables over [docs], the stems being those that differ (`diff`) or
/// all of them, in one table of the exact columns' own (`same`).
Database _open(Map<int, _Doc> docs, {String detail = 'full'}) {
  final db = sqlite3.openInMemory();
  addTearDown(db.close);
  const tokenizer = "tokenize = 'unicode61 remove_diacritics 2'";
  db
    ..execute(
      'CREATE VIRTUAL TABLE notes_fts USING fts5($_exactCols, '
      "content = '', contentless_delete = 1, $tokenizer, prefix = '2 3 4')",
    )
    ..execute(
      'CREATE VIRTUAL TABLE stems_fts USING fts5( '
      'title_stem, headings_stem, body_stem, '
      "content = '', contentless_delete = 1, $tokenizer, detail = $detail)",
    );
  for (final MapEntry(:key, :value) in docs.entries) {
    db
      ..execute(
        'INSERT INTO notes_fts (rowid, title, aliases, headings, tags, body) '
        "VALUES (?, ?, '', ?, '', ?)",
        [key, value.title, value.headings, value.body],
      )
      ..execute(
        'INSERT INTO stems_fts (rowid, title_stem, headings_stem, body_stem) '
        'VALUES (?, ?, ?, ?)',
        [
          key,
          differingStems(value.title, _italian),
          differingStems(value.headings, _italian),
          differingStems(value.body, _italian),
        ],
      );
  }
  return db;
}

/// The notes a word finds, best first: the exact columns for the word and
/// its stem, the stem columns for the stem, scores summed. [strict] sorts the
/// notes with an exact hit before every other.
///
/// With [presence], the stem table's score is the weight of each column the
/// stem is in, not `bm25`, which SQLite computes as 0 for a table with
/// `detail = column` (it needs the positions).
List<int> _rank(
  Database db,
  String word, {
  required bool strict,
  bool presence = false,
}) {
  final stem = stemTerm(word, _italian);
  final stemScore = presence
      ? 'SELECT id, SUM(w) AS s FROM ('
            '  SELECT rowid AS id, -4.0 AS w FROM stems_fts '
            "    WHERE stems_fts MATCH '{title_stem} : \"$stem\"' "
            '  UNION ALL SELECT rowid, -1.5 FROM stems_fts '
            "    WHERE stems_fts MATCH '{headings_stem} : \"$stem\"' "
            '  UNION ALL SELECT rowid, -0.4 FROM stems_fts '
            "    WHERE stems_fts MATCH '{body_stem} : \"$stem\"') "
            'GROUP BY id'
      : 'SELECT rowid AS id, bm25(stems_fts, 4, 1.5, 0.4) AS s '
            'FROM stems_fts WHERE stems_fts MATCH ?2';
  final rows = db.select(
    'WITH e AS (SELECT rowid AS id, bm25(notes_fts, 10, 8, 4, 3, 1) AS s '
    '  FROM notes_fts WHERE notes_fts MATCH ?1), '
    'st AS ($stemScore), '
    'ids AS (SELECT id FROM e UNION SELECT id FROM st) '
    'SELECT ids.id AS id FROM ids '
    'LEFT JOIN e ON e.id = ids.id LEFT JOIN st ON st.id = ids.id '
    'ORDER BY ${strict ? '(e.id IS NULL), ' : ''}'
    'COALESCE(e.s, 0) + COALESCE(st.s, 0), ids.id',
    ['$_exactFilter : ("$word" OR "$stem")', if (!presence) '"$stem"'],
  );
  return [for (final row in rows) row['id'] as int];
}

void main() {
  // Notes of other things around them, so a word is rare enough for bm25 to
  // weigh it.
  final filler = <int, _Doc>{
    for (var i = 6; i <= 60; i++)
      i: (
        title: 'Nota $i',
        headings: 'Argomento $i',
        body: 'il tema numero $i della raccolta con le sue pagine',
      ),
  };
  final docs = <int, _Doc>{
    ...filler,
    1: (
      title: 'Allenamento',
      headings: 'Il piano',
      body: 'ogni mattina vado a correre nel parco con calma',
    ),
    2: (
      title: 'Diario',
      headings: 'Ieri',
      body: 'ieri correva lungo il fiume con calma',
    ),
    3: (
      title: 'Correre',
      headings: 'Consigli',
      body: 'consigli per principianti',
    ),
    4: (
      title: 'Correva veloce',
      headings: 'Una storia',
      body: 'una storia breve',
    ),
    5: (title: 'Ricette', headings: 'Il forno', body: 'la pasta al forno'),
  };

  test('an exact hit comes before a stem hit, in the same column', () {
    final db = _open(docs);
    final plain = _rank(db, 'correre', strict: false);
    expect(plain.toSet(), {1, 2, 3, 4});
    expect(plain.first, 3, reason: 'the exact word in the title');
    expect(plain.indexOf(1), lessThan(plain.indexOf(2)), reason: 'in the body');
    expect(
      plain.indexOf(3),
      lessThan(plain.indexOf(4)),
      reason: 'in the title',
    );
  });

  test(
    'the sum of the two scores keeps exact first, and strict makes sure',
    () {
      final db = _open(docs);
      // Here the weights are enough: the stem of a title (4) does not pass the
      // exact word of a body (1 and 0.4 with its own stem), bm25's length and
      // rarity terms being alike. Only the key of the strict form promises it
      // for any corpus, and it costs one more sort key in the same statement.
      expect(_rank(db, 'correre', strict: false), [3, 1, 4, 2]);
      expect(_rank(db, 'correre', strict: true), [3, 1, 4, 2]);
    },
  );

  test('detail = column has no bm25: the stems rank by their columns', () {
    final db = _open(docs, detail: 'column');
    // SQLite scores every row of such a table 0, so a sum of the two bm25
    // is the exact table's alone and the stem hits tie.
    final scores = db.select(
      'SELECT bm25(stems_fts, 4, 1.5, 0.4) AS s FROM stems_fts '
      "WHERE stems_fts MATCH '\"corr\"'",
    );
    expect(scores.map((r) => r['s']), everyElement(0));
    // The weight of each column the stem is in does the ordering instead.
    expect(_rank(db, 'correre', strict: true, presence: true), [3, 1, 4, 2]);
    expect(_rank(db, 'correre', strict: false, presence: true).first, 3);
  });

  test('the shape finds what the all-stems shape finds', () {
    // 400 notes of random words; for 80 words, every note the exact columns
    // or the full stem columns find is found by the exact columns asked for
    // the word, its stem and the differing stem columns.
    final random = Random(1507);
    const words = [
      'casa', 'case', 'correre', 'correva', 'corsa', 'cas', 'corr', 'gatto',
      'gatti', 'mangiare', 'mangio', 'mangiato', 'oggi', 'sempre', 'parco',
      'parchi', 'libro', 'libri', 'leggere', 'letto', 'strada', 'strade', //
      'città', 'citta', 'perché', 'più', 'bella', 'belle', 'bello', 'belli',
    ];
    final docs = <int, _Doc>{
      for (var i = 1; i <= 400; i++)
        i: (
          title: words[random.nextInt(words.length)],
          headings: words[random.nextInt(words.length)],
          body: [
            for (var k = 0; k < 12; k++) words[random.nextInt(words.length)],
          ].join(' '),
        ),
    };
    // The all-stems reference: the stems of every word, in a table of its own.
    final db = _open(docs)
      ..execute(
        'CREATE VIRTUAL TABLE all_stems USING fts5( '
        "title_stem, headings_stem, body_stem, content = '', "
        "contentless_delete = 1, tokenize = 'unicode61 remove_diacritics 2')",
      );
    for (final MapEntry(:key, :value) in docs.entries) {
      db.execute(
        'INSERT INTO all_stems (rowid, title_stem, headings_stem, body_stem) '
        'VALUES (?, ?, ?, ?)',
        [
          key,
          stemText(value.title, _italian),
          stemText(value.headings, _italian),
          stemText(value.body, _italian),
        ],
      );
    }
    List<int> ids(String sql, List<Object?> args) =>
        [for (final row in db.select(sql, args)) row['id'] as int]..sort();
    for (final word in words) {
      final stem = stemTerm(word, _italian);
      final reference = ids(
        'SELECT rowid AS id FROM notes_fts WHERE notes_fts MATCH ?1 '
        'UNION SELECT rowid FROM all_stems WHERE all_stems MATCH ?2',
        ['$_exactFilter : "$word"', '"$stem"'],
      );
      final shape = _rank(db, word, strict: false)..sort();
      expect(
        shape,
        containsAll(reference),
        reason: '$word (stem $stem): a note was lost',
      );
    }
  });
}
