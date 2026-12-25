/// The scenes of a Manuscript laid out on a new whiteboard (#1619): a picture
/// of the book at that moment, never read back into it.
library;

import 'dart:math' as math;

import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/whiteboard/whiteboard_content.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';

// Whole steps of the whiteboard's grid of 32.
const double _cardWidth = 256;
const double _cardHeight = 160;
const double _pad = 32;
const double _head = 64;
const double _gap = 64;

/// How many chapters are side by side before the next go under them.
const int _acrossMost = 6;

/// The text of a whiteboard with the scenes of [book] by chapter: a group for
/// each chapter with its scenes one under the other, six chapters to a row,
/// and a group around the chapters of a part.
///
/// [notes] is the note each scene links to (`scenesOf`). A scene that names no
/// note is a text card with its link. The writer's own lines are left out.
String whiteboardOfManuscript(
  Manuscript book,
  Map<ManuscriptLine, ResolvedNote?> notes,
) {
  final taken = <String>{};
  String id() {
    final made = newWhiteboardId(taken);
    taken.add(made);
    return made;
  }

  WhiteboardNode group(String name, double x, double y, double w, double h) =>
      WhiteboardNode(
        id: id(),
        type: 'group',
        x: x,
        y: y,
        width: w,
        height: h,
        label: name,
      );

  // Under what they hold: a group is drawn before its cards.
  final parts = <WhiteboardNode>[];
  final chapters = <WhiteboardNode>[];
  final cards = <WhiteboardNode>[];

  /// Lays [some] out from [left], [top], and says where they end.
  ({double right, double bottom}) lay(
    List<ManuscriptChapter> some,
    double left,
    double top,
  ) {
    var right = left;
    var bottom = top;
    for (var from = 0; from < some.length; from += _acrossMost) {
      final y = from == 0 ? top : bottom + _gap;
      for (final (at, chapter) in some.skip(from).take(_acrossMost).indexed) {
        final x = left + at * (_cardWidth + 2 * _pad + _gap);
        final scenes = [...chapter.scenes];
        for (final (row, scene) in scenes.indexed) {
          final path = notes[scene]?.note.path;
          cards.add(
            WhiteboardNode(
              id: id(),
              type: path == null ? 'text' : 'file',
              text: path == null ? scene.text : null,
              file: path,
              x: x + _pad,
              y: y + _head + row * (_cardHeight + _pad),
              width: _cardWidth,
              height: _cardHeight,
            ),
          );
        }
        // A chapter with no scene has the room for one.
        final height =
            _head + math.max(1, scenes.length) * (_cardHeight + _pad);
        const width = _cardWidth + 2 * _pad;
        chapters.add(group(chapter.name, x, y, width, height));
        right = math.max(right, x + width);
        bottom = math.max(bottom, y + height);
      }
    }
    return (right: right, bottom: bottom);
  }

  var top = 0.0;
  for (var part = -1; part < book.parts.length; part++) {
    final its = [
      for (final chapter in book.chapters)
        if (chapter.part == part) chapter,
    ];
    if (its.isEmpty) continue;
    if (part < 0) {
      top = lay(its, 0, top).bottom + _gap;
      continue;
    }
    final (:right, :bottom) = lay(its, _pad, top + _head);
    parts.add(
      group(book.parts[part].name, 0, top, right + _pad, bottom + _pad - top),
    );
    top = bottom + _pad + _gap;
  }
  return addItems(
    emptyWhiteboardText,
    nodes: [...parts, ...chapters, ...cards],
  );
}
