/// The text a block is drawn as, told from the block alone: what a selection
/// of the read view counts its characters in, and what it copies, for the
/// blocks no frame has built.
library;

import 'package:niman/src/links/block_anchors.dart' show withoutTrailingBlockId;
import 'package:niman/src/links/parser.dart' show wikiDisplayText;
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline/link_references.dart';
import 'package:niman/src/markdown/read_block.dart';

/// What stands in the drawn text for a picture: the one character of the
/// placeholder a paragraph lays out for it, which a selection counts. Not
/// part of a passage's quote. A formula's placeholder is not counted: its
/// own widget holds the text a selection takes in its place.
const String drawnPlaceholder = '\uFFFC';

/// What [read], a block, is drawn as: its leaves' text one after the other.
String drawnTextOf(ReadBlock read) {
  final out = StringBuffer();
  read.forEachLeaf((leaf) {
    for (final row in leaf.rows) {
      for (final cell in row) {
        out.write(_drawn(cell.nodes, read.footnoteNumbers));
      }
    }
    out.write(_drawnLeaf(leaf, read.footnoteNumbers));
  });
  return out.toString();
}

/// What [leaf] is drawn as, a table's cells apart.
String _drawnLeaf(ReadLeaf leaf, Map<String, int> numbers) {
  final inline = leaf.inline;
  if (inline != null) {
    return _drawn(_withoutBlockId(inline.nodes, leaf), numbers);
  }
  final code =
      leaf.kind == BlockKind.fencedCode ||
      leaf.kind == BlockKind.indentedCode ||
      leaf.kind == BlockKind.html;
  return code && !leaf.drawsDiagram ? leaf.code.join('\n') : '';
}

/// A paragraph's or a heading's ` ^id` at its end is not drawn.
List<InlineNode> _withoutBlockId(List<InlineNode> nodes, ReadLeaf leaf) {
  if (leaf.kind != BlockKind.paragraph && leaf.kind != BlockKind.heading) {
    return nodes;
  }
  if (nodes.isEmpty || nodes.last is! TextNode) return nodes;
  final last = nodes.last as TextNode;
  final shown = withoutTrailingBlockId(last.text);
  if (shown == last.text) return nodes;
  return [
    ...nodes.take(nodes.length - 1),
    if (shown.isNotEmpty)
      TextNode(shown, start: last.start, end: last.start + shown.length),
  ];
}

/// [nodes] as the spans draw them (`InlineSpans.of`), only their text.
String _drawn(List<InlineNode> nodes, Map<String, int> numbers) {
  final out = StringBuffer();
  final stack = <InlineNode>[...nodes.reversed];
  while (stack.isNotEmpty) {
    final node = stack.removeLast();
    switch (node) {
      case ImageNode():
        out.write(drawnPlaceholder);
      case InlineContainer(:final children):
        stack.addAll(children.reversed);
      case TextNode(:final text):
        out.write(text);
      case CodeNode(:final code):
        out.write(code);
      case HtmlNode(:final html) when html.startsWith('<!--'):
        break;
      case HtmlNode(:final html):
        out.write(html);
      case SoftBreakNode() || HardBreakNode():
        out.write('\n');
      case FootnoteRefNode(:final label):
        out.write('${numbers[LinkReferences.normalize(label)] ?? label}');
      case MathNode():
        break;
      case WikiLinkNode(:final inner, :final embed):
        out.write(embed ? drawnPlaceholder : wikiDisplayText(inner));
      case TagNode(:final name):
        out.write('#$name');
    }
  }
  return out.toString();
}
