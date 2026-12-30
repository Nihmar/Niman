/// What a book's paragraph is drawn with besides its words, and the way back
/// to these: an indent at its start is a placeholder in the text laid out,
/// and it is none of the characters a selection reports or a mark names
/// (`drawnTextOf`).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A paragraph's text with an indent before it.
final class ProseSpan extends TextSpan {
  /// [children] in [style], the first line starting [indent] in: before the
  /// text's scaler, which scales the room as it does the words.
  new({required List<InlineSpan> children, required double indent, super.style})
    : super(
        children: [
          WidgetSpan(child: SizedBox(width: indent)),
          ...children,
        ],
      );
}

/// A laid out paragraph's text, counted as it is laid out and as it is read.
final class DrawnProse {
  /// The text of [paragraph].
  new(this.paragraph)
    : _laid = paragraph.text.toPlainText(),
      _lead = _isProse(paragraph) ? 1 : 0;

  /// The paragraphs under [root], in the order their text is read.
  static List<DrawnProse> under(RenderObject root) {
    final out = <DrawnProse>[];
    void visit(RenderObject node) {
      if (node is RenderParagraph) {
        out.add(DrawnProse(node));
        return;
      }
      node.visitChildren(visit);
    }

    visit(root);
    return out;
  }

  /// The paragraph.
  final RenderParagraph paragraph;

  final String _laid;
  final int _lead;

  /// `Text.rich` puts the span it is given under one of its own.
  static bool _isProse(RenderParagraph paragraph) => switch (paragraph.text) {
    ProseSpan() => true,
    TextSpan(children: [ProseSpan()]) => true,
    _ => false,
  };

  /// Whether the text laid out is more than what is read.
  bool get hasExtras => _lead > 0;

  /// How many characters are read.
  int get length => _laid.length - _lead;

  /// Where the characters read from [start] to [end] are laid out; the end
  /// excluded, and not before [start].
  TextSelection laidOut(int start, int end) =>
      TextSelection(baseOffset: start + _lead, extentOffset: end + _lead);

  /// Whether [selectable] is a piece of this paragraph's own text.
  bool holds(Selectable selectable) =>
      paragraph.selectableBelongsToParagraph(selectable);
}

/// The characters read of a block from [start] to [end], where a selection
/// counts them in what [paragraphs], the block's, lay out; [texts] are the
/// pieces of text it is told by, a list for each of its texts.
///
/// A selection counts a placeholder in one case alone: from the start of a
/// text, when it begins before anything else interrupts the words.
({int start, int end}) readRangeOf(
  List<DrawnProse> paragraphs,
  Iterable<List<Selectable>> texts,
  int start,
  int end,
) {
  if (!paragraphs.any((paragraph) => paragraph.hasExtras)) {
    return (start: start, end: end);
  }
  for (final pieces in texts) {
    final first = pieces.indexWhere((piece) => piece.value.hasSelection);
    if (first == -1) continue;
    final lead =
        first == 0 &&
            paragraphs.any((text) => text.hasExtras && text.holds(pieces.first))
        ? 1
        : 0;
    return (start: start - lead, end: end - lead);
  }
  return (start: start, end: end);
}
