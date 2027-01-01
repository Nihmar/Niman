/// What a book's paragraph is laid out with besides its words, and the way
/// back to these: an indent before them, and the places inside them a line
/// may end. Neither is among the characters a selection reports or a mark
/// names (`drawnTextOf`).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';

/// A paragraph's text with more in it than its words.
final class ProseSpan extends TextSpan {
  /// [children] in [style], the first line starting [indent] in when it is
  /// given: before the text's scaler, which scales the room as it does the
  /// words. [softened] when soft hyphens were added to them.
  new({
    required List<InlineSpan> children,
    this.softened = false,
    double? indent,
    super.style,
  }) : indented = indent != null,
       super(
         children: [
           if (indent != null) WidgetSpan(child: SizedBox(width: indent)),
           ...children,
         ],
       );

  /// Whether an indent comes before the words.
  final bool indented;

  /// Whether every soft hyphen in it was added to the words.
  final bool softened;

  /// The one [paragraph] draws, if any: `Text.rich` puts the span it is given
  /// under one of its own.
  static ProseSpan? of(RenderParagraph paragraph) => switch (paragraph.text) {
    final ProseSpan span => span,
    TextSpan(children: [final ProseSpan span]) => span,
    _ => null,
  };
}

/// A laid out paragraph's text, counted as it is laid out and as it is read.
final class DrawnProse {
  /// The text of [paragraph].
  factory(RenderParagraph paragraph) {
    final span = ProseSpan.of(paragraph);
    final laid = paragraph.text.toPlainText();
    return DrawnProse._(
      paragraph,
      laid,
      (span?.indented ?? false) ? 1 : 0,
      (span?.softened ?? false)
          ? [for (final match in softHyphen.allMatches(laid)) match.start]
          : const [],
    );
  }

  new _(this.paragraph, this._laid, this._lead, this._soft);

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

  /// Where the soft hyphens added are laid out, in order.
  final List<int> _soft;

  /// Whether the text laid out is more than what is read.
  bool get hasExtras => _lead > 0 || _soft.isNotEmpty;

  /// How many characters are read.
  int get length => _laid.length - _lead - _soft.length;

  /// Where the characters read from [start] to [end] are laid out; the end
  /// excluded.
  TextSelection laidOut(int start, int end) => TextSelection(
    baseOffset: _laidAt(start),
    extentOffset: end <= start ? _laidAt(start) : _laidAt(end - 1) + 1,
  );

  int _laidAt(int read) {
    var at = read + _lead;
    for (final soft in _soft) {
      if (soft > at) break;
      at++;
    }
    return at;
  }

  /// Whether [selectable] is a piece of this paragraph's own text.
  bool holds(Selectable selectable) =>
      paragraph.selectableBelongsToParagraph(selectable);
}

/// The characters read of a block from [start] to [end], where a selection
/// counts them in what [paragraphs], the block's, lay out; [texts] are the
/// pieces of text it is told by, a list for each of its texts.
///
/// A selection counts the pieces' own characters, and a placeholder in one
/// case alone: from the start of a text, when it begins before anything else
/// interrupts the words.
({int start, int end}) readRangeOf(
  List<DrawnProse> paragraphs,
  Iterable<List<Selectable>> texts,
  int start,
  int end,
) {
  if (!paragraphs.any((paragraph) => paragraph.hasExtras)) {
    return (start: start, end: end);
  }
  int? lead;
  // How many characters the pieces so far have, and where among them the
  // soft hyphens added are.
  var before = 0;
  final soft = <int>[];
  for (final pieces in texts) {
    DrawnProse? prose;
    // Where in the prose the next of its pieces starts.
    var at = 0;
    for (final piece in pieces) {
      if (prose == null) {
        for (final paragraph in paragraphs) {
          if (paragraph.holds(piece)) prose = paragraph;
        }
      }
      if (prose != null && prose.holds(piece)) {
        while (at < prose._laid.length && prose._laid[at] == _placeholder) {
          at++;
        }
        final to = at + piece.contentLength;
        soft.addAll([
          for (final hyphen in prose._soft)
            if (hyphen >= at && hyphen < to) before + hyphen - at,
        ]);
        at = to;
      }
      before += piece.contentLength;
      if (lead == null && piece.value.hasSelection) {
        lead = identical(piece, pieces.first) ? prose?._lead ?? 0 : 0;
      }
    }
  }
  final from = start - (lead ?? 0);
  final to = end - (lead ?? 0);
  return (
    start: from - soft.where((at) => at < from).length,
    end: to - soft.where((at) => at < to).length,
  );
}

/// [text], selected in [paragraphs], as it is read: without the soft hyphens
/// added to it. The indent is no text a selection gives.
String readTextOf(List<DrawnProse> paragraphs, String text) =>
    paragraphs.any((paragraph) => paragraph._soft.isNotEmpty)
    ? text.replaceAll(softHyphen, '')
    : text;

/// What stands in a text for a widget in it.
const String _placeholder = '\uFFFC';
