// Finding a mermaid fence in a note, the cheap header check and the size
// limit of what the builder reopens (#1415).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/diagram_header.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_size.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/editor/note_fence.dart';

({String Function(int) at, int count}) _note(String text) {
  final lines = text.split('\n');
  return (at: (line) => lines[line], count: lines.length);
}

void main() {
  group('mermaidFenceAt', () {
    test('reads the body between the fences', () {
      final note = _note('Intro\n```mermaid\npie\n  "A" : 1\n```\nOutro');
      final fence = mermaidFenceAt(note.at, note.count, 1)!;
      expect(fence.open, 1);
      expect(fence.close, 4);
      expect(fence.body, 'pie\n  "A" : 1');
      expect(fence.bodyStart, 2);
      expect(fence.bodyEnd(note.count), 4);
    });

    test('a fence never closed runs to the end of the note', () {
      final note = _note('```mermaid\npie\n  "A" : 1');
      final fence = mermaidFenceAt(note.at, note.count, 0)!;
      expect(fence.close, isNull);
      expect(fence.body, 'pie\n  "A" : 1');
      expect(fence.bodyEnd(note.count), 3);
    });

    test('longer fences and tildes close by their own kind', () {
      final note = _note('~~~~ Mermaid\npie\n~~~\n  "A" : 1\n~~~~');
      final fence = mermaidFenceAt(note.at, note.count, 0)!;
      expect(fence.close, 4);
      expect(fence.body, 'pie\n~~~\n  "A" : 1');
    });

    test('anything else on the line is not the opening of one', () {
      for (final text in [
        '```python\nx\n```',
        '```\npie\n```',
        '> ```mermaid\n> pie\n> ```',
        '  ```mermaid\n  pie\n  ```',
        'plain',
      ]) {
        final note = _note(text);
        expect(mermaidFenceAt(note.at, note.count, 0), isNull, reason: text);
      }
      final note = _note('a');
      expect(mermaidFenceAt(note.at, note.count, 5), isNull);
    });
  });

  group('mermaidFenceAround', () {
    final note = _note(
      '```python\nx\n```\n\n'
      '```mermaid\npie\n  "A" : 1\n```\n\n'
      'tail\n```\nz\n```',
    );
    int? around(int line) => mermaidFenceAround(note.at, note.count, line);

    test('finds the opening line from inside, and from either fence', () {
      expect(around(4), 4);
      expect(around(5), 4);
      expect(around(6), 4);
      expect(around(7), 4);
    });

    test('is null outside it and in other code blocks', () {
      expect(around(0), isNull);
      expect(around(1), isNull);
      expect(around(2), isNull);
      expect(around(3), isNull);
      expect(around(8), isNull);
      expect(around(9), isNull);
      expect(around(11), isNull);
    });

    test('an unclosed fence holds the rest of the note', () {
      final open = _note('a\n```mermaid\npie\nb\nc');
      expect(mermaidFenceAround(open.at, open.count, 4), 1);
      expect(mermaidFenceAround(open.at, open.count, 0), isNull);
    });
  });

  test('the header check reads the first word only', () {
    expect(sourceHasBuilder('pie title Pets\n  "A" : 1'), isTrue);
    expect(sourceHasBuilder('\n  flowchart TD\n A-->B'), isTrue);
    expect(sourceHasBuilder('graph LR\nA-->B'), isTrue);
    expect(sourceHasBuilder('sequenceDiagram\nA->>B: x'), isTrue);
    expect(sourceHasBuilder('SEQUENCEDIAGRAM'), isTrue);
    expect(sourceHasBuilder('mindmap\n  root'), isTrue);
    expect(sourceHasBuilder('classDiagram\n  A <|-- B'), isFalse);
    expect(sourceHasBuilder('stateDiagram-v2\n [*] --> A'), isTrue);
    expect(sourceHasBuilder('stateDiagram\n [*] --> A'), isTrue);
    expect(sourceHasBuilder('%% note\nflowchart TD'), isFalse);
    expect(sourceHasBuilder(''), isFalse);
    expect(sourceHasBuilder('pies'), isFalse);
  });

  test('the size counts the rows of the form', () {
    var chart = const FlowchartDraft();
    for (var i = 0; i < 200; i++) {
      chart = chart.addStep();
    }
    expect(draftRowCount(chart), 200);
    expect(isTooLargeToEdit(chart), isFalse);
    for (var i = 0; i < 101; i++) {
      chart = chart.addStepAfter('A');
    }
    // 301 steps and 101 arrows.
    expect(draftRowCount(chart), 402);
    expect(isTooLargeToEdit(chart), isTrue);
    final read = readDraft('pie\n  "A" : 1\n  "B" : 2');
    expect(draftRowCount((read as DraftOk).draft), 2);
  });
}
