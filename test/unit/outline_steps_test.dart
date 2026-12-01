// Go to heading and Go to line (#1395): the next and the previous heading of
// an outline, where the caret goes on a heading, and what a typed line or
// line:column means.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/markdown/source_buffer.dart';

OutlineEntry _h(int line, [int level = 1]) =>
    OutlineEntry(line: line, level: level, text: 'h$line');

void main() {
  group('the next and the previous heading', () {
    final entries = [_h(2), _h(5, 2), _h(9)];

    test(
      'the next is the first below the line, the previous the last above',
      () {
        expect(headingAfter(entries, 0)?.line, 2);
        expect(headingAfter(entries, 2)?.line, 5);
        expect(headingAfter(entries, 3)?.line, 5);
        expect(headingAfter(entries, 9), isNull);
        expect(headingBefore(entries, 100)?.line, 9);
        expect(headingBefore(entries, 9)?.line, 5);
        expect(headingBefore(entries, 6)?.line, 5);
        expect(headingBefore(entries, 2), isNull);
        expect(headingBefore(entries, 0), isNull);
      },
    );

    test('an empty outline has neither', () {
      expect(headingAfter(const [], 3), isNull);
      expect(headingBefore(const [], 3), isNull);
    });

    test('they agree with a walk over the list, on every line', () {
      for (var line = -1; line < 12; line++) {
        final after = entries.where((e) => e.line > line).firstOrNull;
        final before = entries.where((e) => e.line < line).lastOrNull;
        expect(headingAfter(entries, line), after, reason: 'after $line');
        expect(headingBefore(entries, line), before, reason: 'before $line');
      }
    });
  });

  group('where the caret goes on a heading', () {
    String at(String text, int line) {
      final buffer = SourceBuffer.fromText(text);
      final offset = headingTextOffset(buffer, line);
      return text.substring(offset, offset + 1);
    }

    test('past the hashes and the space after them', () {
      expect(at('# Title', 0), 'T');
      expect(at('intro\n### Deep one\nbody', 1), 'D');
      expect(at('##   Spaced', 0), 'S');
      expect(at('   ## Indented', 0), 'I');
    });

    test('at the end of a heading with no text', () {
      final buffer = SourceBuffer.fromText('a\n##\nb');
      expect(headingTextOffset(buffer, 1), 4);
    });
  });

  group('what is typed in Go to line', () {
    test('a line, or a line and a column', () {
      expect(parseLineTarget('12'), (line: 12, column: null));
      expect(parseLineTarget(' 12 '), (line: 12, column: null));
      expect(parseLineTarget('12:5'), (line: 12, column: 5));
      expect(parseLineTarget('12 : 5'), (line: 12, column: 5));
      expect(parseLineTarget('12:'), (line: 12, column: null));
      expect(parseLineTarget('0'), (line: 0, column: null));
    });

    test('nothing else', () {
      for (final input in ['', ' ', ':5', 'x', '1.5', '-3', '1:2:3', '12 34']) {
        expect(parseLineTarget(input), isNull, reason: '"$input"');
      }
    });

    test('a number too long for a line is the largest', () {
      final target = parseLineTarget('99999999999999999999999999')!;
      expect(target.line, greaterThan(1 << 30));
    });
  });

  group('where it lands', () {
    final buffer = SourceBuffer.fromText('one\ntwo words\n\nlast');

    test('on the line and the column, counted from 1', () {
      expect(lineTargetOffset(buffer, (line: 1, column: null)), 0);
      expect(lineTargetOffset(buffer, (line: 2, column: 5)), 4 + 4);
      expect(lineTargetOffset(buffer, (line: 4, column: 3)), 15 + 2);
    });

    test('clamped: the first line for a zero, the last past the end', () {
      expect(lineTargetOffset(buffer, (line: 0, column: 0)), 0);
      expect(lineTargetOffset(buffer, (line: 99, column: null)), 15);
      expect(lineTargetOffset(buffer, (line: 2, column: 99)), 4 + 9);
      expect(lineTargetOffset(buffer, (line: 3, column: 7)), 14);
      expect(lineTargetOffset(buffer, (line: 1 << 40, column: 1 << 40)), 19);
    });

    test('clampedLineTarget says where the number turns into', () {
      expect(clampedLineTarget(buffer, (line: 99, column: null)), (
        line: 4,
        column: null,
      ));
      expect(clampedLineTarget(buffer, (line: 2, column: 99)), (
        line: 2,
        column: 10,
      ));
      expect(clampedLineTarget(buffer, (line: 0, column: 0)), (
        line: 1,
        column: 1,
      ));
    });

    test('it agrees with a split of the text, on any note and any target', () {
      final random = Random(1395);
      for (var round = 0; round < 300; round++) {
        final lines = [
          for (var i = 0; i < 1 + random.nextInt(8); i++)
            'x' * random.nextInt(6),
        ];
        final text = lines.join('\n');
        final note = SourceBuffer.fromText(text);
        final line = random.nextInt(12);
        final column = random.nextBool() ? random.nextInt(9) : null;
        // The slow answer: clamp both by hand, then add up the lines before.
        final row = min(max(line, 1), lines.length) - 1;
        final col = min(max(column ?? 1, 1) - 1, lines[row].length);
        var expected = col;
        for (var i = 0; i < row; i++) {
          expected += lines[i].length + 1;
        }
        expect(
          lineTargetOffset(note, (line: line, column: column)),
          expected,
          reason: '$lines, $line:$column',
        );
      }
    });
  });
}
