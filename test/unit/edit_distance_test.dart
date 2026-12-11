// The edit distance of the "did you mean" suggestions: a swap of two
// neighbours is one edit, and a candidate past the bound is given up on.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/vocab/edit_distance.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

int _slow(String a, String b) {
  // The textbook table, no bound and no shortcut.
  final x = a.runes.toList();
  final y = b.runes.toList();
  final d = [
    for (var i = 0; i <= x.length; i++)
      [
        for (var j = 0; j <= y.length; j++)
          if (i == 0) j else if (j == 0) i else 0,
      ],
  ];
  for (var i = 1; i <= x.length; i++) {
    for (var j = 1; j <= y.length; j++) {
      var v = d[i - 1][j - 1] + (x[i - 1] == y[j - 1] ? 0 : 1);
      if (d[i - 1][j] + 1 < v) v = d[i - 1][j] + 1;
      if (d[i][j - 1] + 1 < v) v = d[i][j - 1] + 1;
      if (i > 1 && j > 1 && x[i - 1] == y[j - 2] && x[i - 2] == y[j - 1]) {
        if (d[i - 2][j - 2] + 1 < v) v = d[i - 2][j - 2] + 1;
      }
      d[i][j] = v;
    }
  }
  return d[x.length][y.length];
}

void main() {
  test('a swap, an insertion, a deletion and a substitution are one edit', () {
    expect(EditDistance('recieve').to('receive', 2), 1);
    expect(EditDistance('recive').to('receive', 2), 1);
    expect(EditDistance('receeive').to('receive', 2), 1);
    expect(EditDistance('receave').to('receive', 2), 1);
    expect(EditDistance('receive').to('receive', 2), 0);
    expect(EditDistance('').to('ab', 2), 2);
    expect(EditDistance('ab').to('', 2), 2);
  });

  test('a candidate farther than the bound answers bound + 1', () {
    expect(EditDistance('kitten').to('sitting', 2), 3);
    expect(EditDistance('kitten').to('sitting', 1), 2);
    expect(EditDistance('abc').to('abcdefg', 2), 3);
  });

  test('it counts code points, not UTF-16 units', () {
    expect(EditDistance('a\u{1F600}b').to('ab', 2), 1);
  });

  test('its length counts code points, as SQLite does', () {
    final db = sqlite.sqlite3.openInMemory();
    addTearDown(db.close);
    for (final word in [
      'abc',
      'a\u{1D41C}b',
      '\u{1D41A}\u{1D41B}\u{1D41C}\u{1D41D}',
      '日本語',
    ]) {
      final inSqlite =
          db.select('SELECT length(?) AS n', [word]).single['n'] as int;
      expect(EditDistance(word).length, inSqlite, reason: word);
    }
    expect(EditDistance('a\u{1D41C}b').length, 3);
    expect('a\u{1D41C}b'.length, 4, reason: 'UTF-16 units are not it');
  });

  test('it agrees with the textbook table, one word against many', () {
    const words = [
      'receive',
      'recieve',
      'relieve',
      'believe',
      'beleive',
      'ab',
      'ba',
      'abc',
      'acb',
      'bca',
      'cab',
      'hello',
      'hallo',
      'ehllo',
      'world',
      'wrold',
      'a',
      'aa',
      'aaa',
      'aab',
      'baa',
      'xyzzy',
      'zyxxy',
      'banana',
      'bananna',
    ];
    for (final a in words) {
      final measure = EditDistance(a);
      for (final b in words) {
        final exact = _slow(a, b);
        for (final max in [0, 1, 2, 3]) {
          final got = measure.to(b, max);
          expect(got, exact > max ? max + 1 : exact, reason: '$a -> $b ($max)');
        }
      }
    }
  });
}
