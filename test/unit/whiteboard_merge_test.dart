// Merging two devices' whiteboards card by card (#1613): fields merge, the
// other side's cards and arrows are added, a text rewritten in two ways is
// kept twice, a card deleted on one side but changed or connected on the
// other stays, and nothing that cannot merge is forced.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';

const _base = '''
{
  "nodes": [
    {"id":"a","type":"text","text":"one\\ntwo\\nthree","x":0,"y":0,"width":100,"height":60,"color":"1"},
    {"id":"b","type":"text","text":"other","x":200,"y":0,"width":100,"height":60},
    {"id":"c","type":"file","file":"notes/c.md","x":400,"y":0,"width":100,"height":60}
  ],
  "edges": [
    {"id":"e1","fromNode":"a","toNode":"b","label":"and"}
  ]
}
''';

String _move(String text, String id, double x, double y) =>
    setNodeFields(text, id, {'x': x, 'y': y});

String _color(String text, String id, String color) =>
    setNodeFields(text, id, {'color': color});

void main() {
  group('merging two whiteboards', () {
    test('different cards and arrows are both kept', () {
      final local = addNode(
        addEdge(
          _base,
          const WhiteboardEdge(id: 'e2', fromNode: 'b', toNode: 'c'),
        ),
        const WhiteboardNode(
          id: 'l',
          type: 'text',
          text: 'left',
          x: 600,
          y: 100,
          width: 80,
          height: 40,
        ),
      );
      final remote = addNode(
        _base,
        const WhiteboardNode(
          id: 'r',
          type: 'text',
          text: 'right',
          x: 600,
          y: 300,
          width: 80,
          height: 40,
        ),
      );
      final result = mergeWhiteboards(
        base: _base,
        local: local,
        remote: remote,
      );
      expect(result.merged, isTrue);
      final doc = WhiteboardDocument.parse(result.text!);
      expect(doc.nodes.map((n) => n.id), ['a', 'b', 'c', 'l', 'r']);
      expect(doc.edges.map((e) => e.id), ['e1', 'e2']);
    }, testOn: 'vm');

    test(
      'different fields of one card both stay, a conflict keeps this side',
      () {
        // Local colours a and moves b; remote moves a and colours b.
        final local = _move(_color(_base, 'a', '2'), 'b', 250, 10);
        final remote = _color(_move(_base, 'a', 30, 40), 'b', '3');
        final doc = WhiteboardDocument.parse(
          mergeWhiteboards(base: _base, local: local, remote: remote).text!,
        );
        expect(doc.node('a')!.x, 30);
        expect(doc.node('a')!.y, 40);
        expect(doc.node('a')!.color, '2');
        expect(doc.node('b')!.x, 250);
        expect(doc.node('b')!.y, 10);
        expect(doc.node('b')!.color, '3');

        // Both set the same field differently: this device's wins.
        final local2 = _color(_base, 'a', '4');
        final remote2 = _color(_base, 'a', '5');
        final merged2 = WhiteboardDocument.parse(
          mergeWhiteboards(base: _base, local: local2, remote: remote2).text!,
        );
        expect(merged2.node('a')!.color, '4');
        // The rest of the untouched file keeps its bytes.
        final text = mergeWhiteboards(
          base: _base,
          local: local2,
          remote: remote2,
        ).text!;
        expect(text, contains('"color":"4"'));
        expect(text, contains('"text":"other"'));
      },
      testOn: 'vm',
    );

    test('texts merge at different lines, or stay twice when rewritten', () {
      final local = setNodeFields(_base, 'a', {'text': 'ONE\ntwo\nthree'});
      final remote = setNodeFields(_base, 'a', {'text': 'one\ntwo\nTHREE'});
      final merged = mergeWhiteboards(
        base: _base,
        local: local,
        remote: remote,
      );
      expect(merged.duplicated, isEmpty);
      final doc = WhiteboardDocument.parse(merged.text!);
      expect(doc.node('a')!.text, 'ONE\ntwo\nTHREE');

      final left = setNodeFields(_base, 'a', {'text': 'left way'});
      final right = setNodeFields(_base, 'a', {'text': 'right way'});
      final split = mergeWhiteboards(base: _base, local: left, remote: right);
      expect(split.merged, isTrue);
      expect(split.duplicated, hasLength(1));
      final notice = split.duplicated.single;
      expect(notice.nodeId, 'a');
      expect(notice.remoteText, 'right way');
      final splitDoc = WhiteboardDocument.parse(split.text!);
      expect(splitDoc.node('a')!.text, 'left way');
      expect(splitDoc.node(notice.copyId)!.text, 'right way');
      expect(splitDoc.nodes, hasLength(4));
    }, testOn: 'vm');

    test(
      'a card deleted one side but changed or connected on the other stays',
      () {
        // Local deletes c, remote moves c: c stays with remote's place.
        final local = removeNode(_base, 'c');
        final remote = _move(_base, 'c', 450, 30);
        final kept = WhiteboardDocument.parse(
          mergeWhiteboards(base: _base, local: local, remote: remote).text!,
        );
        expect(kept.node('c')?.x, 450);
        expect(kept.node('c')?.y, 30);

        // Remote deletes c, local changes nothing: gone.
        final removed = WhiteboardDocument.parse(
          mergeWhiteboards(
            base: _base,
            local: _base,
            remote: removeNode(_base, 'c'),
          ).text!,
        );
        expect(removed.node('c'), isNull);

        // Local deletes c, remote connects it: c stays and the new arrow stays.
        final remoteConnected = addEdge(
          _base,
          const WhiteboardEdge(id: 'e2', fromNode: 'c', toNode: 'b'),
        );
        final connected = WhiteboardDocument.parse(
          mergeWhiteboards(
            base: _base,
            local: local,
            remote: remoteConnected,
          ).text!,
        );
        expect(connected.node('c'), isNotNull);
        expect(connected.edge('e2'), isNotNull);
      },
      testOn: 'vm',
    );

    test('arrows merge by id and a changed one survives a delete', () {
      final local = setEdgeFields(_base, 'e1', {'label': 'locally'});
      final remote = setEdgeFields(_base, 'e1', {'color': '3'});
      final both = WhiteboardDocument.parse(
        mergeWhiteboards(base: _base, local: local, remote: remote).text!,
      );
      expect(both.edge('e1')!.label, 'locally');
      expect(both.edge('e1')!.color, '3');

      // Both changed the label differently: local's.
      final local2 = setEdgeFields(_base, 'e1', {'label': 'mine'});
      final remote2 = setEdgeFields(_base, 'e1', {'label': 'theirs'});
      final conflict = WhiteboardDocument.parse(
        mergeWhiteboards(base: _base, local: local2, remote: remote2).text!,
      );
      expect(conflict.edge('e1')!.label, 'mine');

      // One deleted it, the other changed it: it stays.
      final kept = WhiteboardDocument.parse(
        mergeWhiteboards(
          base: _base,
          local: removeEdge(_base, 'e1'),
          remote: remote,
        ).text!,
      );
      expect(kept.edge('e1')?.color, '3');
    }, testOn: 'vm');

    test('without a base, a broken side or a repeated id nothing merges', () {
      for (final result in [
        mergeWhiteboards(base: null, local: _base, remote: _base),
        mergeWhiteboards(base: _base, local: '{bad', remote: _base),
        mergeWhiteboards(base: _base, local: _base, remote: '[]'),
        mergeWhiteboards(
          base: _base,
          local: _base.replaceFirst('"id":"b"', '"id":"a"'),
          remote: _base,
        ),
      ]) {
        expect(result.merged, isFalse);
        expect(result.text, isNull);
        expect(result.reason, isNotNull);
      }
    }, testOn: 'vm');

    test('random edits on both sides always leave a parseable whiteboard', () {
      final random = Random(1607);
      for (var round = 0; round < 40; round++) {
        final local = _randomEdits(_base, random);
        final remote = _randomEdits(_base, random);
        final result = mergeWhiteboards(
          base: _base,
          local: local,
          remote: remote,
        );
        expect(result.merged, isTrue, reason: 'round $round');
        final doc = WhiteboardDocument.parse(result.text!);
        expect(doc.hasRepeatedIds, isFalse);
      }
    }, testOn: 'vm');
  });
}

String _randomEdits(String text, Random random) {
  var out = text;
  final ids = WhiteboardDocument.parse(text).nodes.map((n) => n.id).toList();
  for (var i = 0; i < 3; i++) {
    final id = ids[random.nextInt(ids.length)];
    switch (random.nextInt(4)) {
      case 0:
        out = _move(
          out,
          id,
          random.nextInt(500).toDouble(),
          random.nextInt(300).toDouble(),
        );
      case 1:
        out = _color(out, id, '${1 + random.nextInt(6)}');
      case 2:
        out = setNodeFields(out, id, {
          'text': 'edited $i on ${random.nextInt(99)}',
        });
      case 3:
        out = setNodeFields(out, id, {
          'unknown-${random.nextInt(3)}': random.nextInt(9),
        });
    }
  }
  return out;
}
