// What the phase-2 index shapes cost in file size and in time (#1507,
// docs/design/search/index-v2.md): `notes_fts(title, body)` as it is today,
// split into five columns, with the stems in the same table or in a table of
// their own (no prefix index, `detail = full` or `column`), written for every
// word or only where the stem differs from the word, and a CJK text as one
// token a run against bigrams.
//
// The notes are synthetic, made here from the committed Snowball
// vocabulary and the most frequent Italian words (Zipf-like frequencies),
// and written to a temporary SQLite file with the tables as `IndexDatabase`
// declares its own
// (contentless, `unicode61 remove_diacritics 2`, `prefix = '2 3 4'`). The
// numbers are printed; the design reads them. A **backstop** only is
// asserted: the stem column must not more than double the five-column
// index, on any host.
//
// `NIMAN_PERF=1 flutter test test/perf/index_v2_size_test.dart` also holds the
// design's ceiling on the reference host: the stem column adds at most 70%
// to the file (59% measured) and writing the notes, stems made, at most
// five times what it is without them (2.6 to 3.8 measured, the stemming in
// the JIT being most of it).
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../support/stem_columns.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

const int _notes = 2000;
const int _wordsPerNote = 650;

class _Note {
  const new(this.title, this.aliases, this.headings, this.tags, this.body);

  final String title;
  final String aliases;
  final String headings;
  final String tags;
  final String body;
}

List<String> _vocabulary() =>
    File(p.join('test', 'fixtures', 'snowball', 'italian', 'voc.txt'))
        .readAsLinesSync()
        .where((w) => !w.contains("'"))
        .toList()
      ..shuffle(Random(1507));

/// The most frequent words of Italian prose, which are most of its tokens
/// (the first fifty are about two fifths of a text) and, mostly, their own
/// stem: the vocabulary alone would make every word an inflected form.
const List<String> _functionWords = [
  'di', 'e', 'il', 'la', 'che', 'in', 'un', 'a', 'per', 'è', 'non', 'una', //
  'le', 'si', 'con', 'i', 'da', 'del', 'come', 'più', 'ma', 'al', 'lo', //
  'se', 'su', 'anche', 'gli', 'o', 'nel', 'della', 'sono', 'ha', 'dei', //
  'alla', 'ci', 'questo', 'quando', 'tra', 'ne', 'dove', 'poi', 'mi', //
  'già', 'solo', 'tutto', 'ogni', 'molto', 'dopo', 'essere', 'fare', //
];

/// How many of the tokens of a text are drawn from [_functionWords].
const double _functionShare = 0.4;

String _words(Random random, List<String> words, int count) {
  final out = StringBuffer();
  for (var i = 0; i < count; i++) {
    final pool = random.nextDouble() < _functionShare ? _functionWords : words;
    final rank = exp(random.nextDouble() * log(pool.length)).floor() - 1;
    out
      ..write(pool[rank.clamp(0, pool.length - 1)])
      ..write(random.nextInt(14) == 0 ? '. ' : ' ');
  }
  return out.toString();
}

List<_Note> _makeNotes() {
  final words = _vocabulary();
  final random = Random(2026);
  return [
    for (var i = 0; i < _notes; i++)
      _Note(
        _words(random, words, 4),
        random.nextInt(4) == 0 ? _words(random, words, 2) : '',
        _words(random, words, 9),
        _words(random, words, 2),
        _words(random, words, _wordsPerNote),
      ),
  ];
}

String _create(String columns, {required bool prefix, String? detail}) =>
    'CREATE VIRTUAL TABLE t USING fts5($columns, '
    "content = '', contentless_delete = 1, "
    "tokenize = 'unicode61 remove_diacritics 2'"
    "${prefix ? ", prefix = '2 3 4'" : ''}"
    "${detail == null ? '' : ', detail = $detail'})";

/// The size of a database file in bytes, counted from its pages.
int _bytes(Database db) =>
    (db.select('PRAGMA page_count').single.values.first! as int) *
    (db.select('PRAGMA page_size').single.values.first! as int);

({int bytes, int millis, int terms}) _build(
  String columns,
  int columnCount,
  Iterable<List<String>> rows, {
  bool prefix = true,
  String? detail,
}) {
  final dir = Directory.systemTemp.createTempSync('niman_i1507_');
  final db = sqlite3.open(p.join(dir.path, 'index.db'));
  try {
    db.execute(_create(columns, prefix: prefix, detail: detail));
    final watch = Stopwatch()..start();
    final insert = db.prepare(
      'INSERT INTO t (rowid, $columns) VALUES (?, '
      '${List.filled(columnCount, '?').join(', ')})',
    );
    db.execute('BEGIN');
    var id = 1;
    for (final row in rows) {
      insert.execute([id++, ...row]);
    }
    db.execute('COMMIT');
    insert.close();
    watch.stop();
    db
      ..execute("INSERT INTO t (t) VALUES ('optimize')")
      ..execute("CREATE VIRTUAL TABLE v USING fts5vocab(t, 'row')");
    final terms = db.select('SELECT count(*) AS n FROM v').single['n'] as int;
    return (bytes: _bytes(db), millis: watch.elapsedMilliseconds, terms: terms);
  } finally {
    db.close();
    dir.deleteSync(recursive: true);
  }
}

String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

typedef _Built = ({int bytes, int millis, int terms});

String _row(String label, _Built exact, _Built? stems, int base) {
  final total = exact.bytes + (stems?.bytes ?? 0);
  final millis = exact.millis + (stems?.millis ?? 0);
  final growth = '+${((total / base - 1) * 100).round()}%';
  return '${label.padRight(46)} ${_mb(exact.bytes).padLeft(5)} '
      '${stems == null ? '    -' : _mb(stems.bytes).padLeft(5)} '
      '${_mb(total).padLeft(6)} MB  ${growth.padRight(6)} $millis ms';
}

void main() {
  test('the index shapes of phase 2, in size and time', () {
    final notes = _makeNotes();
    final text = notes.fold<int>(
      0,
      (n, e) => n + e.body.length + e.title.length,
    );
    final stemmer = StemLanguage.italian.createStemmer();
    const exactColumns = 'title, aliases, headings, tags, body';
    const stemColumns = 'title_stem, headings_stem, body_stem';

    final today = _build('title, body', 2, notes.map((n) => [n.title, n.body]));
    final exactRows = [
      for (final n in notes) [n.title, n.aliases, n.headings, n.tags, n.body],
    ];
    final five = _build(exactColumns, 5, exactRows);

    final stemWatch = Stopwatch()..start();
    final stems = [
      for (final n in notes)
        [
          stemText(n.title, stemmer),
          stemText(n.headings, stemmer),
          stemText(n.body, stemmer),
        ],
    ];
    stemWatch.stop();
    final differing = [
      for (final n in notes)
        [
          differingStems(n.title, stemmer),
          differingStems(n.headings, stemmer),
          differingStems(n.body, stemmer),
        ],
    ];
    final stemTokens = stems.fold<int>(
      0,
      (n, row) => n + row[2].split(' ').length,
    );
    final differingTokens = differing.fold<int>(
      0,
      (n, row) => n + row[2].split(' ').length,
    );

    List<List<String>> joined(List<List<String>> stemRows) => [
      for (var i = 0; i < notes.length; i++) [...exactRows[i], ...stemRows[i]],
    ];
    final allSame = _build('$exactColumns, $stemColumns', 8, joined(stems));
    final bodySame = _build('$exactColumns, body_stem', 6, [
      for (var i = 0; i < notes.length; i++) [...exactRows[i], stems[i][2]],
    ]);
    final diffSame = _build(
      '$exactColumns, $stemColumns',
      8,
      joined(differing),
    );
    _Built own(List<List<String>> rows, String? detail) =>
        _build(stemColumns, 3, rows, prefix: false, detail: detail);
    final allFull = own(stems, null);
    final allColumn = own(stems, 'column');
    final diffFull = own(differing, null);
    final diffColumn = own(differing, 'column');

    final base = five.bytes;
    print('--- ${notes.length} Italian notes, ${_mb(text)} MB of text');
    print(
      'today (title, body):  ${_mb(today.bytes)} MB, ${today.millis} ms, '
      '${today.terms} terms',
    );
    print(
      'five exact columns:   ${_mb(five.bytes)} MB, ${five.millis} ms, '
      '${five.terms} terms',
    );
    print(
      'stemming the three columns: ${stemWatch.elapsedMilliseconds} ms; '
      'body stems $stemTokens tokens, of them $differingTokens differ '
      'from their word (${(differingTokens * 100 / stemTokens).round()}%)',
    );
    print(
      'shape                                     exact  stems  total'
      '                  insert',
    );
    print(_row('five columns, no stems', five, null, base));
    print(_row('stems in notes_fts, body only', bodySame, null, base));
    print(_row('stems in notes_fts, all of them', allSame, null, base));
    print(_row('(a) differing stems in notes_fts', diffSame, null, base));
    print(_row('(b) own table, detail=full, all', five, allFull, base));
    print(_row('(b) own table, detail=column, all', five, allColumn, base));
    print(_row('(a)+(b) own table, detail=full', five, diffFull, base));
    print(_row('(a)+(b) own table, detail=column', five, diffColumn, base));

    final growthBody = bodySame.bytes / base - 1;
    final timeGrowth =
        (allSame.millis + stemWatch.elapsedMilliseconds) / five.millis - 1;
    print(
      'indexing time with stems in notes_fts (insert + stemming): '
      '+${(timeGrowth * 100).round()}%',
    );

    expect(allSame.bytes, lessThan(five.bytes * 2), reason: 'the backstop');
    expect(
      diffColumn.bytes + five.bytes,
      lessThan(allSame.bytes),
      reason: 'the cheapest shape is cheaper than the dearest',
    );
    if (_referenceHost) {
      expect(growthBody, lessThan(0.7));
      expect(timeGrowth, lessThan(4.0));
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('a CJK text as one token a run, and as bigrams', () {
    final random = Random(1509);
    // A lexicon of two- to four-character words over 3000 characters, drawn
    // with Zipf-like frequencies, written with no space between them.
    final alphabet = [
      for (var c = 0x4E00; c < 0x4E00 + 3000; c++) String.fromCharCode(c),
    ];
    String char() =>
        alphabet[exp(random.nextDouble() * log(alphabet.length)).floor() - 1];
    final lexicon = [
      for (var i = 0; i < 20000; i++)
        [for (var k = 0; k < 2 + random.nextInt(3); k++) char()].join(),
    ];
    String sentence() {
      final out = StringBuffer();
      final length = 8 + random.nextInt(20);
      for (var i = 0; i < length; i++) {
        final rank = exp(random.nextDouble() * log(lexicon.length)).floor() - 1;
        out.write(lexicon[rank.clamp(0, lexicon.length - 1)]);
      }
      return out.toString();
    }

    final notes = [
      for (var i = 0; i < 1000; i++)
        [for (var k = 0; k < 40; k++) '${sentence()}。'].join(),
    ];
    final chars = notes.fold<int>(0, (n, s) => n + s.runes.length);

    final raw = _build('body', 1, notes.map((n) => [n]));
    final watch = Stopwatch()..start();
    final cut = [for (final n in notes) cjkIndexText(n)];
    watch.stop();
    final bigrams = _build('body', 1, cut.map((n) => [n]));

    print('--- 1000 CJK notes, $chars characters');
    print(
      'one token a run: ${_mb(raw.bytes)} MB, ${raw.millis} ms, '
      '${raw.terms} terms',
    );
    print(
      'bigrams:         ${_mb(bigrams.bytes)} MB, ${bigrams.millis} ms, '
      '${bigrams.terms} terms',
    );
    print('cutting the notes into bigrams: ${watch.elapsedMilliseconds} ms');
    print(
      'bytes per character: raw ${(raw.bytes / chars).toStringAsFixed(2)}, '
      'bigrams ${(bigrams.bytes / chars).toStringAsFixed(2)}',
    );

    expect(bigrams.bytes, lessThan(raw.bytes * 6), reason: 'the backstop');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
