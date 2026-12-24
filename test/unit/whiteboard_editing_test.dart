// The whiteboard edits made by hand (#1610): moving and deleting cards, and
// the ids of new ones.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';

const _board = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"Edges","x":32,"y":32,"width":160,"height":96,"unknown":1},
    {"id":"b","type":"text","text":"Moves","x":256,"y":128,"width":192,"height":128}
  ],
  "edges": [
    {"id":"edge-1","fromNode":"a","toNode":"b","label":"so"}
  ]
}
''';

void main() {
  test('moving cards rewrites only their place and keeps every byte', () {
    final moved = moveWhiteboardNodes(_board, {'a': const Offset(64, 96)});
    final doc = WhiteboardDocument.parse(moved);
    expect(doc.node('a')!.x, 64);
    expect(doc.node('a')!.y, 96);
    expect(doc.node('a')!.text, 'Edges');
    expect(moved, contains('"unknown":1'));
    expect(moved, contains('"label":"so"'));
    expect(moveWhiteboardNodes(_board, {'a': const Offset(32, 32)}), _board);
  });

  test('deleting cards removes the arrows that touched them', () {
    final deleted = deleteWhiteboardNodes(_board, {'b'});
    final doc = WhiteboardDocument.parse(deleted);
    expect(doc.node('b'), isNull);
    expect(doc.edges, isEmpty);
    expect(doc.node('a')!.text, 'Edges');
    expect(deleted, contains('"unknown":1'));
  });

  test('a new id is 16 hex digits, and not one already taken', () {
    final first = newWhiteboardId(const {}, random: Random(7));
    expect(first, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(newWhiteboardId(const {}, random: Random(7)), first);
    expect(newWhiteboardId({first}, random: Random(7)), isNot(first));
    // Two devices that add a card at the same moment do not agree on an id.
    expect(newWhiteboardId(const {}), isNot(newWhiteboardId(const {})));
  });

  test('a card moved freely lands on whole numbers', () {
    final moved = moveWhiteboardNodes(_board, {'a': const Offset(64.4, 95.6)});
    expect(moved, contains('"x":64,"y":96,'));
  });

  test('many cards change in one step, the missing ones left out', () {
    final next = changeWhiteboardNodes(_board, {
      'a': {'color': '2', 'text': 'Changed'},
      'b': {'type': 'file', 'file': 'B.md', 'text': null},
      'gone': {'color': '1'},
    });
    final doc = WhiteboardDocument.parse(next);
    expect((doc.node('a')!.color, doc.node('a')!.text), ('2', 'Changed'));
    expect((doc.node('b')!.type, doc.node('b')!.file), ('file', 'B.md'));
    expect(
      changeWhiteboardNodes(_board, {
        'gone': {'color': '1'},
      }),
      _board,
    );
    expect(
      changeWhiteboardNodes(_board, {
        'a': {'unknown': 1},
      }),
      _board,
    );
  });

  test('a card whose id is written twice is left as it is', () {
    final twice = _board.replaceFirst('"id":"b"', '"id":"a"');
    expect(moveWhiteboardNodes(twice, {'a': const Offset(1, 1)}), twice);
    expect(deleteWhiteboardNodes(twice, {'a'}), twice);
  });

  test('deleting every card leaves a whiteboard that can be added to', () {
    final empty = deleteWhiteboardNodes(_board, {'a', 'b'});
    final doc = WhiteboardDocument.parse(empty);
    expect(doc.nodes, isEmpty);
    expect(doc.edges, isEmpty);
    expect(empty, contains('"nodes": []'));
  });
}
