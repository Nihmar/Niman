/// What block a line starts, and whether it goes on with the block the scan
/// has open: the block-level half of the scan's rules, over what
/// `line_rules.dart` reads each line as.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/footnote_syntax.dart';
import 'package:niman/src/markdown/line_read.dart';
import 'package:niman/src/markdown/line_rules.dart';
import 'package:niman/src/markdown/line_state.dart';
import 'package:niman/src/markdown/line_syntax.dart';

/// The blocks the scan makes of the lines [LineRules] reads.
final class BlockRules {
  /// Block rules over what [_lines] says each line is.
  new(this._lines);

  final LineRules _lines;

  /// The block that starts on [line], one line long: the builder extends it.
  ///
  /// [previous] is the last non-blank block before it, which an ordered item
  /// counts on from.
  Block blockStarting(
    int line,
    Block? previous, {
    Iterable<Block> behind = const <Block>[],
  }) {
    final read = _lines.read(line);
    final kind = read.kind;
    final text = _lines.lineText(line);
    // The depths *on* the line, not the ones entering it: a quote's first
    // line has no quote before its own `>`, and the state entering a marker
    // line describes the item before it — a block that took its depth from
    // there was drawn at the previous item's indent (device report,
    // 2026-09-21).
    final listDepth = read.items.length - 1;
    return Block(
      kind: kind,
      startLine: line,
      endLine: line + 1,
      quoteDepth: read.quoteDepth,
      listDepth: listDepth,
      // An ordered list counts from its first item on, wherever the list
      // starts; a list written `1. 1. 1.` renders 1, 2, 3, which is CommonMark
      // and what the preview draws. The count lives here because this is where
      // the *list* is still visible: a block knows only its own item.
      listOrdinal: kind == BlockKind.listItem
          ? ordinalOf(
              line,
              listDepth,
              read.quoteDepth,
              previous,
              footnote: read.footnote,
              behind: behind,
            )
          : 0,
      // An ATX heading's: a setext one starts as its paragraph, and is
      // made a heading when its underline goes on with it. Read past the
      // indent the kind was already decided with: a heading in an item
      // stands up to three spaces past the item's content, more than three
      // from the margin.
      headingLevel: kind == BlockKind.heading
          ? LineSyntax.headingMarkerOf(text)?.$2 ?? 0
          : 0,
      fenceInfo: kind == BlockKind.fencedCode ? _fenceInfo(read.text) : null,
      entering: _lines.entering(line),
      footnote: read.footnote,
      definition: read.definition == Block.opensDefinition
          ? Block.opensDefinition
          : 0,
      reach: read.reach,
      divRole: read.divRole,
      divDepth: read.divDepth,
    );
  }

  /// Whether [line], a line of a quote block, opens a fenced div behind its
  /// `>`: three colons, after the one quote mark and the spaces round it
  /// (#1048). The quote's content is read again only for the quotes that
  /// have such a line. No allocation: a quote line is read once per scan.
  bool quoteLineHoldsFence(int line) {
    final text = _lines.lineText(line);
    var at = 0;
    while (at < text.length && _isBlank(text.codeUnitAt(at))) {
      at++;
    }
    if (at < text.length && text.codeUnitAt(at) == 0x3E) {
      at++;
      while (at < text.length && _isBlank(text.codeUnitAt(at))) {
        at++;
      }
    }
    return text.startsWith(':::', at);
  }

  static bool _isBlank(int unit) => unit == 0x20 || unit == 0x09;

  /// Whether line [end] belongs to [open], the block the scan has open.
  ///
  /// A block goes on only in the container it is in: a line read with what
  /// was open there before it (`LineRead.carried`) — a fence in an item ends
  /// when its list does, and the fence the next line opens is another.
  bool mergesInto(Block open, int end) {
    final read = _lines.read(end);
    final entering = _lines.entering(end);
    // A footnote definition's line starts a block, and nothing goes on
    // into it from outside or out of it.
    if (read.footnote == Block.opensFootnote ||
        (open.footnote == 0) != (read.footnote == 0)) {
      return false;
    }
    // A link reference definition starts a block, and its lines are the
    // ones its first line read.
    if (read.definition == Block.opensDefinition) return false;
    if (entering.definition > 0) return true;
    // What goes on with definitions is their paragraph's text, but a block
    // of its own: the definitions draw nothing, the text after them is
    // what the paragraph — or the heading it makes — says.
    if (entering.definitionsOnly) return false;
    switch (open.kind) {
      case BlockKind.heading:
      case BlockKind.thematicBreak:
      case BlockKind.div:
        // An ATX heading is its own line, and a setext one ends with its
        // underline: nothing goes on with either, nor with a div's fence
        // line, a block a line.
        return false;
      case BlockKind.listItem:
        // A lazy line of a quote its marker line opened (`- > q` / `   r`)
        // goes on in the item's block: it needs the paragraph the quote
        // holds, which a quote block begun on it would not have. A line with
        // its own `>` starts a quote block, drawn with its bar. A quote open
        // below an item's block is one the marker line opened — a later one
        // has a block of its own, the open one.
        if (read.walk.quote != null) {
          return LineSyntax.quoteDepth(read.text) == 0;
        }
        return _continues(read, entering) || underlineLevel(open, end) > 0;
      case BlockKind.paragraph:
        // Paragraph text goes on with the paragraph — an item's block is its
        // first one — indented into it or lazily, which keeps a wrapped item
        // whole. A setext underline goes on with the paragraph it heads
        // ([underlineLevel]), which the builder then makes a heading. A line
        // that opens a block of its own — a marker, a heading, a rule, a
        // fence, a quote — does not: taking any line without a marker
        // swallowed `# Heading` under a list into the item's text.
        return _continues(read, entering) || underlineLevel(open, end) > 0;
      case BlockKind.quote:
        // The quote's line, by its `>` or lazily.
        return read.walk.quote != null;
      case BlockKind.fencedCode:
        return read.kind == BlockKind.fencedCode &&
            read.carried &&
            entering.fence != null;
      case BlockKind.indentedCode:
        return read.kind == BlockKind.indentedCode &&
            read.carried &&
            entering.indentedCode;
      case BlockKind.html:
        return read.kind == BlockKind.html &&
            read.carried &&
            entering.html != null;
      case BlockKind.table:
        return read.kind == BlockKind.table && read.carried && entering.table;
      case BlockKind.frontmatter:
        return entering.frontmatter;
      case BlockKind.blank:
        return read.kind == BlockKind.blank;
      case BlockKind.math:
        // A display block runs while it is open, and the state entering the
        // line is the only thing that knows: the line that *closes* a block
        // starts with `$$` as much as the line that opens one does. Asking
        // the line instead of the state stitched two neighbouring formulas
        // into one block whose tex was both of them (#252).
        return read.carried && entering.math;
    }
  }

  /// Whether [read], a line entered in [entering], goes on with the
  /// paragraph open before it: paragraph text read with that paragraph
  /// still open — not over a table's delimiter row, a head the parser tries
  /// first, which ends the paragraph whether or not its cells fit.
  static bool _continues(LineRead read, LineState entering) {
    if (read.kind != BlockKind.paragraph ||
        !read.carried ||
        !entering.openParagraph) {
      return false;
    }
    return !read.heads;
  }

  /// The level of the setext heading [line] makes of [paragraph], the
  /// paragraph the scan has open, when it is its underline — or 0.
  ///
  /// A setext heading is a paragraph and the underline under it: the whole
  /// paragraph is the heading's text, as CommonMark and the export's
  /// `SetextHeaderWithIdSyntax` read it (#361). So what the line above is
  /// is asked of the block, not of its text: a table row, a quote, a list
  /// item's marker line are no paragraph, and none of them is headed.
  ///
  /// And the underline has to stand in the paragraph's own container, read
  /// there with the paragraph still open — in a quote it is the quote's
  /// reading that heads it.
  int underlineLevel(Block paragraph, int line) {
    final read = _lines.read(line);
    final entering = _lines.entering(line);
    // Definitions alone leave no text to head.
    if (!read.carried || !entering.openParagraph || entering.definitionsOnly) {
      return 0;
    }
    // A lazy line of a quote or an item underlines nothing: the paragraph's
    // text, whether its container is the note's or one read again.
    if (read.walk.lazy || _lines.lazyAt(line)) return 0;
    // A table's head is tried first: a line over a delimiter row ends the
    // paragraph, whether or not it is a table.
    if (read.heads) return 0;
    return LineSyntax.setextLevel(read.text);
  }

  /// Where the item starting at [line] sits in its list.
  ///
  /// A continuation of the list already in progress — the previous block was an
  /// item at the same indent, both written as ordered items with the same
  /// delimiter — keeps counting. Anything else starts a list, and starts it
  /// at the number the note wrote: `10.` then `2)` are two lists, the second
  /// from 2, as `cmark` reads them.
  int ordinalOf(
    int line,
    int listDepth,
    int quoteDepth,
    Block? previous, {
    int footnote = 0,
    Iterable<Block> behind = const <Block>[],
  }) {
    final text = _itemText(line, footnote);
    final written = LineSyntax.writtenOrdinal(text);
    // The same list is the same depth in the same quote and the same
    // footnote definition: an item after a quote's list is a list of its
    // own, not the quote's list counted on.
    final sibling = footnote == Block.opensFootnote
        ? null
        : siblingBefore(previous, behind, listDepth, quoteDepth, footnote);
    if (sibling != null &&
        sibling.listOrdinal > 0 &&
        written > 0 &&
        LineSyntax.writtenDelimiter(
              _itemText(sibling.startLine, sibling.footnote),
            ) ==
            LineSyntax.writtenDelimiter(text)) {
      return sibling.listOrdinal + 1;
    }
    return written;
  }

  /// The item an item at [listDepth] follows in its list: the last item at that
  /// depth, in the same quote and footnote, before it — whatever came between,
  /// as the item's own paragraphs, code and sublists do — or null when the
  /// list starts there. [previous] is the block just before; [behind] the ones
  /// before that, nearest first, read only as far as the previous item.
  ///
  /// The count lives with the list, not with the block before the item: a `1.`
  /// list whose second item has a paragraph after a blank line, or a sublist,
  /// goes on counting (`1. 1. 1.` is 1, 2, 3 whatever is inside).
  static Block? siblingBefore(
    Block? previous,
    Iterable<Block> behind,
    int listDepth,
    int quoteDepth,
    int footnote,
  ) {
    Iterable<Block> blocks() sync* {
      if (previous != null) yield previous;
      yield* behind;
    }

    return siblingWalk(blocks(), listDepth, quoteDepth, footnote).sibling;
  }

  /// [siblingBefore]'s walk over [blocks], nearest first, and how it ended:
  /// at the item before ([SiblingWalk.sibling]), at the list's start
  /// (`ended` with no sibling), or with the blocks given ([SiblingWalk.ended]
  /// false) — as far as [limit] blocks, past which it says
  /// [SiblingWalk.tooLong].
  ///
  /// What a rescan asks of the blocks it rebuilt and of the ones they
  /// replace, to see whether the items after them still count from the same
  /// item.
  static SiblingWalk siblingWalk(
    Iterable<Block> blocks,
    int listDepth,
    int quoteDepth,
    int footnote, {
    int limit = 1 << 30,
  }) {
    var read = 0;
    for (final block in blocks) {
      if (++read > limit) return const SiblingWalk(tooLong: true);
      if (block.kind == BlockKind.blank &&
          block.footnote != Block.opensFootnote) {
        continue;
      }
      if ((block.footnote == 0) != (footnote == 0)) {
        return const SiblingWalk(ended: true);
      }
      if (block.footnote == Block.opensFootnote) {
        return const SiblingWalk(ended: true);
      }
      // A shallower block is the item the list is in, or no list at all.
      if (block.listDepth < listDepth) {
        return const SiblingWalk(ended: true);
      }
      // Outside the quote the list is in, it is another list; a quote of its
      // own in the item is content of the item before.
      if (block.quoteDepth < quoteDepth) {
        return const SiblingWalk(ended: true);
      }
      if (block.quoteDepth > quoteDepth) continue;
      if (block.listDepth == listDepth && block.kind == BlockKind.listItem) {
        return SiblingWalk(sibling: block, ended: true);
      }
    }
    return const SiblingWalk();
  }

  /// The delimiter the ordered item [block] is written with (`.` or `)`), and
  /// where its marker ends on its line, or null for a line that has none.
  ({String delimiter, int markerEnd})? delimiterOf(Block block) {
    final text = _itemText(block.startLine, block.footnote);
    final delimiter = LineSyntax.writtenDelimiter(text);
    final marker = LineSyntax.listMarker(text);
    if (delimiter == null || marker == null) return null;
    final shift = _lines.lineText(block.startLine).length - text.length;
    return (delimiter: delimiter, markerEnd: shift + marker.$1 + marker.$2);
  }

  /// Line [line], an item's, from its marker: an item on a footnote
  /// definition's own line is written after its label.
  String _itemText(int line, int footnote) {
    final whole = _lines.lineText(line);
    return footnote == Block.opensFootnote
        ? whole.substring(FootnoteSyntax.opening(whole)?.$2 ?? 0)
        : whole;
  }

  /// The fence's info string on [text], the line as its container reads
  /// it: the first word after the fence run, which is the language a
  /// highlighter wants.
  static String? _fenceInfo(String text) {
    final fence = LineSyntax.fenceOpen(text);
    if (fence == null) return null;
    final rest = text.substring(fence.indent + fence.length).trim();
    return rest.isEmpty ? null : rest.split(RegExp(r'\s+')).first;
  }
}

/// How a walk back through blocks for the item before an item ended
/// ([BlockRules.siblingWalk]).
final class SiblingWalk {
  /// A walk that found [sibling], or [ended] without one, or read as many
  /// blocks as it was allowed ([tooLong]).
  const new({this.sibling, this.ended = false, this.tooLong = false});

  /// The item before, or null.
  final Block? sibling;

  /// Whether the walk came to an answer: the item, or the list's start. False
  /// when it ran out of the blocks it was given.
  final bool ended;

  /// Whether it gave up at its limit.
  final bool tooLong;
}
