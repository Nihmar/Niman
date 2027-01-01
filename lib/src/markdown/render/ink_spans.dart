/// Where a laid-out tree draws: its lines of text, its pictures — what a page
/// ends between, printed (`pdf_breaks.dart`) or turned (`read_pages.dart`).
library;

import 'package:flutter/rendering.dart';

/// The vertical spans [box] draws in: one per line of text, one per
/// picture, rule or formula, in [box]'s own coordinates.
///
/// A paragraph contributes one span per line it wrapped to: it is laid out
/// as one box, and a break inside it is what a page does anyway — as long
/// as the break falls between two of its lines, not through one.
List<(double, double)> inkSpansOf(RenderBox box) {
  final spans = <(double, double)>[];
  void visit(RenderObject node) {
    if (node is RenderParagraph) {
      _addLines(node, box, spans);
    } else if (node is RenderBox && node.hasSize && !_hasChildren(node)) {
      // A leaf box is drawn as one piece — a picture, a rule, a formula —
      // and a break through it is a break through the picture.
      final top = box.globalToLocal(node.localToGlobal(Offset.zero)).dy;
      spans.add((top, top + node.size.height));
    }
    node.visitChildren(visit);
  }

  visit(box);
  return spans;
}

/// Adds one span per line of [paragraph], in [box]'s coordinates.
void _addLines(
  RenderParagraph paragraph,
  RenderBox box,
  List<(double, double)> spans,
) {
  final characters = paragraph.text.toPlainText().length;
  if (characters == 0) return;
  final origin = box.globalToLocal(paragraph.localToGlobal(Offset.zero));
  final lines = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: characters),
  );
  for (final line in lines) {
    spans.add((origin.dy + line.top, origin.dy + line.bottom));
  }
}

/// Whether [node] draws anything of its own below it.
bool _hasChildren(RenderObject node) {
  var any = false;
  node.visitChildren((_) => any = true);
  return any;
}
