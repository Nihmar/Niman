// Expand selection and Shrink selection climb the note's structure (#1398).
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_expansion.dart';
import 'package:niman/src/markdown/edit/selection_ladder.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/sentence_range.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_styler.dart';

SelectionExpansion _expansion(SourceBuffer buffer) {
  final styler = SourceStyler(buffer);
  return SelectionExpansion(
    () => SelectionLadder(
      buffer,
      blockOf: styler.blockOf,
      spansOf: styler.spansOf,
    ),
    () => buffer.revision,
  );
}

/// What Expand selects from a caret at [marker]'s `|`, step after step, as
/// the text of each selection.
List<String> _climb(String text, String marker) {
  final at = marker.indexOf('|');
  final offset = text.indexOf(marker.replaceFirst('|', '')) + at;
  final buffer = SourceBuffer.fromText(text);
  final expansion = _expansion(buffer);
  final steps = <String>[];
  var selection = SelectionModel.at(offset);
  for (var i = 0; i < 30; i++) {
    final next = expansion.expand(selection);
    if (next == null) break;
    steps.add(text.substring(next.start, next.end));
    selection = next;
  }
  return steps;
}

const String _note = '''
# Title

Some **bold *nested* text** and a [link](http://x.y) here. Then more. Last!

- one
  - two *deep*
  - three
- four

> quote line
> more

```text
code line
```

| a | b |
| - | - |
| c d | e |

## Second

tail
''';

/// The note's paragraph, a line of three sentences.
const String _paragraph =
    'Some **bold *nested* text** and a [link](http://x.y) here. Then more. Last!';

void main() {
  test("inline: a word, the span's text, the span, the sentence, the line", () {
    final steps = _climb(_note, 'nest|ed');
    expect(steps.take(7).toList(), [
      'nested',
      '*nested*',
      'bold *nested* text',
      '**bold *nested* text**',
      'Some **bold *nested* text** and a [link](http://x.y) here.',
      _paragraph,
      _note.trimRight(),
    ]);
    expect(steps.last, _note, reason: 'and at last the whole note');
  });

  test('a link: the text, then the link, as one step each', () {
    final steps = _climb(_note, 'li|nk](');
    expect(steps.take(3).toList(), [
      'link',
      '[link](http://x.y)',
      'Some **bold *nested* text** and a [link](http://x.y) here.',
    ]);
  });

  test('a list item: the line, the item with its sub-items, the list', () {
    final steps = _climb(_note, 'tw|o *deep*');
    expect(
      steps.take(7).toList(),
      [
        'two',
        'two *deep*',
        '  - two *deep*',
        '- one\n  - two *deep*\n  - three',
        '- one\n  - two *deep*\n  - three\n- four',
        _note.trimRight(),
        _note,
      ].take(7).toList(),
    );
  });

  test('a quote: its line, the quote', () {
    final steps = _climb(_note, 'quo|te line');
    expect(steps.take(3).toList(), ['quote', 'quote line', '> quote line']);
    expect(steps[3], '> quote line\n> more');
  });

  test('a code block: the line, the content, the fences', () {
    final steps = _climb(_note, 'cod|e line');
    expect(steps.take(3).toList(), [
      'code',
      'code line',
      '```text\ncode line\n```',
    ]);
  });

  test('a table: the cell, the row, the table', () {
    final steps = _climb(_note, 'c| d');
    expect(steps.take(4).toList(), [
      'c',
      'c d',
      '| c d | e |',
      '| a | b |\n| - | - |\n| c d | e |',
    ]);
  });

  test('a heading: the title, the line, the section, the note', () {
    final steps = _climb(_note, 'Ti|tle');
    expect(steps.take(2).toList(), ['Title', '# Title']);
    expect(steps[2], _note.trimRight());
    expect(steps.last, _note);
  });

  test('a section inside a section climbs to the one around it', () {
    const text = '# One\n\nintro\n\n## Two\n\ntext\n\n## Three\n\nmore\n';
    final steps = _climb(text, 'te|xt');
    expect(steps, [
      'text',
      '## Two\n\ntext',
      '# One\n\nintro\n\n## Two\n\ntext\n\n## Three\n\nmore',
      text,
    ]);
  });

  test('a blank line goes to the section or the note', () {
    final steps = _climb('# A\n\ntext\n', 'A\n|\ntext');
    expect(steps.first, '# A\n\ntext');
  });

  test('a caret at the end of a word takes the word', () {
    expect(_climb('one two', 'one|').first, 'one');
    expect(_climb('one two', 'one |two').first, 'two');
  });

  test('a selection that crosses lines climbs from its blocks', () {
    final buffer = SourceBuffer.fromText('a b\nc d\n\ne f\n');
    final expansion = _expansion(buffer);
    final next = expansion.expand(const SelectionModel(anchor: 2, extent: 5));
    expect(next, const SelectionModel(anchor: 0, extent: 7));
  });

  test('Shrink walks the same steps back', () {
    final buffer = SourceBuffer.fromText(_note);
    final expansion = _expansion(buffer);
    final start = SelectionModel.at(_note.indexOf('nested') + 2);
    final up = <SelectionModel>[start];
    for (var i = 0; i < 4; i++) {
      up.add(expansion.expand(up.last)!);
    }
    for (var i = 3; i >= 0; i--) {
      expect(expansion.shrink(up[i + 1]), up[i]);
    }
    expect(expansion.shrink(up.first), isNull);
  });

  test('Shrink does nothing after any other move', () {
    final buffer = SourceBuffer.fromText(_note);
    final expansion = _expansion(buffer);
    final step = expansion.expand(const SelectionModel.at(10))!;
    expect(expansion.shrink(const SelectionModel.at(3)), isNull);
    expect(expansion.shrink(step), isNull, reason: 'the climb was dropped');
  });

  test('Shrink does nothing once the note has changed', () {
    final buffer = SourceBuffer.fromText('one two\n');
    final expansion = _expansion(buffer);
    final step = expansion.expand(const SelectionModel.at(1))!;
    buffer.replaceRange(0, 0, 'x');
    expect(expansion.shrink(step), isNull);
  });

  test("a note's whole selection has nowhere to go", () {
    final buffer = SourceBuffer.fromText('one two\n');
    final expansion = _expansion(buffer);
    expect(expansion.expand(SelectionModel.all(buffer.length)), isNull);
  });

  test('from any caret of any note, every step holds the one before', () {
    final random = math.Random(1398);
    const pieces = <String>[
      '# Head',
      '## Sub',
      'plain words. More words!',
      '**bold** and *it* `code`',
      '- item one',
      '  - nested [l](u)',
      '1. numbered',
      '> quoted line',
      '> > deeper',
      '```',
      'in fence',
      '| a | b |',
      '| - | - |',
      '',
      '',
      '    indented code',
    ];
    for (var round = 0; round < 40; round++) {
      final text = [
        for (var i = 0; i < 2 + random.nextInt(12); i++)
          pieces[random.nextInt(pieces.length)],
      ].join('\n');
      final buffer = SourceBuffer.fromText(text);
      final expansion = _expansion(buffer);
      for (var at = 0; at <= text.length; at += 3) {
        var selection = SelectionModel.at(at);
        final climbed = <SelectionModel>[selection];
        for (var step = 0; step < 40; step++) {
          final next = expansion.expand(selection);
          if (next == null) break;
          expect(next.start, lessThanOrEqualTo(selection.start));
          expect(next.end, greaterThanOrEqualTo(selection.end));
          expect(next, isNot(selection), reason: 'a step is more');
          selection = next;
          climbed.add(next);
        }
        expect(
          selection,
          SelectionModel(anchor: 0, extent: text.length),
          reason: 'from $at the climb ends at the note: $text',
        );
        for (var i = climbed.length - 1; i > 0; i--) {
          expect(expansion.shrink(climbed[i]), climbed[i - 1]);
        }
      }
    }
  });

  group('sentences', () {
    (int, int)? at(String text, int from, [int? to]) =>
        sentenceAround(text, from, to ?? from);

    test('end at a stop followed by a space or the end', () {
      const text = 'One. Two? Three! Four';
      expect(at(text, 1), (0, 4));
      expect(at(text, 6), (5, 9));
      expect(at(text, 12), (10, 16));
      expect(at(text, 18), (17, 21), reason: 'the last has no stop');
    });

    test('a run of stops, and closers after them, are one end', () {
      const text = 'Really?! He said "no." (Maybe...) Done';
      expect(at(text, 1), (0, 8));
      expect(at(text, 11), (9, 22));
      expect(at(text, 25), (23, 33));
    });

    test('a stop inside a number or a name is no end', () {
      const text = 'Pi is 3.14 in file.md today. Next';
      expect(at(text, 3), (0, 28));
    });

    test('a full stop of the CJK scripts ends one without a space', () {
      const text = '今日は晴れ。明日は雨。';
      expect(at(text, 1), (0, 6));
      expect(at(text, 8), (6, 11));
    });

    test('the marker of a line is not the sentence', () {
      const text = '- Item one. Item two.';
      expect(sentenceAround(text, 4, 4, bodyStart: 2), (2, 11));
    });

    test('a selection across two sentences is in neither', () {
      expect(at('One. Two.', 1, 7), isNull);
    });
  });
}
