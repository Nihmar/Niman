// The characters a search piece may hold and still be looked up among the
// word index's terms are the tokenizer's own: held to SQLite's `unicode61`
// one character at a time, as `index_fold_test.dart` holds the fold.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/vocab/index_token_chars.dart';

void main() {
  test('a character is kept in a term only when SQLite keeps it', () async {
    final db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement(
      'CREATE VIRTUAL TABLE t USING fts5(x, '
      "tokenize = 'unicode61 remove_diacritics 2')",
    );
    await db.customStatement(
      "CREATE VIRTUAL TABLE v USING fts5vocab(t, 'instance')",
    );
    await db.batch((batch) {
      for (var c = 0x80; c < 0x20000; c++) {
        if (c >= 0xD800 && c < 0xE000) continue;
        batch.customStatement('INSERT INTO t (rowid, x) VALUES (?, ?)', [
          c,
          'q${String.fromCharCode(c)}q',
        ]);
      }
    });
    final terms = <int, int>{};
    for (final row in await db.customSelect('SELECT doc FROM v').get()) {
      terms.update(row.read<int>('doc'), (n) => n + 1, ifAbsent: () => 1);
    }

    // Where this says yes and SQLite says no, a piece would be looked up
    // for a word the index never holds: none is allowed. Where it says no
    // and SQLite yes the piece is read from the notes instead, which is
    // always right: SQLite's tables are older than Dart's and take what
    // they do not know — unassigned characters, newer symbols — for letters.
    final unsafe = <String>[];
    var careful = 0;
    for (var c = 0x80; c < 0x20000; c++) {
      if (c >= 0xD800 && c < 0xE000) continue;
      // One term: the character sits inside the word. Two: it ends it.
      final inside = terms[c] == 1;
      final ours = isIndexTokenChar(c);
      if (ours && !inside) unsafe.add('U+${c.toRadixString(16)}');
      if (!ours && inside) careful++;
    }
    expect(unsafe.join(' '), isEmpty);
    expect(careful, greaterThan(0), reason: 'unassigned ones are read');
  });

  test('ASCII letters and digits are token characters, the rest is not', () {
    for (var c = 0; c < 0x80; c++) {
      final alnum = RegExp('[0-9A-Za-z]').hasMatch(String.fromCharCode(c));
      expect(isIndexTokenChar(c), alnum, reason: 'U+${c.toRadixString(16)}');
    }
  });

  test('a word is made of token characters only', () {
    expect(isIndexWord('cafe'), isTrue);
    expect(isIndexWord('日本語'), isTrue);
    expect(isIndexWord('c++'), isFalse);
    expect(isIndexWord('a.b'), isFalse);
    expect(isIndexWord('a b'), isFalse);
    expect(isIndexWord(''), isFalse);
  });
}
