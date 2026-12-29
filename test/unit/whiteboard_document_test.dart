// The JSON Canvas reader (#1608): the places of nodes, edges and fields are
// kept so an edit rewrites only what it touches; a file that is not JSON
// Canvas says why and where.
// The long lines of JSON are cut anywhere:
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/note_sync_writes.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_content.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

const _obsidian = '''
{
  "nodes": [
    {"id":"a1","type":"file",
     "file":"Projects/The Tides of Orsa/Scenes/Nerina lies.md",
     "x":52,"y":384,"width":378,"height":96,"color":"2",
     "another-app":"cloud"},
    {"id":"b7","type":"text",
     "text":"What if [[Teo Varga]] put the lamp out?",
     "x":562,"y":524,"width":216,"height":92}
  ],
  "edges": [
    {"id":"f3","fromNode":"a1","toNode":"b7","label":"so"}
  ]
}
''';

void main() {
  test('a whiteboard keeps history and never merges by lines', () {
    expect(NoteSyncWrites.hasHistory('Ideas/Board.canvas'), isTrue);
    expect(NoteSyncWrites.hasHistory('Ideas/Board.CANVAS'), isTrue);
    expect(NoteSyncWrites.mergesByLine('Ideas/Board.canvas'), isFalse);
    expect(isWhiteboardPath('Ideas/Board.CANVAS'), isTrue);
    expect(NoteSyncWrites.hasHistory('note.md'), isTrue);
    expect(NoteSyncWrites.mergesByLine('note.md'), isTrue);
    expect(NoteSyncWrites.hasHistory('picture.png'), isFalse);
  });

  group('the reader', () {
    test('reads the nodes and edges Obsidian writes, unknown fields kept', () {
      final doc = WhiteboardDocument.parse(_obsidian);
      expect(doc.text, _obsidian);
      expect(doc.nodes, hasLength(2));
      expect(doc.edges, hasLength(1));
      final file = doc.node('a1')!;
      expect(
        (file.type, file.x, file.y, file.width, file.height),
        ('file', 52.0, 384.0, 378.0, 96.0),
      );
      expect(file.file, 'Projects/The Tides of Orsa/Scenes/Nerina lies.md');
      expect(file.color, '2');
      expect(file.extra, {'another-app': 'cloud'});
      expect(doc.edge('f3')!.label, 'so');
      expect(doc.hasRepeatedIds, isFalse);
      expect(doc.rootExtra, isEmpty);
    });

    test('a group keeps its background and an unknown type is a card', () {
      final doc = WhiteboardDocument.parse('''
{
  "nodes": [
    {"id":"g","type":"group","x":0,"y":0,"width":100,"height":100,
     "label":"First week","background":"cover.png","backgroundStyle":"cover"},
    {"id":"u","type":"future-kind","x":1,"y":2,"width":3,"height":4,
     "whatever":{"nested":true}}
  ],
  "edges": []
}
''');
      final group = doc.node('g')!;
      expect(
        (group.isGroup, group.label, group.background, group.backgroundStyle),
        (true, 'First week', 'cover.png', 'cover'),
      );
      final unknown = doc.node('u')!;
      expect(unknown.type, 'future-kind');
      expect(unknown.extra['whatever'], {'nested': true});
    });

    test('a broken file says what is wrong and where', () {
      expect(
        () => WhiteboardDocument.parse('{\n  "nodes": [\n    {"id": "a",\n'),
        throwsA(
          isA<WhiteboardParseException>().having(
            (e) => (e.line, e.column),
            'where',
            (4, 1),
          ),
        ),
      );
      expect(
        () => WhiteboardDocument.parse('[]'),
        throwsA(
          isA<WhiteboardParseException>().having(
            (e) => e.message,
            'message',
            contains('object'),
          ),
        ),
      );
      expect(
        () => WhiteboardDocument.parse('''
{"nodes":[{"id":"a","type":"text","x":0,"y":0,"width":1,"height":1}]}
'''),
        throwsA(
          isA<WhiteboardParseException>().having(
            (e) => e.message,
            'message',
            contains('text'),
          ),
        ),
      );
      expect(
        () => WhiteboardDocument.parse('{"nodes":[],"edges":[],"nodes":1}'),
        throwsA(isA<WhiteboardParseException>()),
      );
    });

    test('a field written as null is a field left out', () {
      final text = _obsidian.replaceFirst('"color":"2"', '"color":null');
      expect(WhiteboardDocument.parse(text).node('a1')!.color, isNull);
      expect(moveNode(text, 'a1', x: 52, y: 384), text);
    });

    test('repeated ids are kept and told, for the merge to refuse them', () {
      final doc = WhiteboardDocument.parse('''
{"nodes":[
  {"id":"a","type":"text","text":"one","x":0,"y":0,"width":1,"height":1},
  {"id":"a","type":"text","text":"two","x":0,"y":0,"width":1,"height":1}
],"edges":[]}
''');
      expect(doc.nodes, hasLength(2));
      expect(doc.duplicateIds, {'a'});
    });

    test('the JSON spans remember every member and item', () {
      final root = parseJsonSpans(
        r'{"a": [1, {"b": "x\n"}], "c": true}',
      ) as JsonSpannedObject;
      final a = root.member('a')!.value as JsonSpannedArray;
      expect(a.items, hasLength(2));
      expect((a.items[0] as JsonSpannedNumber).value, 1);
      final nested = a.items[1] as JsonSpannedObject;
      expect((nested.member('b')!.value as JsonSpannedString).value, 'x\n');
      expect((root.member('c')!.value as JsonSpannedBool).value, isTrue);
    });
  });

  group('the edits', () {
    test('moving one card changes only its x and y, byte for byte', () {
      final moved = WhiteboardDocument.parse(_obsidian);
      expect(moved.node('a1'), isNotNull);
      final text = _moveA1(_obsidian);
      expect(text, isNot(_obsidian));
      // Everything but the two numbers is the same bytes, in the same order.
      final expected = _obsidian
          .replaceFirst('"x":52', '"x":100')
          .replaceFirst('"y":384', '"y":420');
      expect(text, expected);
      final after = WhiteboardDocument.parse(text);
      expect((after.node('a1')!.x, after.node('a1')!.y), (100.0, 420.0));
      expect(after.node('a1')!.extra, {'another-app': 'cloud'});
    });

    test('a node changed and put in order keeps the others bytes', () {
      final colored = _setNode(_obsidian, 'b7', {'color': '4'});
      expect(colored, contains('"color":"4"'));
      final doc = WhiteboardDocument.parse(colored);
      expect(doc.node('b7')!.color, '4');
      expect(doc.node('b7')!.text, contains('Teo Varga'));
      // The key was added at the end of the node's object, not elsewhere.
      expect(
        colored.indexOf('"color":"4"'),
        greaterThan(colored.indexOf('[[Teo Varga]]')),
      );

      // The last node is the one on top (JSON Canvas 1.0).
      final front = orderNodes(colored, ['a1']);
      final frontDoc = WhiteboardDocument.parse(front);
      expect(frontDoc.nodes.map((n) => n.id), ['b7', 'a1']);
      expect(front, contains('"another-app":"cloud"'));
      final back = orderNodes(front, ['a1'], front: false);
      expect(back, colored);
    });

    test(
      'adding and removing a card and its arrows keeps the file readable',
      () {
        const docText = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"A","x":0,"y":0,"width":1,"height":1}
  ],
  "edges": []
}
''';
        final added = addNode(
          docText,
          const WhiteboardNode(
            id: 'b',
            type: 'text',
            x: 10,
            y: 20,
            width: 30,
            height: 40,
            text: 'B',
          ),
        );
        expect(WhiteboardDocument.parse(added).nodes.map((n) => n.id), [
          'a',
          'b',
        ]);
        final withEdge = addEdge(
          added,
          const WhiteboardEdge(
            id: 'e',
            fromNode: 'a',
            toNode: 'b',
            label: 'so',
          ),
        );
        expect(WhiteboardDocument.parse(withEdge).edges.single.label, 'so');
        final removed = removeNode(withEdge, 'a');
        final after = WhiteboardDocument.parse(removed);
        expect(after.nodes.map((n) => n.id), ['b']);
        expect(after.edges, isEmpty);
        expect(removed, isNot(contains('"id":"a"')));
        expect(removed, contains('"id":"b"'));
      },
    );

    test('a field can be taken out and a missing array made', () {
      final withoutColor = setNodeFields(_obsidian, 'a1', {'color': null});
      final doc = WhiteboardDocument.parse(withoutColor);
      expect(doc.node('a1')!.color, isNull);
      expect(withoutColor, isNot(contains('"color":"2"')));
      expect(withoutColor, contains('"another-app":"cloud"'));

      const bare = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"A","x":0,"y":0,"width":1,"height":1}
  ]
}
''';
      final added = addEdge(
        bare,
        const WhiteboardEdge(id: 'e', fromNode: 'a', toNode: 'a'),
      );
      expect(WhiteboardDocument.parse(added).edges.single.id, 'e');
    });

    test(
      'the same value or order is a no-op, and unknown fields can be set',
      () {
        expect(moveNode(_obsidian, 'a1', x: 52, y: 384), _obsidian);
        expect(orderNodes(_obsidian, ['b7']), _obsidian);
        expect(orderNodes(_obsidian, ['a1'], front: false), _obsidian);
        final changed = setNodeFields(_obsidian, 'a1', {
          'another-app': 'cloud',
        });
        expect(changed, _obsidian);
        final set = setNodeFields(_obsidian, 'a1', {'another-app': 'desktop'});
        expect(
          WhiteboardDocument.parse(set).node('a1')!.extra['another-app'],
          'desktop',
        );
      },
    );

    test('many cards and arrows are added in one step', () {
      WhiteboardNode card(String id) => WhiteboardNode(
        id: id,
        type: 'text',
        x: 10,
        y: 20,
        width: 30,
        height: 40,
        text: id,
      );
      final nodes = [for (var i = 0; i < 40; i++) card('new-$i')];
      final edges = [
        const WhiteboardEdge(id: 'to', fromNode: 'new-0', toNode: 'a1'),
        const WhiteboardEdge(id: 'on', fromNode: 'new-0', toNode: 'new-1'),
      ];
      final before = WhiteboardDocument.parse(_obsidian);
      final after = addItems(_obsidian, nodes: nodes, edges: edges);
      // The same bytes as adding them one by one.
      expect(after, edges.fold(nodes.fold(_obsidian, addNode), addEdge));
      final doc = WhiteboardDocument.parse(after);
      expect(
        [for (final node in doc.nodes) node.id],
        [...before.nodes.map((n) => n.id), ...nodes.map((n) => n.id)],
      );
      expect(doc.edges.skip(before.edges.length).map((e) => e.id), [
        'to',
        'on',
      ]);
      // Taken out again, the file is what it was.
      expect(removeNodes(after, nodes.map((n) => n.id)), _obsidian);

      expect(addItems(_obsidian), _obsidian);
      for (final refused in [
        [card('a1')],
        [card('twice'), card('twice')],
      ]) {
        expect(
          () => addItems(_obsidian, nodes: refused),
          throwsA(isA<WhiteboardEditException>()),
        );
      }
    });

    test('many cards go to the front or the back in the order they had', () {
      String line(String id) =>
          '\t\t{"id":"$id","type":"text","text":"$id","x":0,"y":0,'
          '"width":1,"height":1,"kept":  "$id"}';
      String board(List<String> ids) =>
          '{\n\t"nodes":[\n${ids.map(line).join(',\n')}\n\t],\n'
          '\t"edges":[]\n}';
      final text = board(['a', 'b', 'c', 'd', 'e']);
      // Whatever the order they are named in, and every byte with its card.
      expect(
        orderNodes(text, ['d', 'gone', 'b']),
        board(['a', 'c', 'e', 'b', 'd']),
      );
      expect(
        orderNodes(text, ['d', 'b'], front: false),
        board(['b', 'd', 'a', 'c', 'e']),
      );
      expect(orderNodes(text, ['d', 'e']), text);
      expect(orderNodes(text, ['gone']), text);
      final twice = board(['a', 'b', 'a', 'c']);
      expect(orderNodes(twice, ['a']), twice);
    });

    test('bad edits refuse and leave the file alone', () {
      expect(
        () => removeNode(_obsidian, 'nope'),
        throwsA(isA<WhiteboardEditException>()),
      );
      expect(
        () => setNodeFields(_obsidian, 'a1', {'x': null}),
        throwsA(isA<WhiteboardEditException>()),
      );
      expect(
        () => addNode(
          _obsidian,
          const WhiteboardNode(
            id: 'a1',
            type: 'text',
            x: 0,
            y: 0,
            width: 1,
            height: 1,
            text: 'x',
          ),
        ),
        throwsA(isA<WhiteboardEditException>()),
      );
      expect(
        () => WhiteboardDocument.parse('{bad'),
        throwsA(isA<WhiteboardParseException>()),
      );
    });
  });
  group('a file as Obsidian writes it', () {
    test('a card added goes on its own line, laid out as the others', () {
      final text = addNode(_tabs, _textNode('n', 'New'));
      expect(
        text,
        _tabs.replaceFirst(
          '"x":360,"y":-400,"width":400,"height":400}\n',
          '"x":360,"y":-400,"width":400,"height":400},\n'
              '\t\t{"id":"n","type":"text","text":"New",'
              '"x":10,"y":20,"width":30,"height":40}\n',
        ),
      );
      final arrow = addEdge(
        _tabs,
        const WhiteboardEdge(id: 'e', fromNode: 'a', toNode: 'b'),
      );
      expect(
        arrow,
        contains(
          '"toSide":"left"},\n'
          '\t\t{"id":"e","fromNode":"a","toNode":"b"}\n\t]',
        ),
      );
    });

    test('a file of one line stays one line, spaced as it was', () {
      const compact =
          '{"nodes":[{"id":"a","type":"text","text":"A","x":0,"y":0,'
          '"width":1,"height":1}],"edges":[]}';
      expect(
        addNode(compact, _textNode('n', 'New')),
        compact.replaceFirst(
          '"height":1}]',
          '"height":1},{"id":"n","type":"text","text":"New",'
              '"x":10,"y":20,"width":30,"height":40}]',
        ),
      );
      final spaced = compact.replaceAll(':', ': ').replaceAll(',', ', ');
      expect(
        addEdge(
          spaced,
          const WhiteboardEdge(id: 'e', fromNode: 'a', toNode: 'a'),
        ),
        spaced.replaceFirst(
          '"edges": []',
          '"edges": [{"id": "e", "fromNode": "a", "toNode": "a"}]',
        ),
      );
    });

    test('a file with one field a line gets its new card so', () {
      final pretty = const JsonEncoder.withIndent('  ').convert({
        'nodes': [_textNode('a', 'A').toJson()],
        'edges': <Object?>[],
      });
      final expected = const JsonEncoder.withIndent('  ').convert({
        'nodes': [_textNode('a', 'A').toJson(), _textNode('n', 'New').toJson()],
        'edges': <Object?>[],
      });
      expect(addNode(pretty, _textNode('n', 'New')), _wholeNumbers(expected));
    });

    test('the first card of an empty whiteboard goes on its own line', () {
      const empty = '{\n\t"nodes":[],\n\t"edges":[]\n}';
      expect(
        addNode(empty, _textNode('n', 'New')),
        '{\n\t"nodes":[\n\t\t{"id":"n","type":"text","text":"New",'
        '"x":10,"y":20,"width":30,"height":40}\n\t],\n\t"edges":[]\n}',
      );
      final bare = addNode('{}', _textNode('n', 'New'));
      expect(WhiteboardDocument.parse(bare).nodes.single.id, 'n');
      expect(bare, endsWith(']\n}'));
      expect(addNode('{}\r\n', _textNode('n', 'New')), endsWith(']\r\n}\r\n'));
      expect(
        WhiteboardDocument.parse(
          addNode(emptyWhiteboardText, _textNode('n', 'New')),
        ).nodes.single.text,
        'New',
      );
    });

    test('every line added to a CRLF file ends with CRLF', () {
      final crlf = _tabs.replaceAll('\n', '\r\n');
      var text = addNode(crlf, _textNode('n', 'New'));
      text = addEdge(
        text,
        const WhiteboardEdge(id: 'e', fromNode: 'n', toNode: 'a'),
      );
      text = setNodeFields(text, 'n', {'color': '3'});
      text = removeNode(text, 'b');
      expect(text.replaceAll('\r\n', ''), isNot(contains('\n')));

      final pretty = _obsidian.replaceAll('\n', '\r\n');
      final field = setNodeFields(pretty, 'a1', {'more': 1});
      expect(field.replaceAll('\r\n', ''), isNot(contains('\n')));
      expect(field, contains('\r\n     "more":1}'));
    });

    test('a byte order mark is part of the text, and stays', () {
      const mark = '\u{FEFF}';
      final doc = WhiteboardDocument.parse('$mark$_tabs');
      expect(doc.nodes, hasLength(2));
      final moved = moveNode('$mark$_tabs', 'a', x: 1, y: 2);
      expect(moved, startsWith('$mark{'));
      expect(moved.substring(1), moveNode(_tabs, 'a', x: 1, y: 2));
    });
  });

  group('an edit is one step', () {
    test('a text card becomes a note whatever the order of the fields', () {
      const text =
          '{"nodes":[{"id":"a","type":"text","text":"A","x":0,"y":0,'
          '"width":1,"height":1}]}';
      final changes = <String, Object?>{
        'type': 'file',
        'file': 'A.md',
        'text': null,
      };
      for (final order in [
        ['type', 'file', 'text'],
        ['text', 'type', 'file'],
        ['file', 'text', 'type'],
        ['type', 'text', 'file'],
      ]) {
        final next = setNodeFields(text, 'a', {
          for (final key in order) key: changes[key],
        });
        final node = WhiteboardDocument.parse(next).node('a')!;
        expect((node.type, node.file, node.text), ('file', 'A.md', null));
      }
    });

    test('an edit that would leave a card without its field is refused', () {
      expect(
        () => setNodeFields(_tabs, 'a', {'text': null}),
        throwsA(isA<WhiteboardEditException>()),
      );
      expect(
        () => setNodeFields(_tabs, 'a', {'type': 'file'}),
        throwsA(isA<WhiteboardEditException>()),
      );
      expect(
        () => setNodeFields(_tabs, 'a', {'id': 'b'}),
        throwsA(isA<WhiteboardEditException>()),
      );
    });
  });

  group('the numbers written', () {
    test('a place and a size are whole numbers', () {
      final moved = moveNode(_tabs, 'a', x: 10.4, y: -20.6);
      expect(moved, contains('"x":10,"y":-21,'));
      final sized = resizeNode(_tabs, 'a', width: 99.5, height: 40.2);
      expect(sized, contains('"width":100,"height":40'));
      final added = addNode(
        _tabs,
        const WhiteboardNode(
          id: 'n',
          type: 'text',
          text: '',
          x: 0.6,
          y: 0.4,
          width: 10.2,
          height: 10.8,
        ),
      );
      expect(added, contains('"x":1,"y":0,"width":10,"height":11'));
    });

    test('a number nobody changed is never written again', () {
      final odd = _tabs
          .replaceFirst('"x":40', '"x":40.5')
          .replaceFirst('"y":-160', '"y":-1.6e2');
      expect(moveNode(odd, 'a', x: 40.5, y: -160), odd);
      expect(
        moveNode(odd, 'a', x: 40.5, y: 7),
        odd.replaceFirst('"y":-1.6e2', '"y":7'),
      );
      // Larger than a double holds to the unit.
      final wide = _tabs.replaceFirst('"x":40', '"x":9007199254740993');
      final x = WhiteboardDocument.parse(wide).node('a')!.x;
      expect(
        moveNode(wide, 'a', x: x, y: 7),
        wide.replaceFirst('"y":-160', '"y":7'),
      );
    });

    test('a huge number is written as it is, not as the largest integer', () {
      final far = moveNode(_tabs, 'a', x: 1e19, y: 1e300);
      final node = WhiteboardDocument.parse(far).node('a')!;
      expect((node.x, node.y), (1e19, 1e300));
      expect(
        () => moveNode(_tabs, 'a', x: double.nan, y: 0),
        throwsA(isA<WhiteboardEditException>()),
      );
    });
  });
}

/// A `.canvas` as Obsidian leaves it: tabs, one card a line, no last break.
const _tabs =
    '{\n\t"nodes":[\n'
    '\t\t{"id":"a","type":"text","text":"Learn more:\\n\\n- [Apps](/docs)",'
    '"x":40,"y":-160,"width":250,"height":160},\n'
    '\t\t{"id":"b","type":"file","file":"spec/1.0.md",'
    '"x":360,"y":-400,"width":400,"height":400}\n'
    '\t],\n\t"edges":[\n'
    '\t\t{"id":"f","fromNode":"a","fromSide":"right",'
    '"toNode":"b","toSide":"left"}\n'
    '\t]\n}';

WhiteboardNode _textNode(String id, String text) => WhiteboardNode(
  id: id,
  type: 'text',
  text: text,
  x: 10,
  y: 20,
  width: 30,
  height: 40,
);

/// [json] with its `10.0` written `10`, as an edit writes them. The card
/// that was there keeps the numbers it had.
String _wholeNumbers(String json) {
  final last = json.lastIndexOf('"id"');
  return json.substring(0, last) +
      json.substring(last).replaceAll(RegExp(r'\.0\b'), '');
}

String _moveA1(String text) => moveNode(text, 'a1', x: 100, y: 420);
String _setNode(String text, String id, Map<String, Object?> fields) =>
    setNodeFields(text, id, fields);
