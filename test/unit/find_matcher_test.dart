// How the find bar reads a line for its query (#1394): literal and regular
// expression, by case or not, whole words, what matches nothing, and what is
// not a pattern.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';

/// The matches of [query] in [text] as `[start, end)` pairs.
List<(int, int)> _find(
  String query,
  String text, {
  FindOptions options = const FindOptions(),
  int from = 0,
  int? to,
}) {
  final starts = <int>[];
  final ends = <int>[];
  FindMatcher(
    query,
    options,
  ).matchLine(text, 0, starts, ends, limit: 1000000, from: from, to: to);
  return <(int, int)>[
    for (var i = 0; i < starts.length; i++) (starts[i], ends[i]),
  ];
}

List<String> _words(String query, String text, FindOptions options) => <String>[
  for (final (start, end) in _find(query, text, options: options))
    text.substring(start, end),
];

void main() {
  group('literal', () {
    test('ignores case unless asked, and finds no overlap', () {
      expect(_find('aa', 'aAaaa'), <(int, int)>[(0, 2), (2, 4)]);
      expect(
        _find('aa', 'aAaaa', options: const FindOptions(caseSensitive: true)),
        <(int, int)>[(2, 4)],
      );
    });

    test('is not a pattern: a regular expression syntax is text', () {
      expect(_find('a.c', 'abc a.c'), <(int, int)>[(4, 7)]);
      expect(_find('(', 'f(x)'), <(int, int)>[(1, 2)]);
    });

    test('offsets are the line is, shifted by where it starts', () {
      final starts = <int>[];
      final ends = <int>[];
      FindMatcher(
        'b',
        const FindOptions(),
      ).matchLine('abab', 100, starts, ends, limit: 10);
      expect(starts, <int>[101, 103]);
      expect(ends, <int>[102, 104]);
    });

    test('stops at the limit', () {
      final starts = <int>[];
      FindMatcher(
        'a',
        const FindOptions(),
      ).matchLine('aaaaa', 0, starts, <int>[], limit: 3);
      expect(starts.length, 3);
    });
  });

  group('regular expression', () {
    const regex = FindOptions(regex: true);

    test('is read by the pattern, with the case toggle', () {
      expect(_words(r'\d+', 'a 12 b 345', regex), <String>['12', '345']);
      expect(_words('[a-c]+', 'abc ABC', regex), <String>['abc', 'ABC']);
      expect(
        _words(
          '[a-c]+',
          'abc ABC',
          const FindOptions(regex: true, caseSensitive: true),
        ),
        <String>['abc'],
      );
    });

    test('reads a character outside the BMP as one (unicode)', () {
      expect(_words(r'^.$', '\u{1F600}', regex), <String>['\u{1F600}']);
      expect(_words(r'\p{L}+', 'città 12', regex), <String>['città']);
    });

    test('a match that matches nothing is a match, and the scan goes on', () {
      expect(_find('^', 'abc', options: regex), <(int, int)>[(0, 0)]);
      expect(_find(r'$', 'abc', options: regex), <(int, int)>[(3, 3)]);
      // `a*` matches nothing between the letters, and `aa` where there are.
      expect(_find('a*', 'baab', options: regex), <(int, int)>[
        (0, 0),
        (1, 3),
        (3, 3),
        (4, 4),
      ]);
    });

    test('a pattern with a look-behind sees the whole line', () {
      expect(_find('(?<=a)b', 'ab cb', options: regex), <(int, int)>[(1, 2)]);
    });

    test('an invalid pattern finds nothing and says why', () {
      for (final bad in <String>[
        '(',
        '[',
        'a{2,1}',
        r'\',
        '*a',
        '(?<n>a)(?<n>b)',
      ]) {
        final matcher = FindMatcher(bad, regex);
        expect(matcher.error, isNotNull, reason: bad);
        final starts = <int>[];
        matcher.matchLine('(a[b', 0, starts, <int>[], limit: 10);
        expect(starts, isEmpty, reason: bad);
      }
      expect(FindMatcher(r'\d+', regex).error, isNull);
    });
  });

  group('whole word', () {
    const words = FindOptions(wholeWord: true);

    test('is not a piece of a longer word', () {
      expect(
        _find('cat', 'cat concat cats cat_ (cat) cat.', options: words),
        <(int, int)>[(0, 3), (22, 25), (27, 30)],
      );
    });

    test('a letter with an accent, a digit and an underscore are word', () {
      expect(
        _find('cafe', 'cafe café café cafe1 cafe', options: words),
        <(int, int)>[(0, 4), (22, 26)],
      );
      expect(_find('un', 'un_due 1un un', options: words), <(int, int)>[
        (11, 13),
      ]);
    });

    test('the match itself may begin or end with what is not a word', () {
      expect(_find('(cat)', 'a(cat) (cat)', options: words), <(int, int)>[
        (1, 6),
        (7, 12),
      ]);
      expect(_find('-x', 'a-x -x', options: words), <(int, int)>[
        (1, 3),
        (4, 6),
      ]);
    });

    test('is by cluster: a combining mark after the match is part of it', () {
      expect(_find('e', 'é e', options: words), <(int, int)>[(3, 4)]);
      expect(_find('e', '́e e', options: words), <(int, int)>[
        (1, 2),
        (3, 4),
      ], reason: 'a mark on its own is not a word character');
    });

    test('combines with a regular expression', () {
      const both = FindOptions(regex: true, wholeWord: true);
      expect(_words(r'\w+', 'ab-cd', both), <String>['ab', 'cd']);
      expect(_words('c.t', 'cut concut cat', both), <String>['cut', 'cat']);
      expect(_words('[a-z]{2}', 'abc ab', both), <String>['ab']);
    });

    test('a match that matches nothing is not a word', () {
      expect(
        _find(
          'x*',
          'ab',
          options: const FindOptions(regex: true, wholeWord: true),
        ),
        isEmpty,
      );
    });

    test('agrees with the definition, over random lines (property)', () {
      final random = Random(1394);
      const alphabet = <String>['a', 'b', 'A', ' ', '_', '-', '1', 'é'];
      bool word(String c) =>
          c == '_' || RegExp(r'^[\p{L}\p{N}]$', unicode: true).hasMatch(c);
      for (var run = 0; run < 400; run++) {
        final text = List<String>.generate(
          1 + random.nextInt(24),
          (_) => alphabet[random.nextInt(alphabet.length)],
        ).join();
        final query = List<String>.generate(
          1 + random.nextInt(3),
          (_) => alphabet[random.nextInt(alphabet.length)],
        ).join();
        for (final caseSensitive in <bool>[false, true]) {
          final options = FindOptions(
            wholeWord: true,
            caseSensitive: caseSensitive,
          );
          // The definition: the occurrences left to right, none overlapping
          // the one before it, kept when no word character is next to the
          // match on the side the match itself is a word on.
          String fold(String s) => caseSensitive ? s : s.toLowerCase();
          final expected = <(int, int)>[];
          var next = 0;
          for (var at = 0; at + query.length <= text.length; at++) {
            if (at < next ||
                fold(text.substring(at, at + query.length)) != fold(query)) {
              continue;
            }
            final end = at + query.length;
            next = end;
            final leftOpen = at == 0 || !word(text[at - 1]) || !word(text[at]);
            final rightOpen =
                end == text.length || !word(text[end]) || !word(text[end - 1]);
            if (leftOpen && rightOpen) expected.add((at, end));
          }
          expect(
            _find(query, text, options: options),
            expected,
            reason: '"$query" in "$text" (case: $caseSensitive)',
          );
        }
      }
    });
  });

  group('held to a part of the line', () {
    test('a match has to lie inside it', () {
      expect(_find('ab', 'ab ab ab', from: 2, to: 6), <(int, int)>[(3, 5)]);
      expect(
        _find('ab', 'ab ab ab', from: 1, to: 4),
        isEmpty,
        reason: 'a match cut by an edge is not inside',
      );
    });

    test('a pattern still reads the line, so ^ is the line start', () {
      const regex = FindOptions(regex: true);
      expect(_find('^a', 'aa', options: regex, from: 1), isEmpty);
      expect(_find('^a', 'aa', options: regex, to: 1), <(int, int)>[(0, 1)]);
      expect(_find(r'$', 'aa', options: regex, from: 1), <(int, int)>[(2, 2)]);
    });
  });

  group('what a match is replaced with', () {
    test('a literal match is replaced with the replacement as it is', () {
      final matcher = FindMatcher('a', const FindOptions());
      expect(matcher.replacesAlike, isTrue);
      expect(matcher.replacementFor('a', 0, 1, r'$1 \n'), r'$1 \n');
    });

    test('a regular expression puts its groups in', () {
      final matcher = FindMatcher(
        r'(\w+)@(\w+)',
        const FindOptions(regex: true),
      );
      expect(matcher.replacesAlike, isFalse);
      expect(
        matcher.replacementFor('x ab@cd y', 2, 7, r'$2 at $1'),
        'cd at ab',
      );
    });

    test('the groups are read in the whole line: ^ and look-behinds hold', () {
      final matcher = FindMatcher(
        r'(?<=-)(\d)',
        const FindOptions(regex: true),
      );
      expect(matcher.replacementFor('-5', 1, 2, r'<$1>'), '<5>');
    });

    test('the case of the match is carried over when asked', () {
      final matcher = FindMatcher(
        'word',
        const FindOptions(preserveCase: true),
      );
      expect(matcher.replacementFor('Word', 0, 4, 'thing'), 'Thing');
      expect(matcher.replacementFor('WORD', 0, 4, 'thing'), 'THING');
      expect(matcher.replacementFor('word', 0, 4, 'Thing'), 'thing');
    });

    test('the groups first, then the case', () {
      final matcher = FindMatcher(
        r'(\w+) (\w+)',
        const FindOptions(regex: true, preserveCase: true),
      );
      expect(matcher.replacementFor('AB CD', 0, 5, r'$2 $1'), 'CD AB');
    });
  });
}
