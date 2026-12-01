// The bracket next to the caret and its pair (#1405): the search is checked
// against a stack that pairs every bracket of the text, over random texts, and
// then the bounds that keep it cheap on a huge note: its reach, the block it
// stays in, and the code it leaves out of a prose bracket's pair.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/bracket_match.dart';
import 'package:niman/src/markdown/source_buffer.dart';

const String _openers = '([{';
const String _closers = ')]}';

/// The pair of the bracket at [at], by pairing every bracket of its kind left
/// to right with a stack: an opener waits for the closer that pops it.
int? _paired(String text, int at) {
  final kind = _openers.contains(text[at])
      ? _openers.indexOf(text[at])
      : _closers.indexOf(text[at]);
  final partners = <int, int>{};
  final stack = <int>[];
  for (var i = 0; i < text.length; i++) {
    if (text[i] == _openers[kind]) {
      stack.add(i);
    } else if (text[i] == _closers[kind] && stack.isNotEmpty) {
      final open = stack.removeLast();
      partners[open] = i;
      partners[i] = open;
    }
  }
  return partners[at];
}

/// What the caret at [caret] boxes, by looking at the characters around it.
BracketMatch? _expected(String text, int caret) {
  for (final at in <int>[caret - 1, caret]) {
    if (at < 0 || at >= text.length) continue;
    if (!'([{)]}'.contains(text[at])) continue;
    return (at: at, partner: _paired(text, at));
  }
  return null;
}

void main() {
  group('the pair of a bracket', () {
    test('is what a stack pairs, over random texts', () {
      final random = math.Random(1405);
      const alphabet = '([{)]}ab \n';
      for (var round = 0; round < 400; round++) {
        final length = random.nextInt(40);
        final text = String.fromCharCodes([
          for (var i = 0; i < length; i++)
            alphabet.codeUnitAt(random.nextInt(alphabet.length)),
        ]);
        final buffer = SourceBuffer.fromText(text);
        for (var caret = 0; caret <= text.length; caret++) {
          expect(
            matchBracket(buffer, caret),
            _expected(text, caret),
            reason: '"${text.replaceAll('\n', r'\n')}" caret $caret',
          );
        }
      }
    });

    test('counts nesting per kind', () {
      final buffer = SourceBuffer.fromText('a([{x}])b');
      // The caret after the `(`: its closer is the `)`, the others between
      // them are not looked at.
      expect(matchBracket(buffer, 2), (at: 1, partner: 7));
      expect(matchBracket(buffer, 8), (at: 7, partner: 1));
      expect(matchBracket(buffer, 3), (at: 2, partner: 6));
    });

    test('prefers the bracket before the caret, then the one after it', () {
      final buffer = SourceBuffer.fromText('()(');
      expect(matchBracket(buffer, 1)?.at, 0);
      expect(matchBracket(buffer, 2)?.at, 1);
      expect(matchBracket(buffer, 0)?.at, 0);
      expect(matchBracket(SourceBuffer.fromText('ab'), 1), isNull);
    });

    test('is a bracket alone when nothing balances it', () {
      final buffer = SourceBuffer.fromText('(a))');
      expect(matchBracket(buffer, 4), (at: 3, partner: null));
      expect(matchBracket(buffer, 1), (at: 0, partner: 2));
    });
  });

  group('the bounds', () {
    test('the search stops at its reach', () {
      final far = '(${'x' * (bracketReach - 1)})';
      expect(
        matchBracket(SourceBuffer.fromText(far), 1)?.partner,
        far.length - 1,
      );
      final past = '(${'x' * bracketReach})';
      final buffer = SourceBuffer.fromText(past);
      expect(matchBracket(buffer, 1), (at: 0, partner: null));
      expect(matchBracket(buffer, past.length)?.partner, isNull);
    });

    test('the search stays between the bounds it is given', () {
      final buffer = SourceBuffer.fromText('(a\n\nb)');
      expect(matchBracket(buffer, 1)?.partner, 5);
      expect(matchBracket(buffer, 1, upper: 3)?.partner, isNull);
      expect(matchBracket(buffer, 6, lower: 4)?.partner, isNull);
      expect(matchBracket(buffer, 1, lower: 1), isNull);
    });

    test('a bracket in prose leaves out the ones in code', () {
      // `(` `)` in a code span stand between the two of the prose.
      const text = '(a `)` b)';
      bool inCode(int offset) => offset == 4;
      final buffer = SourceBuffer.fromText(text);
      expect(matchBracket(buffer, 1, inCode: inCode)?.partner, 8);
      expect(matchBracket(buffer, 1)?.partner, 4);
    });

    test('a bracket in code pairs with everything of its window', () {
      const text = '`(` )';
      bool inCode(int offset) => offset < 3;
      final buffer = SourceBuffer.fromText(text);
      expect(matchBracket(buffer, 2, inCode: inCode)?.partner, 4);
    });
  });
}
