/// The hyphens of the lines that end inside a word: the engine ends a line
/// at a soft hyphen, and draws nothing there.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';

/// Draws a hyphen after each line of [child], a text, that ends at a soft
/// hyphen. It hangs out of the text, in the margin, where it takes no room.
final class LineHyphens extends SingleChildRenderObjectWidget {
  /// The hyphens of [child].
  const new({required super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => RenderLineHyphens();
}

/// The render object of [LineHyphens].
final class RenderLineHyphens extends RenderProxyBox {
  /// The hyphens, where they are drawn; found once for each layout.
  List<({TextPainter hyphen, Offset at})>? _hyphens;

  /// How many hyphens are drawn.
  int get count => (_hyphens ??= _find()).length;

  @override
  void performLayout() {
    super.performLayout();
    _drop();
  }

  @override
  void dispose() {
    _drop();
    super.dispose();
  }

  void _drop() {
    for (final (:hyphen, at: _)
        in _hyphens ?? const <({TextPainter hyphen, Offset at})>[]) {
      hyphen.dispose();
    }
    _hyphens = null;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    for (final (:hyphen, :at) in _hyphens ??= _find()) {
      hyphen.paint(context.canvas, offset + at);
    }
  }

  static RenderParagraph? _paragraphIn(RenderObject? node) {
    if (node is RenderParagraph?) return node;
    RenderParagraph? found;
    node.visitChildren((child) => found ??= _paragraphIn(child));
    return found;
  }

  List<({TextPainter hyphen, Offset at})> _find() {
    final paragraph = _paragraphIn(child);
    if (paragraph == null) return const [];
    final text = paragraph.text.toPlainText();
    if (!text.contains(softHyphen)) return const [];
    final out = <({TextPainter hyphen, Offset at})>[];
    final transform = paragraph.getTransformTo(this);
    // A box for each line and each style in it: the last one of a line says
    // where the line is.
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    for (var at = 0; at < boxes.length; at++) {
      final box = boxes[at];
      if (at + 1 < boxes.length && boxes[at + 1].top < box.bottom) continue;
      final middle = (box.top + box.bottom) / 2;
      final end = paragraph
          .getPositionForOffset(Offset(paragraph.size.width * 2, middle))
          .offset;
      final soft = end < text.length && text[end] == softHyphen
          ? end
          : end > 0 && text[end - 1] == softHyphen
          ? end - 1
          : null;
      if (soft == null || soft == 0) continue;
      final hyphen = TextPainter(
        text: TextSpan(
          text: '-',
          style: paragraph.text
              .getSpanForPosition(TextPosition(offset: soft - 1))
              ?.style,
        ),
        textDirection: TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout();
      final own = hyphen
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          )
          .first;
      out.add((
        hyphen: hyphen,
        at: MatrixUtils.transformPoint(
          transform,
          Offset(box.right, box.bottom - own.bottom),
        ),
      ));
    }
    return out;
  }
}
