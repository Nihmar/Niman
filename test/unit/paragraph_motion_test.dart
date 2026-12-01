// Ctrl+Up and Ctrl+Down move by paragraph on Windows and Linux (#1398): the
// start of the paragraph the caret is in or, at its start, of the one before;
// the start of the next one.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

int _moved(String text, int at, CaretMotion motion) => moveCaret(
  SelectionModel.at(at),
  motion,
  buffer: SourceBuffer.fromText(text),
).extent;

/// The offsets a paragraph starts at: a line that is not blank, after a blank
/// one or the note's start. The obviously-correct slow way.
List<int> _starts(String text) {
  final starts = <int>[];
  var offset = 0;
  var previousBlank = true;
  for (final line in text.split('\n')) {
    final blank = line.trim().isEmpty;
    if (!blank && previousBlank) starts.add(offset);
    previousBlank = blank;
    offset += line.length + 1;
  }
  return starts;
}

void main() {
  const text = 'one\ntwo\n\nthree\n\n\n  four\n';

  test(
    'Ctrl+Up goes to the start of the paragraph, then to the one before',
    () {
      final three = text.indexOf('three');
      final four = text.indexOf('four') - 2;
      expect(
        _moved(text, text.indexOf('two') + 1, CaretMotion.paragraphBefore),
        0,
      );
      expect(_moved(text, three + 3, CaretMotion.paragraphBefore), three);
      expect(_moved(text, three, CaretMotion.paragraphBefore), 0);
      expect(_moved(text, four + 4, CaretMotion.paragraphBefore), four);
      expect(_moved(text, four, CaretMotion.paragraphBefore), three);
      expect(_moved(text, 0, CaretMotion.paragraphBefore), 0);
    },
  );

  test('from a blank line it goes to the paragraph above', () {
    final blank = text.indexOf('\n\nthree') + 1;
    expect(_moved(text, blank, CaretMotion.paragraphBefore), 0);
    final between = text.indexOf('\n\n\n') + 2;
    expect(
      _moved(text, between, CaretMotion.paragraphBefore),
      text.indexOf('three'),
    );
  });

  test('Ctrl+Down goes to the start of the next paragraph, then the end', () {
    final three = text.indexOf('three');
    final four = text.indexOf('four') - 2;
    expect(_moved(text, 1, CaretMotion.paragraphAfter), three);
    expect(
      _moved(text, text.indexOf('two'), CaretMotion.paragraphAfter),
      three,
    );
    expect(_moved(text, three, CaretMotion.paragraphAfter), four);
    expect(_moved(text, three + 2, CaretMotion.paragraphAfter), four);
    expect(_moved(text, four, CaretMotion.paragraphAfter), text.length);
    expect(_moved(text, text.length, CaretMotion.paragraphAfter), text.length);
    final blank = text.indexOf('\n\nthree') + 1;
    expect(_moved(text, blank, CaretMotion.paragraphAfter), three);
  });

  test('a note without a blank line is one paragraph', () {
    const one = 'a\nb\nc';
    expect(_moved(one, 4, CaretMotion.paragraphBefore), 0);
    expect(_moved(one, 2, CaretMotion.paragraphAfter), one.length);
  });

  test('Shift keeps the anchor', () {
    final selected = moveCaret(
      const SelectionModel.at(5),
      CaretMotion.paragraphAfter,
      buffer: SourceBuffer.fromText(text),
      extend: true,
    );
    expect(selected.anchor, 5);
    expect(selected.extent, text.indexOf('three'));
  });

  test('they agree with the paragraphs listed one by one', () {
    final random = math.Random(1398);
    const pieces = <String>['', '', ' ', 'word', 'two words', '  indented'];
    for (var round = 0; round < 60; round++) {
      final note = [
        for (var i = 0; i < 1 + random.nextInt(14); i++)
          pieces[random.nextInt(pieces.length)],
      ].join('\n');
      final starts = _starts(note);
      for (var at = 0; at <= note.length; at++) {
        final before = starts.where((start) => start < at);
        final after = starts.where((start) => start > at);
        expect(
          _moved(note, at, CaretMotion.paragraphBefore),
          before.isEmpty ? 0 : before.last,
          reason: 'up from $at in ${note.replaceAll('\n', r'\n')}',
        );
        expect(
          _moved(note, at, CaretMotion.paragraphAfter),
          after.isEmpty ? note.length : after.first,
          reason: 'down from $at in ${note.replaceAll('\n', r'\n')}',
        );
      }
    }
  });
}
