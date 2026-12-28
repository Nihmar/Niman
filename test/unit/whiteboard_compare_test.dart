// How two versions of a whiteboard differ (#1608, #1610): cards and arrows
// added, removed and changed, not lines of JSON.

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_versions.dart';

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
  test('two whiteboard versions are compared by cards and arrows', () {
    const newer = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"Changed","x":32,"y":32,"width":160,"height":96},
    {"id":"c","type":"text","text":"New","x":100,"y":100,"width":100,"height":80}
  ],
  "edges": [
    {"id":"edge-1","fromNode":"a","toNode":"b","label":"there"}
  ]
}
''';
    final comparison = WhiteboardComparison.compare(_board, newer)!;
    expect(comparison.identical, isFalse);
    final a = comparison.cards.singleWhere((c) => c.id == 'a');
    expect(a.kind, WhiteboardChangeKind.changed);
    expect(a.fields, ['text', 'unknown']);
    final b = comparison.cards.singleWhere((c) => c.id == 'b');
    expect(b.kind, WhiteboardChangeKind.removed);
    final c = comparison.cards.singleWhere((c) => c.id == 'c');
    expect(c.kind, WhiteboardChangeKind.added);
    final edge = comparison.edges.single;
    expect(edge.kind, WhiteboardChangeKind.changed);
    expect(edge.fields, contains('label'));
    expect(WhiteboardComparison.compare(_board, _board)!.identical, isTrue);
    expect(WhiteboardComparison.compare('{', _board), isNull);
  });
  test('a whiteboard compared with itself has no changes', () {
    expect(WhiteboardComparison.compare(_board, _board)!.identical, isTrue);
  });

  test('cards and arrows that repeat an id are paired in their order', () {
    final repeated = _board
        .replaceFirst('"id":"b"', '"id":"a"')
        .replaceFirst(
          '"label":"so"}',
          '"label":"so"},{"id":"edge-1","fromNode":"a","toNode":"a"}',
        );
    expect(WhiteboardComparison.compare(repeated, repeated)!.identical, isTrue);
    final comparison = WhiteboardComparison.compare(
      repeated,
      repeated.replaceFirst('Moves', 'Left'),
    )!;
    expect(comparison.edges, isEmpty);
    expect(comparison.cards.single.before!.text, 'Moves');
    expect(comparison.cards.single.node.text, 'Left');
  });

  test('a file that is not JSON Canvas cannot be compared by cards', () {
    expect(WhiteboardComparison.compare('{', _board), isNull);
    expect(WhiteboardComparison.compare(_board, '['), isNull);
  });

  test('two versions are read once, on either side of the size that takes an '
      'isolate', () async {
    final long = _board.replaceFirst('Moves', 'Moves ${'x' * (64 * 1024)}');
    for (final newer in [_board.replaceFirst('Moves', 'Left'), long]) {
      final read = await WhiteboardVersions.read(_board, newer);
      expect(read.older!.nodes, hasLength(2));
      expect(read.newer!.nodes, hasLength(2));
      expect(read.comparison!.cards.single.fields, ['text']);
      expect(read.comparison!.names['a']!.text, 'Edges');
    }
    final broken = await WhiteboardVersions.read(_board, '{');
    expect(broken.older, isNotNull);
    expect(broken.newer, isNull);
    expect(broken.comparison, isNull);
  });
}
