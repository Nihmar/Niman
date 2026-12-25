// The texts a merge kept twice (#1616): seen from the file alone, and settled
// with their arrows.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';

final String _base = jsonEncode({
  'nodes': [
    for (final (at, id) in ['a', 'b', 'c'].indexed)
      {
        'id': id,
        'type': 'text',
        'text': id,
        'x': at * 300,
        'y': 0,
        'width': 200,
        'height': 100,
        if (id == 'a') 'mine': 'kept',
      },
  ],
  'edges': [
    {'id': 'e', 'fromNode': 'a', 'toNode': 'b'},
  ],
});

/// `a` rewritten in two ways, with an arrow from its copy to `c` and one
/// between the two: the file and the id of the copy.
(String, String) _twice() {
  final merge = mergeWhiteboards(
    base: _base,
    local: setNodeFields(_base, 'a', {'text': 'left way'}),
    remote: setNodeFields(_base, 'a', {'text': 'right way'}),
  );
  final copy = merge.duplicated.single.copyId;
  var text = merge.text!;
  for (final (id, from, to) in [('f', copy, 'c'), ('g', 'a', copy)]) {
    text = addEdge(text, WhiteboardEdge(id: id, fromNode: from, toNode: to));
  }
  return (text, copy);
}

WhiteboardDocument _settle(String text, String copy, WhiteboardTextChoice to) =>
    WhiteboardDocument.parse(settleWhiteboardTexts(text, {copy: to}));

List<(String, String, String)> _arrows(WhiteboardDocument document) => [
  for (final edge in document.edges) (edge.id, edge.fromNode, edge.toNode),
];

void main() {
  test('the file alone says which two are one card', () {
    final (text, copy) = _twice();
    final twice = whiteboardTextsTwice(WhiteboardDocument.parse(text));
    expect([for (final t in twice) (t.card.id, t.copy.id)], [('a', copy)]);
    // The other device makes the same copy.
    expect(_twice().$2, copy);
    // Rewritten by hand it is still to settle; as a note it is not.
    String changed(Map<String, Object?> fields) =>
        setNodeFields(text, copy, fields);
    int count(String text) =>
        whiteboardTextsTwice(WhiteboardDocument.parse(text)).length;
    expect(count(changed({'text': 'another'})), 1);
    expect(count(changed({'type': 'file', 'file': 'A.md', 'text': null})), 0);
    expect(count(removeNode(text, 'a')), 0);
    expect(count(_base), 0);
  });

  test('one text kept: the other card goes, its arrows come', () {
    final (text, copy) = _twice();
    for (final (choice, kept) in [
      (WhiteboardTextChoice.first, 'left way'),
      (WhiteboardTextChoice.second, 'right way'),
    ]) {
      final document = _settle(text, copy, choice);
      expect([for (final n in document.nodes) n.id], ['a', 'b', 'c']);
      final card = document.node('a')!;
      expect((card.text, card.x, card.extra['mine']), (kept, 0, 'kept'));
      // The arrow between the two went with the choice.
      expect(_arrows(document), [('e', 'a', 'b'), ('f', 'a', 'c')]);
      expect(whiteboardTextsTwice(document), isEmpty);
    }
  });

  test('both kept are two cards, and nothing is asked again', () {
    final (text, copy) = _twice();
    final document = _settle(text, copy, WhiteboardTextChoice.both);
    expect(document.nodes, hasLength(4));
    expect(document.node(copy), isNull);
    expect(whiteboardTextsTwice(document), isEmpty);
    final other = document.nodes.firstWhere((n) => n.text == 'right way').id;
    expect(_arrows(document), [
      ('e', 'a', 'b'),
      ('f', other, 'c'),
      ('g', 'a', other),
    ]);
  });

  test('a card that became a note takes the text back when it is chosen', () {
    final note = setNodeFields(_base, 'a', {
      'type': 'file',
      'file': 'A.md',
      'text': null,
    });
    final written = setNodeFields(_base, 'a', {'text': 'written'});
    for (final ours in [true, false]) {
      final merge = mergeWhiteboards(
        base: _base,
        local: ours ? written : note,
        remote: ours ? note : written,
      );
      final conflict = merge.duplicated.single;
      expect(conflict.copyIsOurs, ours);
      final card = _settle(
        merge.text!,
        conflict.copyId,
        WhiteboardTextChoice.second,
      ).node('a')!;
      expect((card.type, card.text, card.file), ('text', 'written', null));
    }
  });

  test('a copy rewritten twice in its turn is settled in one go', () {
    final (text, copy) = _twice();
    final merge = mergeWhiteboards(
      base: text,
      local: setNodeFields(text, copy, {'text': 'right one'}),
      remote: setNodeFields(text, copy, {'text': 'right two'}),
    );
    final again = merge.duplicated.single.copyId;
    final document = WhiteboardDocument.parse(
      settleWhiteboardTexts(merge.text!, {
        copy: WhiteboardTextChoice.second,
        again: WhiteboardTextChoice.second,
      }),
    );
    expect(document.nodes, hasLength(3));
    expect(document.node('a')!.text, 'right two');
  });
}
