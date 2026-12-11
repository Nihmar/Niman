// The excerpt reader under the search results: folding, word starts, and a
// match cut out of a note read a slice at a time.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:path/path.dart' as p;

void main() {
  test('the scan folds a letter as the index folds it, one unit for one', () {
    // Every code unit of the first plane: wherever the index's fold of it is
    // one unit, the scan's is the same one. The rest keep themselves,
    // lowercased: the combining accents the index drops (25 of them), whose
    // removal would move every offset after them.
    var agreed = 0;
    var kept = 0;
    for (var unit = 0; unit < 0x10000; unit++) {
      if (unit >= 0xD800 && unit < 0xE000) continue;
      final letter = String.fromCharCode(unit);
      final index = foldForIndex(letter);
      final scan = foldForSearch(letter);
      expect(scan.length, 1, reason: 'U+${unit.toRadixString(16)}');
      if (index.length == 1) {
        expect(scan, index, reason: 'U+${unit.toRadixString(16)}');
        agreed++;
      } else {
        expect(scan, letter.toLowerCase(), reason: 'dropped: $unit');
        kept++;
      }
    }
    expect(agreed, greaterThan(60000));
    expect(kept, 25, reason: 'the index drops 25 combining accents');
  });

  test('Vietnamese folds as the index folds it, offsets kept', () {
    expect(foldForSearch('Tiếng Việt, ư ơ'), 'tieng viet, u o');
    expect(foldForSearch('Tiếng Việt').length, 'Tiếng Việt'.length);
  });

  test('the folding table has one letter per character it covers', () {
    expect(
      foldForSearch('ÀÉÎÕÜÇÑ àéîõüçñÿ ĄČĐĘĞĦĪĴĶŁŃŐŘŠŤŰŴŶŽ ſ'),
      'aeioucn aeioucny acđegħijkłnorstuwyz s',
    );
    // Letters of their own keep themselves, lowercased, one for one: the ones
    // SQLite keeps (Ø, Đ, Ł, Ħ…) as well as the ligatures.
    expect(foldForSearch('ÆŒßØ'), 'æœßø');
  });

  test('a word finder matches the start of a word only', () {
    final find = wordFinder(['ano']);
    expect(find(foldForSearch('piano, anothers')), (start: 7, end: 15));
    expect(find(foldForSearch('piano')), isNull);
  });

  test('a contains finder matches anywhere', () {
    final find = containsFinder('ANO');
    expect(find(foldForSearch('piano')), (start: 2, end: 5));
  });

  test('a note is read no further than its first match', () async {
    final dir = Directory.systemTemp.createTempSync('niman_excerpt_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'n.md'))
      ..writeAsStringSync('first line\n${'filler ' * 100000}');
    var asked = 0;
    ExcerptMatch? counting(String folded) {
      asked++;
      return containsFinder('first')(folded);
    }

    expect(
      await excerptInFile(file.path, counting),
      '<mark>first</mark> line filler filler filler filler filler…',
    );
    expect(asked, 1, reason: 'the first slice answered');
  });

  test('a note without the match answers null', () async {
    final dir = Directory.systemTemp.createTempSync('niman_excerpt_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'n.md'))..writeAsStringSync('nothing');
    expect(await excerptInFile(file.path, containsFinder('zzz')), isNull);
    expect(
      await excerptInFile(p.join(dir.path, 'gone.md'), containsFinder('a')),
      isNull,
    );
  });
}
