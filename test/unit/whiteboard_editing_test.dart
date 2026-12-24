// The whiteboard edits made by hand (#1610): moving, resizing, deleting,
// connecting and ordering cards, and the card-by-card comparison of versions.

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';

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

  test('resizing keeps a minimum and grows the right corner', () {
    final resized = resizeWhiteboardNode(
      _board,
      'a',
      WhiteboardCorner.bottomRight,
      const Offset(64, 32),
    );
    final node = WhiteboardDocument.parse(resized).node('a')!;
    expect(node.width, 224);
    expect(node.height, 128);
    expect(node.x, 32);
    final small = resizeWhiteboardNode(
      _board,
      'a',
      WhiteboardCorner.topLeft,
      const Offset(500, 500),
    );
    final tiny = WhiteboardDocument.parse(small).node('a')!;
    expect(tiny.width, 40);
    expect(tiny.height, 40);
    expect(tiny.x, 152);
    expect(tiny.y, 88);
  });

  test('deleting cards removes the arrows that touched them', () {
    final deleted = deleteWhiteboardNodes(_board, {'b'});
    final doc = WhiteboardDocument.parse(deleted);
    expect(doc.node('b'), isNull);
    expect(doc.edges, isEmpty);
    expect(doc.node('a')!.text, 'Edges');
    expect(deleted, contains('"unknown":1'));
  });

  test('connecting adds an arrow with a fresh id', () {
    final board = deleteWhiteboardNodes(_board, {
      'a',
    }).replaceFirst('"edges": [', '"edges": [], "nodes": [], "x": [');
    expect(board, isNotEmpty);
    final connected = connectWhiteboardCards(_board, 'b', 'a');
    final doc = WhiteboardDocument.parse(connected);
    expect(doc.edges.length, 2);
    expect(doc.edges.last.fromNode, 'b');
    expect(doc.edges.last.toNode, 'a');
    expect(doc.edges.last.id, 'edge-2');
    expect(connectWhiteboardCards(_board, 'a', 'a'), _board);
    expect(connectWhiteboardCards(_board, 'a', 'missing'), _board);
  });

  test('ordering brings a card to the front and sends it back', () {
    final front = WhiteboardDocument.parse(
      orderWhiteboardNode(_board, 'a', front: true),
    );
    expect(front.nodes.first.id, 'a');
    final back = WhiteboardDocument.parse(
      orderWhiteboardNode(
        front.nodes.map((n) => n.id).contains('a')
            ? orderWhiteboardNode(_board, 'a', front: true)
            : _board,
        'a',
        front: false,
      ),
    );
    expect(back.nodes.last.id, 'a');
    expect(orderWhiteboardNode(_board, 'a', front: true), _board);
    expect(orderWhiteboardNode(_board, 'b', front: false), _board);
  });

  test('fresh ids skip ids already used by nodes and edges', () {
    final doc = WhiteboardDocument.parse(_board);
    expect(freshWhiteboardId(doc, 'edge'), 'edge-2');
    expect(freshWhiteboardId(doc, 'text'), 'text-1');
  });
}
