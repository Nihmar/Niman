// Enter, Backspace and paste as a book's text means them (#1535).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/paragraph_keys.dart';
import 'package:niman/src/markdown/source_buffer.dart';

void main() {
  group('Enter', () {
    test('ends a paragraph or a heading with a blank line', () {
      final buffer = SourceBuffer.fromText('One two.\n\n# Title\n');
      final plain = paragraphEnter(buffer, 3, 3, hard: false);
      expect(plain?.text, '\n\n');
      final heading = paragraphEnter(
        buffer,
        buffer.offsetOfLine(2) + 7,
        buffer.offsetOfLine(2) + 7,
        hard: false,
      );
      expect(heading?.text, '\n\n');
    });

    test('Shift+Enter is a hard break inside the paragraph', () {
      final buffer = SourceBuffer.fromText('One two.\n');
      expect(paragraphEnter(buffer, 3, 3, hard: true)?.text, '\\\n');
    });

    test('lists, quotes and empty lines are the editor\'s own', () {
      final buffer = SourceBuffer.fromText('- item\n> quote\n\n');
      expect(paragraphEnter(buffer, 3, 3, hard: false), isNull);
      expect(
        paragraphEnter(buffer, buffer.offsetOfLine(1) + 3, 0, hard: false),
        isNull,
      );
      expect(
        paragraphEnter(buffer, buffer.offsetOfLine(2), 0, hard: false),
        isNull,
      );
    });
  });

  group('Backspace', () {
    test('at the start of a paragraph joins it to the one before', () {
      final buffer = SourceBuffer.fromText('One.\n\nTwo.\n');
      final join = paragraphJoin(buffer, buffer.offsetOfLine(2));
      expect(join, (4, 6));
      buffer.delete(join!.$1, join.$2);
      expect(buffer.text, 'One.Two.\n');
    });

    test('elsewhere is the ordinary one', () {
      final buffer = SourceBuffer.fromText('One.\n\nTwo.\n- item\n');
      expect(paragraphJoin(buffer, buffer.offsetOfLine(2) + 1), isNull);
      expect(paragraphJoin(buffer, buffer.offsetOfLine(3)), isNull);
      expect(paragraphJoin(buffer, buffer.offsetOfLine(1)), isNull);
    });
  });

  group('paste', () {
    test('blank lines tell paragraphs apart, a single break is a space', () {
      expect(
        paragraphPaste('one\ntwo\n\nthree\nfour\n'),
        'one two\n\nthree four',
      );
      expect(paragraphPaste('one\r\ntwo'), 'one two');
    });

    test('a line, or a list, stays as it is', () {
      expect(paragraphPaste('one two'), 'one two');
      expect(paragraphPaste('- a\n- b'), '- a\n- b');
      expect(paragraphPaste('# T\n\ntext'), '# T\n\ntext');
    });
  });
}
