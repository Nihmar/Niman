// Chinese, Japanese and Korean words in the word index (#1509): what
// `unicode61` does with them today, in SQLite itself, and what the bigram
// split makes of it.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:sqlite3/sqlite3.dart';

/// The table the library index holds its words in (`notes_fts`), as
/// `IndexDatabase` declares it, with one column.
const String _table =
    'CREATE VIRTUAL TABLE t USING fts5(body, '
    "tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4')";

Database _open(Map<int, String> docs, {required bool split}) {
  final db = sqlite3.openInMemory();
  addTearDown(db.close);
  db.execute(_table);
  final insert = db.prepare('INSERT INTO t (rowid, body) VALUES (?, ?)');
  for (final MapEntry(:key, :value) in docs.entries) {
    final text = split ? cjkIndexText(value) : value;
    insert.execute([key, text]);
  }
  insert.close();
  return db;
}

List<int> _find(Database db, String match) => [
  for (final row in db.select(
    'SELECT rowid FROM t WHERE t MATCH ? ORDER BY rowid',
    [match],
  ))
    row['rowid'] as int,
];

List<String> _terms(Database db) {
  db.execute("CREATE VIRTUAL TABLE v USING fts5vocab(t, 'row')");
  return [
    for (final row in db.select('SELECT term FROM v ORDER BY term'))
      row['term'] as String,
  ];
}

const Map<int, String> _docs = {
  1: '今日は天気がいいです',
  2: '明日の天気予報',
  3: '中文没有空格的句子也是一个词',
  4: 'Hello 世界, iPhone15手机 test',
  5: '한국어 문장입니다',
  6: '猫',
  7: '日本語のテキストと漢字',
  8: '𠮷野家で食べる',
};

void main() {
  group('today, in SQLite', () {
    test('a sentence without spaces is one token', () {
      final db = _open(_docs, split: false);
      final terms = _terms(db);
      expect(terms, contains('今日は天気がいいです'));
      expect(terms, contains('中文没有空格的句子也是一个词'));
      // The Korean sentence has spaces: one token a word, particles in it.
      expect(terms, containsAll(['한국어', '문장입니다']));
      expect(terms, isNot(contains('문장')));
    });

    test('a word inside a sentence is found only as its first characters', () {
      final db = _open(_docs, split: false);
      expect(_find(db, '"天気"'), isEmpty);
      expect(_find(db, '"天気"*'), isEmpty);
      expect(_find(db, '"今日は天気がいいです"'), [1]);
      expect(_find(db, '"今日は"*'), [1]);
      expect(_find(db, '"今日"*'), [1]);
      expect(_find(db, '"文章"*'), isEmpty);
      expect(_find(db, '"문장"*'), [5], reason: 'the start of a word, a prefix');
      expect(_find(db, '"장입"*'), isEmpty);
    });

    test('a one-character prefix works in SQLite, the app has its floor', () {
      // `canSearchQuery` stops a one-character word before it is run, for
      // the cost of a Latin one-letter prefix; SQLite itself answers it.
      final db = _open(_docs, split: false);
      expect(_find(db, '"今"*'), [1]);
    });
  });

  group('cut into bigrams', () {
    test('a run becomes overlapping bigrams, a lone character itself', () {
      expect(cjkIndexText('今日は天気').trim(), '今日 日は は天 天気 気');
      expect(cjkIndexText('猫').trim(), '猫');
      expect(cjkIndexText('abc'), 'abc');
      expect(cjkIndexText(''), '');
      expect(cjkIndexText('iPhone15手机'), 'iPhone15 手机 机 ');
      expect(cjkIndexText('a猫b').trim(), 'a 猫 b');
      expect(
        cjkIndexText('𠮷野家').trim(),
        '𠮷野 野家 家',
        reason: 'a character past the first plane is one character',
      );
    });

    test('a punctuation mark ends a run', () {
      final tokens = cjkIndexText('今日、天気。').split(RegExp(r'\s+'));
      expect(tokens.where((t) => t.isNotEmpty), [
        '今日',
        '日',
        '、',
        '天気',
        '気',
        '。',
      ]);
    });

    test(
      'a phrase cannot join the end of one run to the start of the next',
      () {
        // FTS5 counts token positions and ignores punctuation, as it does
        // between Latin words. The last character of a run is a token of its
        // own, so "天気" and "気予" in two runs are not adjacent: "天気予" is no
        // hit.
        final db = _open({1: '天気、気予'}, split: true);
        expect(_find(db, cjkMatch('天気予')!), isEmpty);
        expect(_find(db, cjkMatch('天気')!), [1]);
        expect(_find(db, cjkMatch('気予')!), [1]);
      },
    );

    test('a character is found at the end of a run too', () {
      // 中 starts no bigram of 日本中: it is the run's last token.
      final db = _open({1: '日本中', 2: '中国', 3: '日本'}, split: true);
      expect(_find(db, cjkMatch('中')!), [1, 2]);
      expect(_find(db, cjkMatch('本')!), [1, 3]);
      expect(_find(db, cjkMatch('本中')!), [1]);
    });

    test('words are found inside sentences', () {
      final db = _open(_docs, split: true);
      // Two characters: one bigram.
      expect(_find(db, cjkMatch('天気')!), [1, 2]);
      expect(_find(db, cjkMatch('手机')!), [4]);
      expect(_find(db, cjkMatch('文章')!), isEmpty);
      // More: a phrase of bigrams.
      expect(_find(db, cjkMatch('天気予報')!), [2]);
      expect(_find(db, cjkMatch('今日は天気')!), [1]);
      expect(_find(db, cjkMatch('日天')!), isEmpty);
      expect(_find(db, cjkMatch('没有空格')!), [3]);
      expect(_find(db, cjkMatch('食べる')!), [8]);
      expect(_find(db, cjkMatch('野家')!), [8]);
      // A single character: a prefix over the bigrams, and a lone one.
      expect(_find(db, cjkMatch('猫')!), [6]);
      expect(_find(db, cjkMatch('天')!), [1, 2]);
      expect(_find(db, cjkMatch('世')!), [4]);
      // Korean, a word inside a space-separated one.
      expect(_find(db, cjkMatch('문장')!), [5]);
      expect(_find(db, cjkMatch('장입니')!), [5]);
    });

    test('the Latin words of a mixed text are still words', () {
      final db = _open(_docs, split: true);
      expect(_find(db, '"hello"'), [4]);
      expect(_find(db, '"iphone15"'), [4]);
      expect(_find(db, '"test"'), [4]);
      expect(_terms(db), isNot(contains('iphone15手机')));
    });

    test('every substring, one character or more, is found', () {
      // Random runs over a small alphabet, so substrings repeat across
      // notes: each substring, a single character too, finds exactly the
      // notes that hold it.
      final random = Random(1509);
      const alphabet = '日本語天気今猫한국어文中';
      final chars = alphabet.runes.map(String.fromCharCode).toList();
      final docs = <int, String>{
        for (var i = 1; i <= 60; i++)
          i: [
            for (var k = 0; k < 4 + random.nextInt(14); k++)
              chars[random.nextInt(chars.length)],
          ].join(),
      };
      final db = _open(docs, split: true);
      final wrong = <String>[];
      for (final doc in docs.values.take(20)) {
        final runes = doc.runes.map(String.fromCharCode).toList();
        for (var from = 0; from < runes.length; from++) {
          for (var to = from + 1; to <= runes.length && to - from <= 5; to++) {
            final needle = runes.sublist(from, to).join();
            final want = [
              for (final MapEntry(:key, :value) in docs.entries)
                if (_holds(value, needle)) key,
            ];
            final got = _find(db, cjkMatch(needle)!);
            if ('$got' != '$want') wrong.add('$needle: $got, want $want');
          }
        }
      }
      expect(wrong, isEmpty);
    });
  });

  group('the query side', () {
    test('a word is cut into its CJK runs and what lies between', () {
      final pieces = cjkQueryRuns('iPhone手机壳abc猫');
      expect(
        pieces.map(
          (p) =>
              p is CjkRun ? 'cjk:${p.text}' : 'plain:${(p as PlainPiece).text}',
        ),
        ['plain:iPhone', 'cjk:手机壳', 'plain:abc', 'cjk:猫'],
      );
      expect(cjkQueryRuns('hello').single, isA<PlainPiece>());
      expect(cjkQueryRuns(''), isEmpty);
    });

    test('a run becomes a prefix, a bigram or a phrase by its length', () {
      expect(cjkMatch('天'), '"天"*');
      expect(cjkMatch('天気'), '"天気"');
      expect(cjkMatch('天気予'), '"天気 気予"');
      expect(cjkMatch('天気予報'), '"天気 気予 予報"');
      expect(cjkMatch('hello'), isNull);
      expect(cjkMatch('猫 犬'), '"猫"* "犬"*', reason: 'two runs, both asked');
      expect(hasCjk('abc'), isFalse);
      expect(hasCjk('abc猫'), isTrue);
    });
  });
}

/// Whether the note [text] holds [needle] as a stretch of characters.
bool _holds(String text, String needle) => text.contains(needle);
