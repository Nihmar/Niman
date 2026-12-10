// The number a saved diagram's file is named by: its place among the
// diagrams the read view draws (#1434), not among the lines a pattern takes
// for fences.

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/diagram_fences.dart';
import 'package:niman/src/markdown/source_buffer.dart';

int? _numberAt(String note, int line) =>
    mermaidNumberAt(SourceBuffer.fromText(note), line);

void main() {
  group('mermaidNumberAt', () {
    const note =
        'Intro\n'
        '```mermaid\nflowchart TD\n  A --> B\n```\n'
        '````markdown\n```mermaid\npie\n  "A" : 1\n```\n````\n'
        '> ```mermaid\n> pie\n>   "B" : 2\n> ```\n'
        '~~~Mermaid\nsequenceDiagram\n  A->>B: hi\n~~~\n';

    test('counts the diagrams before it, itself included', () {
      expect(_numberAt(note, 1), 1);
      // The one in a quote is drawn too, and counted.
      expect(_numberAt(note, 11), 2);
      expect(_numberAt(note, 15), 3);
    });

    test('a fence inside a longer one is text, not a diagram', () {
      expect(_numberAt(note, 6), isNull);
    });

    test('a line no diagram opens on has no number', () {
      expect(_numberAt(note, 0), isNull);
      expect(_numberAt(note, 2), isNull);
      expect(_numberAt(note, 99), isNull);
      expect(_numberAt(note, -1), isNull);
    });

    test(
      'a fence in an indented code block is code: later ones keep count',
      () {
        const text =
            '    ```mermaid\n'
            '    flowchart LR\n'
            '\n'
            '```mermaid\n'
            'flowchart LR\n'
            '  A --> B\n'
            '```\n'
            '\n'
            '```mermaid\n'
            'pie\n'
            '  "A" : 1\n'
            '```\n';
        expect(_numberAt(text, 0), isNull);
        expect(_numberAt(text, 3), 1);
        expect(_numberAt(text, 8), 2);
      },
    );

    test('an empty fence is drawn as code: it takes no number', () {
      const text =
          '```mermaid\n'
          '```\n'
          '\n'
          '```mermaid\n'
          '\n'
          '```\n'
          '\n'
          '```mermaid\n'
          'flowchart LR\n'
          '  A --> B\n'
          '```\n';
      expect(_numberAt(text, 0), isNull);
      expect(_numberAt(text, 3), isNull);
      expect(_numberAt(text, 7), 1);
    });

    test('the language is the first word of the info string, any case', () {
      const text =
          '``` Mermaid theme=dark\n'
          'flowchart LR\n'
          '```\n'
          '```mermaidx\n'
          'flowchart LR\n'
          '```\n'
          '```mermaid\n'
          'flowchart LR\n'
          '```\n';
      expect(_numberAt(text, 0), 1);
      expect(_numberAt(text, 3), isNull);
      expect(_numberAt(text, 6), 2);
    });

    test('a fence in a list item counts when the view draws it', () {
      const text =
          '- one\n'
          '\n'
          '  ```mermaid\n'
          '  flowchart LR\n'
          '  ```\n'
          '\n'
          '- two\n'
          '\n'
          '  ```mermaid\n'
          '  pie\n'
          '    "A" : 1\n'
          '  ```\n';
      expect(_numberAt(text, 2), 1);
      expect(_numberAt(text, 8), 2);
    });

    test("a fence an item's marker line opens is code: no number", () {
      const text =
          '- ```mermaid\n'
          '  flowchart LR\n'
          '  ```\n'
          '\n'
          '```mermaid\n'
          'flowchart LR\n'
          '```\n';
      expect(_numberAt(text, 0), isNull);
      expect(_numberAt(text, 4), 1);
    });

    test('a diagram the note never closes is still one', () {
      const text =
          '```mermaid\n'
          'flowchart LR\n'
          '  A --> B\n';
      expect(_numberAt(text, 0), 1);
    });

    test('a long note is numbered through to its last diagram', () {
      final text = StringBuffer();
      for (var i = 0; i < 2000; i++) {
        text.write(
          'Paragraph $i\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\n',
        );
      }
      // Each block is 7 lines; its fence opens on the third.
      expect(_numberAt(text.toString(), 1999 * 7 + 2), 2000);
      expect(_numberAt(text.toString(), 2), 1);
    });
  });
}
