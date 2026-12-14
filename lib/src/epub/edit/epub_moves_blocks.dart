/// A chapter's Markdown as the reader draws it: its blocks, each with the
/// lines it covers and the text it is drawn as (#1536).
///
/// A highlight, a link or the reading position of a book names a line of the
/// chapter and the characters of the block that starts there, counted in the
/// text a selection of the read view reports: the leaves' inline text in
/// order, as the spans draw it. That text is not the Markdown source (escapes,
/// emphasis marks and link targets are not in it) and not quite
/// `ReadBlock.plainText` either, which is made for a quote: a footnote's
/// number and a picture's placeholder are in the drawn text and not there,
/// and a run of spaces is one there. Everything about moving a place is done
/// on this text.
///
/// Pure and run without a view: the reader's own scanner and parser, so an
/// isolate can do it.
library;

import 'package:niman/src/links/block_anchors.dart' show withoutTrailingBlockId;
import 'package:niman/src/links/parser.dart' show wikiDisplayText;
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline/link_references.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// What stands in the drawn text for a picture: the one character of the
/// placeholder a paragraph lays out for it, which a selection counts. Not
/// part of a passage's quote. A formula's placeholder is not counted: its
/// own widget holds the text a selection takes in its place.
const String drawnPlaceholder = '\uFFFC';

/// One block of a chapter as the reader draws it.
final class DrawnBlock {
  /// The block over lines `[startLine, endLine)`, drawn as [text].
  const new({
    required this.startLine,
    required this.endLine,
    required this.text,
    required this.source,
  });

  /// Its first line, counted from the chapter's first.
  final int startLine;

  /// One past its last line.
  final int endLine;

  /// What it is drawn as: the text a selection of it counts its characters
  /// in. Empty for a rule or an empty fence.
  final String text;

  /// Its lines of Markdown, for what has no text to tell it by.
  final String source;

  /// What makes two blocks the same one: their text, else their lines.
  String get key => text.isEmpty ? '\u0000$source' : text;
}

/// The blocks of [markdown], a chapter, as the reader draws them, in order;
/// the blank lines between them are in none.
List<DrawnBlock> drawnBlocksOf(String markdown) {
  final text = markdown.replaceAll('\r\n', '\n');
  final buffer = SourceBuffer.fromText(text);
  final parser = ReadParser();
  final lines = text.split('\n');
  return [
    for (final block in BlockScanner(buffer).index.blocks)
      if (block.kind != BlockKind.blank)
        DrawnBlock(
          startLine: block.startLine,
          endLine: block.endLine,
          text: drawnTextOf(parser.read(block, buffer)),
          source: lines
              .sublist(block.startLine, block.endLine.clamp(0, lines.length))
              .join('\n'),
        ),
  ];
}

/// What [read], a block, is drawn as: its leaves' text one after the other.
String drawnTextOf(ReadBlock read) {
  final out = StringBuffer();
  read.forEachLeaf((leaf) {
    final inline = leaf.inline;
    if (inline != null) {
      out.write(
        _drawn(_withoutBlockId(inline.nodes, leaf), read.footnoteNumbers),
      );
    } else if (leaf.rows.isNotEmpty) {
      for (final row in leaf.rows) {
        for (final cell in row) {
          out.write(_drawn(cell.nodes, read.footnoteNumbers));
        }
      }
    } else if (leaf.kind == BlockKind.fencedCode ||
        leaf.kind == BlockKind.indentedCode ||
        leaf.kind == BlockKind.html) {
      if (!leaf.drawsDiagram) out.write(leaf.code.join('\n'));
    }
  });
  return out.toString();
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
