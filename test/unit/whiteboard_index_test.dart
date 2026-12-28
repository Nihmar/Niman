// The whiteboard's spatial index and surface helpers (#1609).
import 'dart:ui' show Color, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/whiteboard/whiteboard_content.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';

WhiteboardNode _node(
  String id,
  double x,
  double y, {
  double w = 100,
  double h = 60,
}) => WhiteboardNode(
  id: id,
  type: 'text',
  text: id,
  x: x,
  y: y,
  width: w,
  height: h,
);

void main() {
  test('the index returns only the cards the viewport meets, once each', () {
    final index = WhiteboardIndex([
      _node('a', 0, 0),
      _node('b', 600, 0),
      _node('c', 1200, 600),
      _node('group', -100, -100, w: 2000, h: 1200),
    ]);
    expect(
      index
          .visible(const Rect.fromLTWH(0, 0, 500, 400))
          .map((n) => n.id)
          .toSet(),
      {'a', 'group'},
    );
    expect(
      index
          .visible(const Rect.fromLTWH(500, 0, 200, 200))
          .map((n) => n.id)
          .toSet(),
      {'b', 'group'},
    );
    expect(
      index
          .visible(const Rect.fromLTWH(1000, 500, 400, 400))
          .map((n) => n.id)
          .toSet(),
      {'c', 'group'},
    );
    expect(index.visible(const Rect.fromLTWH(5000, 5000, 10, 10)), isEmpty);
  });

  test('a card at a coordinate past any whiteboard is a card like others', () {
    final index = WhiteboardIndex([
      _node('near', 0, 0),
      _node('far', 1e30, -1e30),
      _node('endless', 0, 0, w: double.infinity),
    ]);
    expect(
      index.visible(const Rect.fromLTWH(0, 0, 500, 400)).map((n) => n.id),
      unorderedEquals(['near', 'endless']),
    );
    expect(
      index.visible(const Rect.fromLTRB(9e29, -2e30, 2e30, 0)).map((n) => n.id),
      contains('far'),
    );
  });

  test('two cards with the same id are both found', () {
    final index = WhiteboardIndex([
      _node('a', 0, 0),
      _node('a', 200, 0),
      _node('a', -100, -100, w: 9000, h: 9000),
    ]);
    expect(index.visible(const Rect.fromLTWH(0, 0, 500, 400)), hasLength(3));
  });

  test('the colours are the six presets and #RRGGBB', () {
    expect(whiteboardColor('1'), isNotNull);
    expect(whiteboardColor('6'), isNotNull);
    expect(whiteboardColor('#12ab34'), const Color(0xFF12AB34));
    expect(whiteboardColor('99'), isNull);
    expect(whiteboardColor('nope'), isNull);
    expect(whiteboardColor(null), isNull);
  });

  test('a new whiteboard is empty JSON Canvas', () {
    final doc = WhiteboardDocument.parse(emptyWhiteboardText);
    expect(doc.nodes, isEmpty);
    expect(doc.edges, isEmpty);
  });
}
