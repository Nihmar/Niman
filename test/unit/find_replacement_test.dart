// What a find bar writes in place of a match (#1394): the groups of a regular
// expression put into the replacement, and the case the match had carried
// over to it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/find_replacement.dart';

String _expand(String pattern, String text, String template) {
  final match = RegExp(pattern, unicode: true).firstMatch(text)!;
  return expandReplacement(template, match);
}

void main() {
  group('the groups of the match in the replacement', () {
    test(r'$1 and $2 are the first and second group', () {
      expect(_expand(r'(\w+) (\w+)', 'one two', r'$2 $1'), 'two one');
    });

    test(r'$0 and $& are the whole match', () {
      expect(_expand('a+', 'baaa', r'[$0] [$&]'), '[aaa] [aaa]');
    });

    test(r'$$ is a dollar sign, and what follows is not a group', () {
      expect(_expand('(a)', 'a', r'$$1'), r'$1');
      expect(_expand('(a)', 'a', r'$$$1'), r'$a');
    });

    test(r'$<name> is a named group', () {
      expect(
        _expand(
          r'(?<year>\d{4})-(?<month>\d\d)',
          '2026-12',
          r'$<month>/$<year>',
        ),
        '12/2026',
      );
    });

    test('a group that took no part in the match is empty', () {
      expect(_expand('(a)|(b)', 'b', r'[$1][$2]'), '[][b]');
      expect(_expand('(?<x>a)|(?<y>b)', 'b', r'[$<x>][$<y>]'), '[][b]');
    });

    test('a number takes two digits when the pattern has so many groups', () {
      final ten = List<String>.generate(
        10,
        (i) => '(${i == 9 ? 'j' : 'x'})',
      ).join();
      expect(_expand(ten, 'xxxxxxxxxj', r'$10'), 'j');
      expect(_expand(ten, 'xxxxxxxxxj', r'$11'), 'x1');
      expect(_expand('(a)', 'a', r'$12'), 'a2');
    });

    test('a dollar that names nothing stays as written', () {
      expect(_expand('(a)', 'a', r'$x'), r'$x');
      expect(_expand('(a)', 'a', r'$2'), r'$2');
      expect(_expand('(a)', 'a', r'$<nope>'), r'$<nope>');
      expect(_expand('(a)', 'a', r'$<unclosed'), r'$<unclosed');
      expect(_expand('(a)', 'a', r'cost $'), r'cost $');
    });

    test('a template without a dollar is the template', () {
      expect(_expand('(a)', 'a', 'plain'), 'plain');
    });
  });

  group('the case of the match carried over', () {
    test('all capitals, all lower case, a capital first letter', () {
      expect(preserveCaseOf('WORD', 'replacement'), 'REPLACEMENT');
      expect(preserveCaseOf('word', 'Replacement'), 'replacement');
      expect(preserveCaseOf('Word', 'replacement'), 'Replacement');
    });

    test('what follows the capital first letter is left as written', () {
      expect(preserveCaseOf('Word', 'replaceMe'), 'ReplaceMe');
    });

    test('a mixed match leaves the replacement as it is', () {
      expect(preserveCaseOf('wORD', 'Replacement'), 'Replacement');
      expect(preserveCaseOf('WoRd', 'replacement'), 'replacement');
    });

    test('a match with no letter that has a case leaves it as it is', () {
      expect(preserveCaseOf('1234', 'Replacement'), 'Replacement');
      expect(preserveCaseOf('', 'Replacement'), 'Replacement');
    });

    test('a lone capital is a capital first letter, not all capitals', () {
      expect(preserveCaseOf('A', 'the'), 'The');
      expect(preserveCaseOf('a', 'THE'), 'the');
    });

    test('digits and marks do not count, accents do', () {
      expect(preserveCaseOf('GATTO-2', 'cane'), 'CANE');
      expect(preserveCaseOf('Città', 'paese'), 'Paese');
      expect(preserveCaseOf('ÈCCO', 'ecco'), 'ECCO');
    });

    test('an empty replacement stays empty', () {
      expect(preserveCaseOf('WORD', ''), '');
    });
  });

  group('the options kept on the device', () {
    test('what is written is read back', () {
      for (var bits = 0; bits < 16; bits++) {
        final options = FindOptions(
          caseSensitive: bits & 1 != 0,
          regex: bits & 2 != 0,
          wholeWord: bits & 4 != 0,
          preserveCase: bits & 8 != 0,
        );
        expect(FindOptions.parse(options.encode()), options);
      }
    });

    test('none on is an empty string, and an empty string is none on', () {
      expect(const FindOptions().encode(), '');
      expect(FindOptions.parse(''), const FindOptions());
    });

    test('an id this build does not know is left out', () {
      expect(
        FindOptions.parse('regex, future ,word'),
        const FindOptions(regex: true, wholeWord: true),
      );
    });
  });
}
