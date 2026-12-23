/// The text a block is drawn as, told from the block alone: what a selection
/// of the read view counts its characters in, and what it copies, for the
/// blocks no frame has built.
library;

import 'package:niman/src/links/block_anchors.dart' show withoutTrailingBlockId;
import 'package:niman/src/links/parser.dart' show wikiDisplayText;
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_node.dart';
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

/// [read], a block, as it is copied: its text as it is drawn, a paragraph
/// under another on a line of its own, and what stands beside another — an
/// item by its number, a row's cells — after a tab. Pictures and formulas
/// leave nothing in it.
String copiedTextOf(ReadBlock read) =>
    // A definition's blocks are drawn with the footnotes.
    read.block.footnote != 0 ? '' : (_Copied(read)..add(read.node, 0)).text;

/// How many containers inside one another have their own mark drawn: past
/// it a block is drawn as its blocks alone (`BlockView`).
const int drawnNesting = 8;

/// The writing of [copiedTextOf].
final class _Copied {
  new(this._read);

  final ReadBlock _read;
  final StringBuffer _out = StringBuffer();

  /// What comes before the next text: it is under the last one, or beside it.
  String _between = '\n';

  String get text => _out.toString();

  void _write(String drawn) {
    final text = drawn.replaceAll(drawnPlaceholder, '');
    if (text.isNotEmpty) {
      if (_out.isNotEmpty) _out.write(_between);
      _out.write(text);
    }
    _between = '\n';
  }

  /// Writes [node], [nesting] containers deep.
  void add(BlockNode node, int nesting) {
    void all(List<BlockNode> nodes, int nesting) {
      for (final child in nodes) {
        add(child, nesting);
      }
    }

    switch (node) {
      case QuoteNode(:final children, :final callout):
        if (callout != null && nesting < drawnNesting) {
          final title = _read.titleOf(node);
          _write(title == null ? callout.title : _drawn(title.nodes, _numbers));
        }
        all(children, nesting + 1);
      case ListNode(:final items):
        all(items, nesting);
      case ItemNode(:final children):
        if (node.ordered &&
            _read.taskOf(node) == null &&
            nesting < drawnNesting) {
          _write('${node.ordinal}${node.delimiter}');
          _between = '\t';
        }
        all(children, nesting + 1);
      case ColumnsNode(:final columns):
        all(columns, nesting);
      case ColumnNode(:final children):
        all(children, nesting);
      case FootnoteNode():
        break;
      case LeafNode():
        _leaf(_read.leaf(node));
    }
  }

  void _leaf(ReadLeaf leaf) {
    if (leaf.rows.isEmpty) {
      final text = _drawnLeaf(leaf, _numbers);
      // The underline of a heading over one is an empty row of it.
      final underlined =
          leaf.node.kind == BlockKind.heading && leaf.lines.length > 1;
      return _write(underlined && text.isNotEmpty ? '$text\n' : text);
    }
    for (final row in leaf.rows) {
      for (final cell in row) {
        final text = _drawn(cell.nodes, _numbers);
        if (text.isEmpty) continue;
        _write(text);
        _between = '\t';
      }
      _between = '\n';
    }
  }

  Map<String, int> get _numbers => _read.footnoteNumbers;
}
