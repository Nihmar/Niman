// Holds the Dart mirror of the `unicode61 remove_diacritics 2` tokenizer to
// SQLite's own: which characters make tokens, and the tokens of whole texts.
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';

/// Rowid of the code point [c] in the character table.
int _row(int c) => c + 1;

Future<IndexDatabase> _open() async {
  final db = IndexDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await db.customStatement(
    'CREATE VIRTUAL TABLE t USING fts5(x, '
    "tokenize = 'unicode61 remove_diacritics 2')",
  );
  await db.customStatement(
    "CREATE VIRTUAL TABLE v USING fts5vocab(t, 'instance')",
  );
  return db;
}

/// The tokens SQLite reads from each text, by the rowid it was inserted at.
Future<Map<int, List<String>>> _sqliteTokens(
  IndexDatabase db,
  Map<int, String> texts,
) async {
  await db.batch((batch) {
    for (final MapEntry(:key, :value) in texts.entries) {
      batch.customStatement('INSERT INTO t (rowid, x) VALUES (?, ?)', [
        key,
        value,
      ]);
    }
  });
  final out = <int, List<String>>{};
  for (final row
      in await db
          .customSelect('SELECT doc, term FROM v ORDER BY doc, offset')
          .get()) {
    out
        .putIfAbsent(row.read<int>('doc'), () => [])
        .add(row.read<String>('term'));
  }
  return out;
}

void main() {
  test('every code point is a token character as SQLite says', () async {
    final db = await _open();
    final texts = <int, String>{};
    for (var c = 0; c < 0x110000; c++) {
      if (c >= 0xD800 && c < 0xE000) continue;
      texts[_row(c)] = 'q${String.fromCharCode(c)}q';
    }
    final tokens = await _sqliteTokens(db, texts);

    final wrong = <String>[];
    final ranges = <int>[];
    int? start;
    for (var c = 0; c <= 0x110000; c++) {
      final skip = c >= 0xD800 && c < 0xE000;
      final text = c < 0x110000 && !skip
          ? tokensOf('q${String.fromCharCode(c)}q')
          : null;
      final theirs = skip || c == 0x110000 ? null : tokens[_row(c)];
      if (text != null && '${theirs ?? 'none'}' != '$text') {
        wrong.add('U+${c.toRadixString(16)}: $text, SQLite $theirs');
      }
      // A character that joins 'q' and 'q' in one token and is not a mark
      // dropped from it is a token character.
      final isToken = theirs != null && theirs.length == 1 && !_isMark(c);
      if (isToken && start == null) start = c;
      if (!isToken && start != null) {
        ranges
          ..add(start)
          ..add(c - 1);
        start = null;
      }
    }
    final dump = Platform.environment['NIMAN_UNICODE61_DUMP'];
    if (dump != null) {
      File(dump).writeAsStringSync(
        ranges.map((e) => '0x${e.toRadixString(16).toUpperCase()}').join(', '),
      );
    }

    expect(wrong, isEmpty);
    for (var c = 0; c < 0x110000; c++) {
      if (c >= 0xD800 && c < 0xE000) continue;
      final theirs = tokens[_row(c)];
      final joins = theirs != null && theirs.length == 1;
      if (!_isMark(c) && isTokenRune(c) != joins) {
        wrong.add('U+${c.toRadixString(16)}');
      }
    }
    expect(wrong, isEmpty, reason: 'the token characters');
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('texts split into the tokens SQLite reads', () async {
    final db = await _open();
    const texts = <String>[
      "Hello, World! It's 42 o'clock.",
      'Résumé of the café — naïve façade',
      'Resume\u0301 with a combining accent, and \u0301 alone',
      "l'amico dell'anno, all'inizio; d'accordo",
      r'snake_case-and-kebab.and/slash\and:colon',
      'Привет, мир! Ελληνικά ΣΟΦΟΣ σοφός',
      'العربية والعبرية שלום עולם',
      '日本語のテキスト、漢字とひらがなとカタカナ',
      '中文没有空格的句子也是一个词',
      '한국어 문장입니다 한글',
      'ไทยไม่มีช่องว่าง',
      'emoji 😀 and 🎉party🎉 text 👍🏽 here',
      'digits 3.14 1,000 2026-12-11 x2 2x ２０２６ ①②',
      'ÀÉÎÕÜ àéîõü ǅ ǆ Ǆ ß ﬁ ﬂ İ ı ŉ',
      'tab\tand\nnewline\r\nand\u00a0nbsp\u3000ideographic',
      'a\u0000b private \uE000use \uE001 and \u{F0000}x',
      '𝐁𝐨𝐥𝐝 𝔽𝕣𝕒𝕜𝕥𝕦𝕣 𐐀𐐨 deseret',
      '',
      '   ',
      '...---...',
    ];
    final rows = {for (var i = 0; i < texts.length; i++) i + 1: texts[i]};
    final theirs = await _sqliteTokens(db, rows);
    for (var i = 0; i < texts.length; i++) {
      expect(tokensOf(texts[i]), theirs[i + 1] ?? <String>[], reason: texts[i]);
    }
  });

  test('random mixes of every script give the same tokens', () async {
    final db = await _open();
    final random = Random(1507);
    const pool =
        'abcXYZ019 \t.,;:\'"-_!?()[]{}/\\\\|*#<>=+@é\u0301\u0308ÉßﬁÅÇĐŁ '
        'ΣσςΩωЖжЯя中文日本語ひらがなカタカナ한국어๑ไทยعربיש😀🎉\u200d\u00a0\u3000';
    final runes = pool.runes.toList();
    final rows = <int, String>{};
    for (var i = 1; i <= 3000; i++) {
      rows[i] = String.fromCharCodes([
        for (var k = 0; k < 40; k++) runes[random.nextInt(runes.length)],
      ]);
    }
    final theirs = await _sqliteTokens(db, rows);
    final wrong = <String>[];
    for (final MapEntry(:key, :value) in rows.entries) {
      final ours = tokensOf(value);
      if ('$ours' != '${theirs[key] ?? <String>[]}') {
        wrong.add('$value: $ours, SQLite ${theirs[key]}');
      }
    }
    expect(wrong, isEmpty);
  });
}

bool _isMark(int c) => const {
  0x300, 0x301, 0x302, 0x303, 0x304, 0x306, 0x307, 0x308, 0x309, 0x30A, //
  0x30B, 0x30C, 0x30F, 0x311, 0x31B, 0x323, 0x324, 0x325, 0x326, 0x327, //
  0x328, 0x32D, 0x32E, 0x330, 0x331,
}.contains(c);
