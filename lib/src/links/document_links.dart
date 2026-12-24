/// The links of a note's text, read by the unified engine.
///
/// What a rename or a move rewrites, an export follows and a task shows is
/// what the index counts and the read view draws as a link: the block scan
/// says which blocks have inline text, and our inline parser reads them
/// (`noteReferencesOf`). A wikilink in indented code, an HTML block or an
/// HTML comment is none of those — it was one to the tokenizer this
/// replaces, and a rename rewrote the `[[Link]]` in a code sample (#1373).
library;

import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/block.dart' show blockHasInlineText;
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// All links in [text], in document order, with absolute offsets.
///
/// Skips what is not read as inline text — fenced and indented code, math
/// blocks, HTML blocks and comments, the frontmatter — and inline code, so
/// only links the user sees as links are returned. Markdown images
/// (`![alt](src)`) and embeds (`![[…]]`) are not links and are skipped;
/// [includeEmbeds] returns them too, marked so a caller that has to carry
/// them on a move (#507) can tell them apart.
///
/// A Markdown link is one written inline, `[text](href)`: a reference link
/// has its destination in a definition, which is no link of its own to
/// rewrite. A bare URL is no link either.
List<ParsedLink> parseLinks(String text, {bool includeEmbeds = false}) {
  // A link is a `[`, a wikilink two of them, an embed or an image a `!`
  // before one.
  if (!text.contains('[')) return const <ParsedLink>[];
  final buffer = SourceBuffer.fromText(text);
  final parser = ReadParser();
  // No definitions asked for: a reference link is skipped whatever they say.
  final scope = DocumentScope.ofLines(buffer, 0, const <int>[]);
  final out = <ParsedLink>[];
  for (final block in BlockScanner(buffer).index.blocks) {
    if (!blockHasInlineText(block.kind)) continue;
    if (!BlockParser.blockText(block, buffer).contains('[')) continue;
    final here = <ParsedLink>[];
    parser
        .read(block, buffer, scope: scope)
        .forEachInline(
          (inline) => _collect(inline, buffer, includeEmbeds, here),
        );
    here.sort((a, b) => a.start.compareTo(b.start));
    out.addAll(here);
  }
  return out;
}

/// The links of [inline], added to [out], without recursion.
void _collect(
  ReadInline inline,
  SourceBuffer buffer,
  bool includeEmbeds,
  List<ParsedLink> out,
) {
  final text = inline.text;
  // Where [from, to) of the text is in the note: the offsets a rewrite edits.
  (int, int) placed(int from, int to) {
    final first = inline.map.positionOf(from)!;
    final last = inline.map.positionOf(to - 1)!;
    return (
      buffer.offsetOfLine(first.line) + first.column,
      buffer.offsetOfLine(last.line) + last.column + 1,
    );
  }

  // The wikilink [node] is, which knows a separator a cell escapes: the
  // cell's text is read without the `\` before its `|`, the note has it.
  WikiRef wikiRef(WikiLinkNode node) {
    final pipe = text.indexOf('|', node.start);
    if (pipe == -1 || pipe >= node.end) return parseWikiRef(node.inner);
    final (:line, :column) = inline.map.positionOf(pipe)!;
    return parseWikiRef(
      node.inner,
      escapedPipe:
          column > 0 && buffer.lineAt(line).codeUnitAt(column - 1) == 0x5C,
    );
  }

  /// The link [node] is, its label at `[open, labelEnd)`, when its
  /// destination is written between the parentheses after it; null for a node
  /// that is no inline link: a reference, or one the parser made of something
  /// else.
  MarkdownLink? written(
    InlineNode node,
    int open,
    int labelEnd, {
    bool embed = false,
  }) {
    if (labelEnd + 1 >= node.end ||
        text.codeUnitAt(labelEnd) != 0x5D ||
        text.codeUnitAt(labelEnd + 1) != 0x28 ||
        text.codeUnitAt(node.end - 1) != 0x29) {
      return null;
    }
    final inside = text.substring(labelEnd + 2, node.end - 1);
    final (href, angled, title) = linkDestinationOf(inside);
    final from = labelEnd + 2 + inside.length - inside.trimLeft().length;
    final length = href.length + (angled ? 2 : 0);
    final (start, end) = placed(node.start, node.end);
    return MarkdownLink(
      start: start,
      end: end,
      text: text.substring(open, labelEnd).trim(),
      href: href,
      // `[text]()` names nothing, and has no destination to place.
      hrefSpan: length == 0 ? null : placed(from, from + length),
      embed: embed,
      angled: angled,
      title: title,
    );
  }

  final stack = <InlineNode>[...inline.nodes.reversed];
  while (stack.isNotEmpty) {
    final node = stack.removeLast();
    switch (node) {
      case WikiLinkNode(embed: true):
        // `![[…]]`: shown rather than linked, a reference a move carries.
        final ref = wikiRef(node);
        if (!includeEmbeds || ref.target.isEmpty) continue;
        final (start, end) = placed(node.start, node.end);
        out.add(WikiLink(start: start, end: end, ref: ref, embed: true));
      case WikiLinkNode():
        final ref = wikiRef(node);
        // `[[]]`, `[[|]]` and `[[#]]` carry nothing to resolve or display.
        if (ref.target.isEmpty && ref.fragment == null && ref.alias == null) {
          continue;
        }
        final (start, end) = placed(node.start, node.end);
        out.add(WikiLink(start: start, end: end, ref: ref));
      case LinkNode(:final children, auto: false):
        final open = node.start + 1;
        final labelEnd = children.isEmpty ? open : children.last.end;
        if (written(node, open, labelEnd) case final link?) out.add(link);
        stack.addAll(children.reversed);
      case ImageNode(:final children):
        if (!includeEmbeds) continue;
        final open = node.start + 2;
        final labelEnd = children.isEmpty ? open : children.last.end;
        final image = written(node, open, labelEnd, embed: true);
        if (image != null) out.add(image);
      case InlineContainer(:final children):
        stack.addAll(children.reversed);
      case TextNode() ||
          CodeNode() ||
          HtmlNode() ||
          MathNode() ||
          TagNode() ||
          SoftBreakNode() ||
          HardBreakNode() ||
          FootnoteRefNode():
        break;
    }
  }
}
