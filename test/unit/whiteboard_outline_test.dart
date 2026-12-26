// A whiteboard as an outline (#1611): the group a card is in, what a group
// holds, the order cards are read in, and what a card is called.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

WhiteboardNode _node(
  String id,
  double x,
  double y, {
  double w = 100,
  double h = 60,
  String type = 'text',
  String? text,
  String? file,
  String? url,
  String? label,
}) => WhiteboardNode(
  id: id,
  type: type,
  text: text,
  file: file,
  url: url,
  label: label,
  x: x,
  y: y,
  width: w,
  height: h,
);

WhiteboardNode _group(String id, double x, double y, double w, double h) =>
    _node(id, x, y, w: w, h: h, type: 'group', label: id);

List<String> _ids(Iterable<WhiteboardNode> nodes) => [
  for (final node in nodes) node.id,
];

void main() {
  group('groups', () {
    test('a card is in the smallest group that holds its centre', () {
      final outline = WhiteboardOutline.of([
        _group('outer', 0, 0, 1000, 1000),
        _group('inner', 100, 100, 300, 300),
        _node('in', 120, 120),
        // Its corner is in the inner group, its centre is not.
        _node('edge', 360, 360),
        _node('out', 2000, 0),
      ]);
      expect(outline.groupOf('in')?.id, 'inner');
      expect(outline.groupOf('edge')?.id, 'outer');
      expect(outline.groupOf('out'), isNull);
      expect(outline.groupOf('inner')?.id, 'outer');
      expect(outline.groupOf('outer'), isNull);
      expect(_ids(outline.groupsAround('in')), ['outer', 'inner']);
      expect(_ids(outline.outside), ['outer', 'out']);
    });

    test('what moves with a group is all it holds, nested groups included', () {
      final outline = WhiteboardOutline.of([
        _node('a', 20, 20),
        _group('outer', 0, 0, 1000, 1000),
        _group('inner', 100, 100, 300, 300),
        _node('b', 120, 120),
      ]);
      expect(_ids(outline.childrenOf('outer')), ['a', 'inner']);
      expect(_ids(outline.membersOf('outer')), ['a', 'inner', 'b']);
      expect(_ids(outline.membersOf('inner')), ['b']);
      expect(outline.membersOf('a'), isEmpty);
    });

    test('two groups of one size and place do not hold each other', () {
      final outline = WhiteboardOutline.of([
        _group('first', 0, 0, 400, 400),
        _group('second', 0, 0, 400, 400),
        _node('a', 20, 20),
      ]);
      expect(outline.groupOf('first'), isNull);
      expect(outline.groupOf('second')?.id, 'first');
      expect(outline.groupOf('a')?.id, 'second');
      expect(_ids(outline.membersOf('first')), ['second', 'a']);
    });
  });

  test(
    'a card with the id of its group does not make the group hold itself',
    () {
      final nodes = [_group('g', 0, 0, 600, 400), _node('g', 40, 60)];
      final outline = WhiteboardOutline.of(nodes);
      expect(outline.groupOf('g'), isNull);
      expect(outline.groupsAround('g'), isEmpty);
      expect(outline.childrenOf('g'), [nodes.last]);
      expect(outline.membersOf('g'), [nodes.last]);
    },
  );

  group('reading order', () {
    test('cards beside each other, a little apart in height, are one row', () {
      final nodes = [
        _node('below', 0, 200),
        _node('right', 300, 0),
        _node('left', 0, 12),
        _node('middle', 150, 6),
      ];
      expect(_ids(whiteboardReadingOrder(nodes)), [
        'left',
        'middle',
        'right',
        'below',
      ]);
    });

    test('a tall card is read before the cards beside it', () {
      final nodes = [
        _node('second', 300, 100),
        _node('first', 300, 0),
        _node('tall', 0, 0, h: 600),
        _node('third', 300, 400),
      ];
      expect(_ids(whiteboardReadingOrder(nodes)), [
        'tall',
        'first',
        'second',
        'third',
      ]);
    });

    test('cards one on the other keep the order of the file', () {
      final nodes = [_node('b', 0, 0), _node('a', 0, 0)];
      expect(_ids(whiteboardReadingOrder(nodes)), ['b', 'a']);
    });
  });

  group('names', () {
    String text(String text) =>
        whiteboardNodeName(_node('t', 0, 0, text: text));

    test('a text is called by its first words, without its marks', () {
      expect(text('\n\n# The **south** loop\nmore'), 'The south loop');
      expect(text('- [ ] Boots, not trainers'), 'Boots, not trainers');
      expect(text('> [!note] Ask [[People/Teo Varga|Teo]]'), 'Ask Teo');
      expect(text('1. [Roads](https://roads.example)'), 'Roads');
      expect(text('---\n```dart\nvoid main() {}\n```'), 'void main() {}');
      expect(text('-5 degrees'), '-5 degrees');
      expect(text('#tag first'), '#tag first');
      expect(text('  \n'), isEmpty);
    });

    test('a note by its name, any other file with its extension', () {
      String file(String file) =>
          whiteboardNodeName(_node('f', 0, 0, type: 'file', file: file));
      expect(file('Travel/The south loop.md'), 'The south loop');
      expect(file('Travel/v1.2 notes.MD'), 'v1.2 notes');
      expect(file('Travel/waterfall.jpg'), 'waterfall.jpg');
      expect(file(r'Travel\Other.canvas'), 'Other.canvas');
    });

    test('a page by its host, and by its address when it has none', () {
      String link(String url) =>
          whiteboardNodeName(_node('l', 0, 0, type: 'link', url: url));
      expect(link('https://www.roads.example/today?x=1'), 'roads.example');
      expect(link('mailto:teo@example.org'), 'mailto:teo@example.org');
    });

    test('a group by its label, and a kind not known by nothing', () {
      expect(whiteboardNodeName(_group('Ideas', 0, 0, 1, 1)), 'Ideas');
      expect(whiteboardNodeName(_node('g', 0, 0, type: 'group')), isEmpty);
      expect(whiteboardNodeName(_node('n', 0, 0, type: 'shape')), isEmpty);
    });
  });
}
