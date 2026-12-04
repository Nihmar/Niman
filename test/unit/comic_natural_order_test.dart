// The order a comic's pages are read in: the way a person sorts file names.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_files.dart';
import 'package:niman/src/comic/natural_order.dart';

List<String> _sorted(List<String> names) => [...names]..sort(compareNatural);

void main() {
  group('natural order', () {
    test('a run of digits is compared as a number', () {
      expect(_sorted(['p10', 'p9', 'p2', 'p1', 'p100']), [
        'p1',
        'p2',
        'p9',
        'p10',
        'p100',
      ]);
    });

    test('case does not matter', () {
      expect(_sorted(['b.png', 'A.png', 'a2.png', 'B2.png']), [
        'A.png',
        'a2.png',
        'b.png',
        'B2.png',
      ]);
    });

    test('the whole path is compared, folders first by their names', () {
      expect(
        _sorted(['ch10/p1.png', 'ch2/p10.png', 'ch2/p2.png', 'ch1/p1.png']),
        ['ch1/p1.png', 'ch2/p2.png', 'ch2/p10.png', 'ch10/p1.png'],
      );
    });

    test('a number with leading zeros equals the one without, then goes '
        'after it', () {
      expect(_sorted(['p02', 'p1', 'p01', 'p2']), ['p1', 'p01', 'p2', 'p02']);
      expect(compareNatural('p001', 'p1'), greaterThan(0));
      expect(compareNatural('p1', 'p001'), lessThan(0));
    });

    test('a number past any integer is compared by its digits', () {
      const big = '99999999999999999999999999';
      expect(compareNatural('p$big', 'p1$big'), lessThan(0));
      expect(compareNatural('p1$big', 'p$big'), greaterThan(0));
    });

    test('a prefix comes first', () {
      expect(compareNatural('page', 'page1'), lessThan(0));
      expect(compareNatural('page1', 'page'), greaterThan(0));
      expect(compareNatural('page', 'page'), 0);
    });

    test('names that differ in case alone have one order', () {
      final a = compareNatural('Page1', 'page1');
      expect(a, isNot(0));
      expect(compareNatural('page1', 'Page1'), -a.sign * a.abs());
    });

    test('digits and letters: a digit before a letter, as in the code '
        'units', () {
      expect(compareNatural('1a', 'a1'), lessThan(0));
    });
  });

  group('comic files', () {
    test('the four archive extensions, in any case', () {
      for (final name in ['a.cbz', 'a.CBR', 'dir/a.Cb7', r'C:\x\a.cbt']) {
        expect(isComicFile(name), isTrue, reason: name);
      }
    });

    test('nothing else', () {
      for (final name in ['a.zip', 'a.pdf', 'a.epub', 'cbz', 'a.cbz.txt']) {
        expect(isComicFile(name), isFalse, reason: name);
      }
    });
  });
}
