// Where the ranges the source view folds end (#1396), read off the note's
// blocks: against a slow walk over the lines on random notes, and with no
// line of the note read to find them.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/source_sections.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_styler.dart';

SourceSections _sectionsOf(SourceBuffer buffer, SourceStyler styler) =>
    SourceSections(
      buffer: () => buffer,
      blockOf: styler.blockOf,
      headingFrom: styler.headingFrom,
      headingBefore: styler.headingBefore,
    );

/// A note of headings, paragraphs, items nested to three levels, code blocks
/// and quotes, from [random].
String _randomNote(Random random, int pieces) {
  final out = <String>[];
  for (var i = 0; i < pieces; i++) {
    switch (random.nextInt(8)) {
      case 0 || 1:
        out.add('${'#' * (1 + random.nextInt(4))} heading $i');
      case 2:
        out.add('paragraph $i');
        if (random.nextBool()) out.add('more of it');
      case 3:
        for (var j = 0; j < 1 + random.nextInt(4); j++) {
          out.add('${'  ' * random.nextInt(3)}- item $i.$j');
        }
      case 4:
        out
          ..add('```')
          ..addAll(List.filled(random.nextInt(3), 'code'))
          ..add('```');
      case 5:
        out
          ..add('> quote $i')
          ..addAll(List.filled(random.nextInt(3), '> more'));
      case 6:
        out.add('');
      default:
        out.add('text $i');
    }
  }
  return out.join('\n');
}

void main() {
  group('on random notes', () {
    test('a heading ends at the next of its level or above', () {
      final random = Random(1396);
      for (var round = 0; round < 60; round++) {
        final text = _randomNote(random, 5 + random.nextInt(40));
        final buffer = SourceBuffer.fromText(text);
        final styler = SourceStyler(buffer);
        final sections = _sectionsOf(buffer, styler);
        final lines = text.split('\n');
        int? levelOf(int line) {
          final match = RegExp('^(#{1,6}) heading').firstMatch(lines[line]);
          return match?.group(1)!.length;
        }

        for (var line = 0; line < lines.length; line++) {
          final level = levelOf(line);
          if (level == null) continue;
          // The slow answer: every line after, the first heading of its level
          // or above.
          var expected = lines.length;
          for (var at = line + 1; at < lines.length; at++) {
            final other = levelOf(at);
            if (other != null && other <= level) {
              expected = at;
              break;
            }
          }
          expect(sections.endOf(line), expected, reason: '$line of\n$text');
          expect(sections.headingLevel(line), level);
        }
      }
    });

    test('canFold is exactly whether foldableEnd finds something', () {
      final random = Random(7);
      for (var round = 0; round < 80; round++) {
        final text = _randomNote(random, 5 + random.nextInt(40));
        final buffer = SourceBuffer.fromText(text);
        final sections = _sectionsOf(buffer, SourceStyler(buffer));
        for (var line = 0; line < buffer.lineCount; line++) {
          expect(
            sections.canFold(line),
            sections.foldableEnd(line) != null,
            reason: 'line $line of\n$text',
          );
        }
      }
    });

    test('the heading around a line is the innermost that can fold', () {
      final random = Random(11);
      for (var round = 0; round < 60; round++) {
        final text = _randomNote(random, 5 + random.nextInt(40));
        final buffer = SourceBuffer.fromText(text);
        final sections = _sectionsOf(buffer, SourceStyler(buffer));
        final lines = text.split('\n');
        for (var line = 0; line < lines.length; line++) {
          // The slow answer: each heading above, nearest first, that can fold
          // and holds the line.
          int? expected;
          for (var at = line; at >= 0 && expected == null; at--) {
            if (sections.headingLevel(at) == null) continue;
            final end = sections.foldableEnd(at);
            if (end != null && end > line) expected = at;
          }
          expect(
            sections.headingAround(line),
            expected,
            reason: 'line $line of\n$text',
          );
        }
      }
    });

    test('and none of it reads a line of the note', () {
      final random = Random(3);
      final text = _randomNote(random, 300);
      final buffer = SourceBuffer.fromText(text);
      final styler = SourceStyler(buffer);
      final sections = _sectionsOf(buffer, styler);
      expect(styler.settled, isTrue);
      final before = buffer.lineReads;
      for (var line = 0; line < buffer.lineCount; line++) {
        sections
          ..canFold(line)
          ..foldableEnd(line)
          ..headingAround(line);
      }
      expect(buffer.lineReads, before);
    });
  });

  group('the ranges', () {
    SourceSections of(String text) {
      final buffer = SourceBuffer.fromText(text);
      return _sectionsOf(buffer, SourceStyler(buffer));
    }

    test('a list item folds to the end of its sub-items', () {
      final sections = of('- a\n  - b\n  - c\n- d\n\npara');
      expect(sections.foldableEnd(0), 3);
      expect(sections.foldableEnd(1), isNull);
      expect(sections.foldableEnd(3), isNull);
    });

    test('and past a paragraph that continues it, less the blank lines', () {
      final sections = of('- a\n  - b\n\n  more of a\n\n\nafter');
      expect(sections.foldableEnd(0), 4);
    });

    test('a code block and a quote fold to their last line', () {
      final sections = of('```\ncode\n```\n\n> a\n> b');
      expect(sections.foldableEnd(0), 3);
      expect(sections.foldableEnd(4), 6);
      expect(of('```\n```').foldableEnd(0), isNotNull);
      expect(of('> alone').foldableEnd(0), isNull);
    });

    test('a heading wants two lines under it', () {
      expect(of('# a\none').foldableEnd(0), isNull);
      expect(of('# a\none\ntwo').foldableEnd(0), 3);
      expect(of('# a\none\n# b\ntwo').foldableEnd(0), isNull);
    });
  });
}
