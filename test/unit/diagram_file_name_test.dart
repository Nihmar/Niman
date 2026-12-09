// The name a diagram saved as an image gets: the note's, then the
// diagram's title or its number among the note's diagrams.

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_file_name.dart';

int? _numberAt(String note, int line) {
  final lines = note.split('\n');
  return mermaidNumberAt((i) => lines[i], lines.length, line);
}

void main() {
  group('mermaidTitle', () {
    test('a pie, a Gantt chart and an xy chart give theirs', () {
      expect(mermaidTitle('pie title Pets\n  "Dogs" : 3'), 'Pets');
      expect(
        mermaidTitle(
          'gantt\n  title Plan\n  dateFormat YYYY-MM-DD\n'
          '  section S\n  Task : a1, 2026-01-05, 5d',
        ),
        'Plan',
      );
      expect(
        mermaidTitle(
          'xychart-beta\n  title "Sales"\n  x-axis [a, b]\n  bar [1, 2]',
        ),
        'Sales',
      );
    });

    test('a kind with no title, or a source that does not parse: none', () {
      expect(mermaidTitle('flowchart TD\n  A --> B'), isNull);
      expect(mermaidTitle('pie\n  "A" : 1'), isNull);
      expect(mermaidTitle('pie\n  this is not a slice'), isNull);
    });
  });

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
    });
  });

  group('diagramFileStem', () {
    test('the title, else the number, else the word alone', () {
      expect(
        diagramFileStem(note: 'Plan', word: 'Diagram', title: 'Q1', number: 2),
        'Plan - Q1',
      );
      expect(
        diagramFileStem(note: 'Plan', word: 'Diagram', number: 2),
        'Plan - Diagram 2',
      );
      expect(diagramFileStem(note: 'Plan', word: 'Diagram'), 'Plan - Diagram');
    });

    test('what a file name cannot hold is dropped', () {
      expect(
        diagramFileStem(note: 'Plan', word: 'Diagram', title: 'A/B: "C"?'),
        'Plan - AB C',
      );
    });
  });
}
