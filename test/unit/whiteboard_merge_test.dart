// Merging two devices' whiteboards card by card (#1613): fields merge, the
// other side's cards and arrows are added, a text rewritten in two ways is
// kept twice, a card deleted on one side but changed or connected on the
// other stays, and nothing that cannot merge is forced.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/json_raw.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:path/path.dart' as p;

const _base = r'''
{
  "nodes": [
    {"id":"a","type":"text","text":"one\ntwo\nthree","x":0,"y":0,"width":100,"height":60,"color":"1"},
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
  test('what was merged follows its whiteboard, and goes with it', () async {
    final root = await Directory.systemTemp.createTemp('niman_merges_');
    addTearDown(() => root.delete(recursive: true));
    final before = WhiteboardMerges.rootDir;
    addTearDown(() => WhiteboardMerges.rootDir = before);
    WhiteboardMerges.rootDir = () async => root.path;
    final ours = setNodeFields(_base, 'b', {'text': 'mine'});
    final theirs = setNodeFields(_base, 'b', {'text': 'theirs'});
    final merge = mergeWhiteboards(base: _base, local: ours, remote: theirs);
    final trips = Directory(p.join(root.path, 'lib', 'Trips'));
    await trips.create(recursive: true);
    final board = File(p.join(trips.path, 'Board.canvas'));
    await board.writeAsString(ours);
    WhiteboardMerges.keep(
      board.path,
      merge,
      base: _base,
      ours: ours,
      theirs: theirs,
    );
    await WhiteboardMerges.written();

    final moved = await trips.rename(p.join(root.path, 'lib', 'Old trips'));
    WhiteboardMerges.moved(trips.path, moved.path);
    await WhiteboardMerges.written();
    final now = p.join(moved.path, 'Board.canvas');
    expect(await WhiteboardMerges.of(now), isNotNull);
    WhiteboardMerges.restart();
    expect((await WhiteboardMerges.of(now))!.theirs, theirs);
    expect(await WhiteboardMerges.of(board.path), isNull);

    WhiteboardMerges.clean();
    await WhiteboardMerges.written();
    expect(await WhiteboardMerges.of(now), isNotNull);
    await File(now).delete();
    WhiteboardMerges.clean();
    await WhiteboardMerges.written();
    expect(await WhiteboardMerges.of(now), isNull);
    expect(
      Directory(p.join(root.path, 'whiteboard-merges')).listSync(),
      isEmpty,
    );
  });

  test('what was merged is listed after a restart, until it is '
      'settled (#1616)', () async {
    final root = await Directory.systemTemp.createTemp('niman_merges_');
    addTearDown(() => root.delete(recursive: true));
    final before = WhiteboardMerges.rootDir;
    addTearDown(() => WhiteboardMerges.rootDir = before);
    WhiteboardMerges.rootDir = () async => root.path;
    final ours = setNodeFields(_base, 'b', {'text': 'mine'});
    final theirs = setNodeFields(_base, 'b', {'text': 'theirs'});
    final merge = mergeWhiteboards(base: _base, local: ours, remote: theirs);
    WhiteboardMerges.keep(
      '/lib/Board.canvas',
      merge,
      base: _base,
      ours: ours,
      theirs: theirs,
    );
    await WhiteboardMerges.written();
    WhiteboardMerges.restart();

    final read = (await WhiteboardMerges.of('/lib/Board.canvas'))!;
    expect((read.base, read.ours, read.theirs), (_base, ours, theirs));
    final (kept, was) = (read.twice.single, merge.duplicated.single);
    expect(
      (kept.nodeId, kept.copyId, kept.text, kept.copyIsOurs),
      (was.nodeId, was.copyId, was.text, was.copyIsOurs),
    );
    expect(await WhiteboardMerges.of('/lib/Other.canvas'), isNull);

    WhiteboardMerges.forget('/lib/Board.canvas');
    await WhiteboardMerges.written();
    expect(await WhiteboardMerges.of('/lib/Board.canvas'), isNull);
  });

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
      expect(notice.text, 'right way');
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

    test('a card added with one id on both devices is two cards', () {
      final local = addNode(
        addNode(_base, _card('text-1', 'mine')),
        _card('l', 'left'),
      );
      final remote = addEdge(
        addNode(_base, _card('text-1', 'theirs')),
        const WhiteboardEdge(id: 'arrow', fromNode: 'text-1', toNode: 'b'),
      );
      final result = mergeWhiteboards(
        base: _base,
        local: local,
        remote: remote,
      );
      final doc = WhiteboardDocument.parse(result.text!);
      expect(doc.node('text-1')!.text, 'mine');
      final other = doc.nodes.singleWhere((n) => n.text == 'theirs');
      expect(other.id, matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(doc.edge('arrow')!.fromNode, other.id);
      // They are two cards, not one text written twice.
      expect(result.duplicated, isEmpty);
      // Merged again, or elsewhere, it is the same file.
      expect(
        mergeWhiteboards(base: _base, local: local, remote: remote).text,
        result.text,
      );

      // The same card on both is one.
      final same = mergeWhiteboards(
        base: _base,
        local: addNode(_base, _card('n', 'same')),
        remote: moveNode(addNode(_base, _card('n', 'same')), 'n', x: 9, y: 9),
      );
      expect(WhiteboardDocument.parse(same.text!).nodes, hasLength(4));
    }, testOn: 'vm');

    test('an arrow added with one id on both devices is two arrows', () {
      final result = mergeWhiteboards(
        base: _base,
        local: addEdge(
          _base,
          const WhiteboardEdge(id: 'edge-2', fromNode: 'a', toNode: 'c'),
        ),
        remote: addEdge(
          _base,
          const WhiteboardEdge(id: 'edge-2', fromNode: 'c', toNode: 'b'),
        ),
      );
      final doc = WhiteboardDocument.parse(result.text!);
      expect(
        {for (final edge in doc.edges) (edge.fromNode, edge.toNode)},
        {('a', 'b'), ('a', 'c'), ('c', 'b')},
      );
    }, testOn: 'vm');

    test('a text turned into a note while the other rewrote it stays', () {
      final note = setNodeFields(_base, 'a', {
        'type': 'file',
        'file': 'A.md',
        'text': null,
      });
      final written = setNodeFields(_base, 'a', {'text': 'written meanwhile'});
      for (final (local, remote) in [(note, written), (written, note)]) {
        final result = mergeWhiteboards(
          base: _base,
          local: local,
          remote: remote,
        );
        expect(result.merged, isTrue, reason: result.reason);
        final doc = WhiteboardDocument.parse(result.text!);
        final card = doc.node('a')!;
        expect((card.type, card.file, card.text), ('file', 'A.md', null));
        final notice = result.duplicated.single;
        expect((notice.nodeId, notice.text), ('a', 'written meanwhile'));
        final copy = doc.node(notice.copyId)!;
        expect((copy.type, copy.text), ('text', 'written meanwhile'));
        expect((copy.file, copy.x, copy.y), (null, 124, 0));
      }
      // Nothing written meanwhile: the note, and no copy.
      final result = mergeWhiteboards(
        base: _base,
        local: _color(_base, 'a', '3'),
        remote: note,
      );
      expect(result.duplicated, isEmpty);
      final card = WhiteboardDocument.parse(result.text!).node('a')!;
      expect((card.type, card.color, card.text), ('file', '3', null));
    }, testOn: 'vm');

    test('a place and a size are each one value, of one device', () {
      // Moved to the side here, down there: neither put it at (50, 70).
      var local = _move(_base, 'a', 50, 0);
      var remote = _move(_base, 'a', 0, 70);
      local = resizeNode(local, 'a', width: 200, height: 60);
      remote = resizeNode(remote, 'a', width: 100, height: 300);
      final node = WhiteboardDocument.parse(
        mergeWhiteboards(base: _base, local: local, remote: remote).text!,
      ).node('a')!;
      expect((node.x, node.y), (50, 0));
      expect((node.width, node.height), (200, 60));
    }, testOn: 'vm');

    test('the copy goes beside the card where the merge put it', () {
      final local = setNodeFields(_base, 'a', {'text': 'left way'});
      final remote = resizeNode(
        _move(setNodeFields(_base, 'a', {'text': 'right way'}), 'a', 900, 700),
        'a',
        width: 300,
        height: 80,
      );
      final result = mergeWhiteboards(
        base: _base,
        local: local,
        remote: remote,
      );
      final doc = WhiteboardDocument.parse(result.text!);
      final copy = doc.node(result.duplicated.single.copyId)!;
      expect((copy.x, copy.y, copy.width), (1224, 700, 300));
      expect(copy.color, '1');
    }, testOn: 'vm');

    test("the file's own fields, and those nobody knows, merge too", () {
      final base = _base.replaceFirst(
        '"nodes"',
        '"metadata":{"version":"1.0-1.0"},"mine":1,"gone":true,"nodes"',
      );
      final local = base.replaceFirst('"mine":1', '"mine":2');
      final remote = _color(base, 'b', '2')
          .replaceFirst('"1.0-1.0"', '"1.0-1.1","frontmatter":{}')
          .replaceFirst('"mine":1', '"mine":3')
          .replaceFirst('"gone":true,', '')
          .replaceFirst('"nodes"', '"new":null,"nodes"');
      final doc = WhiteboardDocument.parse(
        mergeWhiteboards(base: base, local: local, remote: remote).text!,
      );
      expect(doc.rootExtra, {
        'metadata': {'version': '1.0-1.1', 'frontmatter': <String, Object?>{}},
        'mine': 2,
        'new': null,
      });
      expect(doc.node('b')!.color, '2');
    }, testOn: 'vm');

    test('null and no field are not the same', () {
      final base = _base.replaceFirst('"color":"1"', '"color":"1","more":null');
      final local = _move(base, 'a', 5, 5);
      final without = base.replaceFirst(',"more":null', '');
      expect(
        mergeWhiteboards(base: base, local: local, remote: without).text,
        local.replaceFirst(',"more":null', ''),
      );
      expect(
        mergeWhiteboards(
          base: without,
          local: _move(without, 'a', 5, 5),
          remote: base,
        ).text,
        local,
      );
    }, testOn: 'vm');

    test('the order one device changed is kept, over cards added here', () {
      final remote = addNode(orderNodes(_base, ['a']), _card('r', 'right'));
      final local = addNode(_base, _card('l', 'left'));
      List<String> ids(String? text) => [
        for (final node in WhiteboardDocument.parse(text!).nodes) node.id,
      ];
      expect(
        ids(mergeWhiteboards(base: _base, local: local, remote: remote).text),
        ['b', 'c', 'l', 'a', 'r'],
      );
      // Both changed it: this device's.
      expect(
        ids(
          mergeWhiteboards(
            base: _base,
            local: orderNodes(_base, ['b']),
            remote: orderNodes(_base, ['a']),
          ).text,
        ),
        ['a', 'c', 'b'],
      );
      // Sent to the back there: under the others here too.
      expect(
        ids(
          mergeWhiteboards(
            base: _base,
            local: _color(_base, 'a', '5'),
            remote: orderNodes(_base, ['c'], front: false),
          ).text,
        ),
        ['c', 'a', 'b'],
      );
    }, testOn: 'vm');

    test('a card that stays after a delete keeps the arrows it had', () {
      final kept = WhiteboardDocument.parse(
        mergeWhiteboards(
          base: _base,
          local: removeNode(_base, 'b'),
          remote: _color(_base, 'b', '4'),
        ).text!,
      );
      expect(kept.node('b')!.color, '4');
      expect(kept.edge('e1')?.toNode, 'b');
      // An arrow taken out by itself stays out.
      final apart = WhiteboardDocument.parse(
        mergeWhiteboards(
          base: _base,
          local: removeEdge(_base, 'e1'),
          remote: _color(_base, 'b', '4'),
        ).text!,
      );
      expect(apart.edges, isEmpty);
    }, testOn: 'vm');

    test('a card emptied here and rewritten there is the rewritten one', () {
      final empty = setNodeFields(_base, 'a', {'text': ''});
      final written = setNodeFields(_base, 'a', {'text': 'kept'});
      for (final (local, remote) in [(empty, written), (written, empty)]) {
        final result = mergeWhiteboards(
          base: _base,
          local: local,
          remote: remote,
        );
        expect(result.duplicated, isEmpty);
        expect(WhiteboardDocument.parse(result.text!).node('a')!.text, 'kept');
      }
    }, testOn: 'vm');

    test('what cannot be merged is refused, never thrown', () {
      final deep = _base.replaceFirst(
        '"nodes"',
        '"deep":${'[' * 100000}${']' * 100000},"nodes"',
      );
      final result = mergeWhiteboards(
        base: _base,
        local: _color(_base, 'a', '2'),
        remote: deep,
      );
      expect(result.merged, isFalse);
      expect(result.reason, isNotNull);
    }, testOn: 'vm');

    test(
      'a long whiteboard merges the same, on an isolate of its own',
      () async {
        var long = _base;
        long = setNodeFields(long, 'b', {'text': 'word ' * 5000});
        final local = _color(long, 'a', '2');
        final remote = _move(long, 'b', 7, 8);
        final aside = await mergeWhiteboardsAside(
          base: long,
          local: local,
          remote: remote,
        );
        expect(
          aside.text,
          mergeWhiteboards(base: long, local: local, remote: remote).text,
        );
        expect(aside.text, _move(local, 'b', 7, 8));
      },
      testOn: 'vm',
    );

    test('no pair of edits on two devices loses anything', () {
      // Each round is its own seed, so that one that fails can be run alone.
      for (var round = 0; round < 800; round++) {
        final base = _Device(_start, 'base', Random(round))..edit(6);
        final local = _Device(base.text, 'l$round', Random(round * 2 + 1))
          ..edit(1 + round % 9);
        final remote = _Device(base.text, 'r$round', Random(round * 3 + 2))
          ..edit(1 + round ~/ 9 % 9);
        _checkMerge('round $round', base.text, local.text, remote.text);
      }
    }, testOn: 'vm');
  });
}

/// What the merge promises, looked at in the files themselves.
void _checkMerge(String round, String base, String local, String remote) {
  final result = mergeWhiteboards(base: base, local: local, remote: remote);
  expect(result.merged, isTrue, reason: '$round: ${result.reason}');
  final b = WhiteboardDocument.parse(base);
  final l = WhiteboardDocument.parse(local);
  final r = WhiteboardDocument.parse(remote);
  final merged = WhiteboardDocument.parse(result.text!);
  expect(merged.hasRepeatedIds, isFalse, reason: round);
  final texts = {for (final node in merged.nodes) ?node.text};

  // Lines that both sides kept in one text are that text.
  bool isThere(String text, String? before) =>
      text.trim().isEmpty ||
      texts.contains(text) ||
      texts.any((candidate) {
        final lines = candidate.split('\n').toSet();
        final known = (before ?? '').split('\n').toSet();
        return text
            .split('\n')
            .every((line) => known.contains(line) || lines.contains(line));
      });

  for (final (side, other, name) in [(l, r, 'here'), (r, l, 'there')]) {
    for (final node in side.nodes) {
      final why = '$round: ${node.id}, $name';
      final was = b.node(node.id);
      final theirs = other.node(node.id);
      final changed = was == null || !sameJson(was.toJson(), node.toJson());
      if (node.text case final text?) {
        final wrote = was?.text != text;
        final left = theirs != null && theirs.text == text;
        if (wrote || left) {
          expect(isThere(text, was?.text), isTrue, reason: '$why: $text');
        }
      }
      if (was != null && theirs == null && changed) {
        expect(merged.node(node.id), isNotNull, reason: '$why was changed');
      }
      if (was == null) {
        // By its mark: the other device's card may have a new id.
        expect(
          merged.nodes.where((n) => n.extra['mark'] == node.extra['mark']),
          hasLength(1),
          reason: '$why was added',
        );
      }
      final now = merged.node(node.id);
      if (now == null || was == null || theirs == null) continue;
      final sides = [node, theirs];
      expect(
        sides.map((n) => (n.x, n.y)),
        contains((now.x, now.y)),
        reason: '$why is where neither put it',
      );
      expect(
        sides.map((n) => (n.width, n.height)),
        contains((now.width, now.height)),
        reason: '$why has a size neither gave it',
      );
      expect(
        sides.map((n) => (n.type, n.file, n.url, n.text == null)),
        contains((now.type, now.file, now.url, now.text == null)),
        reason: '$why is half one card and half another',
      );
      if (_source(b, node.id) == _source(other, node.id)) {
        expect(
          result.text,
          contains(_source(side, node.id)),
          reason: '$why kept its bytes',
        );
      }
    }
    for (final edge in side.edges) {
      if (b.edge(edge.id) != null) continue;
      final there = merged.edges.where((e) => e.label == edge.label);
      expect(there, hasLength(1), reason: '$round: the arrow ${edge.label}');
      for (final (end, now) in [
        (edge.fromNode, there.single.fromNode),
        (edge.toNode, there.single.toNode),
      ]) {
        expect(
          merged.node(now)?.extra['mark'],
          side.node(end)!.extra['mark'],
          reason: '$round: the arrow ${edge.label} joins $end',
        );
      }
    }
  }
  for (final edge in merged.edges) {
    expect(merged.node(edge.fromNode), isNotNull, reason: round);
    expect(merged.node(edge.toNode), isNotNull, reason: round);
  }
  final back = mergeWhiteboards(base: base, local: remote, remote: local);
  expect(
    {for (final node in WhiteboardDocument.parse(back.text!).nodes) ?node.text},
    texts,
    reason: '$round: the two directions keep the same texts',
  );
}

String _source(WhiteboardDocument document, String id) {
  final array = document.root.member('nodes')!.value as JsonSpannedArray;
  final span = array.items[document.nodeIndex(id)!];
  return document.text.substring(span.start, span.end);
}

/// A device that edits its copy of a whiteboard at random.
final class _Device {
  new(this.text, this.name, this.random);

  String text;
  final String name;
  final Random random;
  final Set<String> _counted = {};
  int _written = 0;

  /// A word no other device and no other edit writes.
  String get _word => '$name-${_written++}';

  void edit(int count) {
    for (var i = 0; i < count; i++) {
      _editOnce();
    }
  }

  void _editOnce() {
    final doc = WhiteboardDocument.parse(text);
    final cards = doc.nodes;
    final arrows = doc.edges;
    if (cards.length < 2) return _add();
    // Half the time the one just added, so that new cards are worked on too.
    final card = random.nextBool()
        ? cards.last
        : cards[random.nextInt(cards.length)];
    final other = cards[random.nextInt(cards.length)];
    final near = random.nextInt(900).toDouble();
    switch (random.nextInt(14)) {
      case 0 || 1:
        _add();
      case 2:
        text = removeNode(text, card.id);
      case 3:
        // One of the two alone, or both.
        text = moveNode(
          text,
          card.id,
          x: random.nextBool() ? near : card.x,
          y: near + 1,
        );
      case 4:
        text = resizeNode(
          text,
          card.id,
          width: near + 40,
          height: random.nextBool() ? near + 40 : card.height,
        );
      case 5:
        text = setNodeFields(text, card.id, {
          'color': random.nextBool() ? '${random.nextInt(6)}' : null,
        });
      case 6:
        text = orderNodes(text, [card.id], front: random.nextBool());
      case 7 || 8:
        if (card.type == 'text') _rewrite(card);
      case 9:
        if (card.type == 'text') {
          text = setNodeFields(text, card.id, {
            'type': 'file',
            'file': '$_word.md',
            'text': null,
          });
        }
      case 10:
        text = addEdge(
          text,
          WhiteboardEdge(
            id: _newId('edge'),
            fromNode: card.id,
            toNode: other.id,
            label: _word,
          ),
        );
      case 11:
        if (arrows.isEmpty) return;
        text = removeEdge(text, arrows[random.nextInt(arrows.length)].id);
      case 12:
        if (arrows.isEmpty) return;
        final arrow = arrows[random.nextInt(arrows.length)];
        text = setEdgeFields(
          text,
          arrow.id,
          random.nextBool() ? {'label': _word} : {'toNode': card.id},
        );
      case 13:
        text = setNodeFields(text, card.id, {
          'unknown-${random.nextInt(3)}': [
            null,
            _word,
            {'deep': random.nextInt(9)},
          ][random.nextInt(3)],
        });
    }
  }

  /// Now and then the id the other device takes as well; never one that was
  /// already a card or an arrow here.
  String _newId(String kind) {
    final counted = '$kind-${random.nextInt(2)}';
    return name != 'base' && random.nextBool() && _counted.add(counted)
        ? counted
        : newWhiteboardId(const {}, random: random);
  }

  void _add() {
    final type = ['text', 'text', 'file', 'link', 'group'][random.nextInt(5)];
    final word = _word;
    final place = random.nextInt(900).toDouble();
    text = addNode(
      text,
      WhiteboardNode(
        id: _newId('card'),
        type: type,
        text: type == 'text' ? 'one $word\ntwo $word\nthree $word' : null,
        file: type == 'file' ? '$word.md' : null,
        url: type == 'link' ? 'https://example.org/$word' : null,
        label: type == 'group' ? word : null,
        x: place,
        y: place,
        width: 100,
        height: 60,
        extra: {'mark': word},
      ),
    );
  }

  void _rewrite(WhiteboardNode card) {
    final lines = card.text!.split('\n');
    final next = switch (random.nextInt(4)) {
      0 => _word,
      1 => '',
      _ => (lines..[random.nextInt(lines.length)] = _word).join('\n'),
    };
    text = setNodeFields(text, card.id, {'text': next});
  }
}

WhiteboardNode _card(String id, String text) => WhiteboardNode(
  id: id,
  type: 'text',
  text: text,
  x: 600,
  y: 100,
  width: 80,
  height: 40,
);

/// Where every round starts: each kind of card, as Obsidian writes them, and
/// fields nobody here knows.
const _start = r'''
{
	"nodes":[
		{"id":"group","type":"group","label":"Area","x":-20,"y":-20,"width":900,"height":700,"mark":"0"},
		{"id":"text-a","type":"text","text":"one\ntwo\nthree\nfour\nfive","x":0,"y":0,"width":250,"height":60,"color":"1","mark":"1"},
		{"id":"text-b","type":"text","text":"alone","x":300,"y":0,"width":250,"height":60,"color":null,"mark":"2"},
		{"id":"note","type":"file","file":"Notes/One.md","subpath":"#Part","x":0,"y":200,"width":400.5,"height":4e2,"mark":"3"},
		{"id":"link","type":"link","url":"https://example.org","x":500,"y":200,"width":250,"height":60,"mark":"4"},
		{"id":"odd","type":"timer","seconds":[1, 2.50, null],"x":500,"y":400,"width":250,"height":60,"mark":"5"}
	],
	"edges":[
		{"id":"edge-a","fromNode":"text-a","fromSide":"right","toNode":"text-b","toSide":"left","label":"first"},
		{"id":"edge-b","fromNode":"note","toNode":"link","label":"second","toEnd":"none"}
	],
	"metadata":{"version":"1.0-1.0"}
}
''';
