/// A chapter's Markdown read into the blocks the write-back works on
/// (#1534): the app's own block tree, kept to what a chapter's XHTML can
/// say — paragraphs, headings, lists, quotes, tables, notes, code.
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_node.dart';
import 'package:niman/src/markdown/block_tree.dart';
import 'package:niman/src/markdown/html/code_html.dart';
import 'package:niman/src/markdown/html/leaf_text.dart';
import 'package:niman/src/markdown/html/table_html.dart';
import 'package:niman/src/markdown/inline/link_references.dart';
import 'package:niman/src/markdown/task_box.dart';

/// What a leaf is.
enum MdKind {
  /// A paragraph.
  paragraph,

  /// A heading.
  heading,

  /// The text of a list item.
  item,

  /// The text of a note.
  note,

  /// A table.
  table,

  /// Code.
  code,

  /// A thematic break.
  rule,

  /// What a chapter cannot say: a callout, an HTML block, a formula block,
  /// the front matter, a link definition.
  opaque,
}

/// What a container is.
enum MdBoxKind {
  /// A block quote.
  quote,

  /// A list.
  list,

  /// A list item.
  item,

  /// A footnote's definition.
  note,
}

/// One node of the tree.
sealed class MdNode {
  new(this.line);

  /// The line it starts on.
  final int line;

  /// The container it is in.
  MdBox? parent;
}

/// A container: a quote, a list, an item, a note.
final class MdBox extends MdNode {
  /// A container of [kind] starting on [line].
  new(
    super.line,
    this.kind, {
    this.ordered = false,
    this.start = 1,
    this.label = '',
  });

  /// What it is.
  final MdBoxKind kind;

  /// What is in it, in order.
  final List<MdNode> children = <MdNode>[];

  /// For a list: whether it is numbered.
  final bool ordered;

  /// For a list: the number it counts from.
  final int start;

  /// For a note: its label, as written.
  final String label;

  /// For an item: whether it is a task, and ticked; null when it is none.
  bool? task;

  /// Why it cannot be written back, when it cannot: an item with several
  /// blocks, a note with several paragraphs.
  String? unsupported;

  /// The element of the book it is: a `blockquote`, a list, an item, a
  /// note. Found by the trace.
  Object? element;

  /// The leaf that holds an item's or a note's own words, if it has one.
  MdLeaf? get head {
    final first = children.isEmpty ? null : children.first;
    return first is MdLeaf &&
            (first.kind == MdKind.item || first.kind == MdKind.note)
        ? first
        : null;
  }
}

/// A block with no blocks inside it.
final class MdLeaf extends MdNode {
  /// A leaf of [kind] on [line], holding [text].
  new(
    super.line,
    this.kind, {
    this.text = '',
    this.level = 0,
    this.lastLine = -1,
    this.rows = const <List<String>>[],
    this.aligns = const <String>[],
    this.raw = '',
    this.opaque,
  });

  /// What it is.
  final MdKind kind;

  /// Its inline Markdown, as the inline parser is given it.
  final String text;

  /// The heading's level.
  final int level;

  /// The last line it covers.
  final int lastLine;

  /// A table's cells, row by row, each as inline Markdown.
  final List<List<String>> rows;

  /// A table's alignments, one to a column.
  final List<String> aligns;

  /// A code block's info string and code, or an opaque block's lines.
  final String raw;

  /// Why an opaque block cannot be written.
  final ChapterLockReason? opaque;

  /// For an item: whether it is a task, and ticked.
  bool? task;

  /// The note's label, for a note's text.
  String label = '';

  /// Where the book has it, set by the trace.
  Site? site;

  /// Why the book's block is not edited; null when it is.
  ChapterLock? lock;
}

/// A text read as a chapter's Markdown.
final class MdDoc {
  /// The tree of [text], whose lines end `\n`.
  new(this.text) : lines = text.split('\n') {
    nodes = _Reader(this).read(BlockTree.of(text), null);
    nodes.forEach(_collect);
  }

  /// The text.
  final String text;

  /// Its lines.
  final List<String> lines;

  /// The blocks at the top.
  late final List<MdNode> nodes;

  /// Every leaf, in order.
  final List<MdLeaf> leaves = <MdLeaf>[];

  /// The notes defined, by their label normalized: the first of each.
  final Map<String, MdLeaf> notes = <String, MdLeaf>{};

  void _collect(MdNode node) {
    switch (node) {
      case MdLeaf():
        leaves.add(node);
        if (node.kind == MdKind.note) {
          notes.putIfAbsent(LinkReferences.normalize(node.label), () => node);
        }
      case MdBox():
        node.children.forEach(_collect);
    }
  }

  /// The lines `[first, last]`, joined.
  String linesText(int first, int last) =>
      lines.sublist(first, last + 1).join('\n');
}

final class _Reader {
  new(this.doc);

  final MdDoc doc;

  List<MdNode> read(List<BlockNode> nodes, MdBox? parent) {
    final out = <MdNode>[];
    for (final node in nodes) {
      final made = _node(node, parent);
      if (made != null) {
        made.parent = parent;
        out.add(made);
      }
    }
    return out;
  }

  MdNode? _node(BlockNode node, MdBox? parent) {
    switch (node) {
      case LeafNode():
        return _leaf(node, parent);
      case QuoteNode(callout: != null):
        return _opaque(node.line, _spanOf(node), ChapterLockReason.callout);
      case QuoteNode():
        final box = MdBox(node.line, MdBoxKind.quote);
        box.children.addAll(read(node.children, box));
        return box.children.isEmpty ? null : box;
      case ListNode():
        final box = MdBox(
          node.line,
          MdBoxKind.list,
          ordered: node.ordered,
          start: node.ordered ? node.start : 1,
        );
        box.children.addAll(read(node.items, box));
        return box;
      case ItemNode():
        return _item(node);
      case FootnoteNode():
        return _note(node);
      case ColumnsNode() || ColumnNode():
        return _opaque(node.line, _spanOf(node), ChapterLockReason.columns);
    }
  }

  MdBox _item(ItemNode node) {
    final box = MdBox(node.line, MdBoxKind.item);
    box.children.addAll(read(node.children, box));
    final head = box.children.isEmpty ? null : box.children.first;
    if (head is MdLeaf && head.kind == MdKind.paragraph) {
      final box0 = TaskBox.of(head.text);
      final text = box0 == null ? head.text : head.text.substring(box0.length);
      box.task = box0?.checked;
      final leaf =
          MdLeaf(head.line, MdKind.item, text: text, lastLine: head.lastLine)
            ..parent = box
            ..task = box0?.checked;
      box.children[0] = leaf;
      for (final rest in box.children.skip(1)) {
        if (!(rest is MdBox && rest.kind == MdBoxKind.list)) {
          box.unsupported = 'an item that holds more than one block';
        }
      }
    } else if (box.children.isEmpty) {
      box.children.add(
        MdLeaf(node.line, MdKind.item, lastLine: node.line)..parent = box,
      );
    } else {
      box.unsupported = 'an item that does not start with words';
    }
    return box;
  }

  MdBox _note(FootnoteNode node) {
    final box = MdBox(node.line, MdBoxKind.note, label: node.label);
    box.children.addAll(read(node.children, box));
    final head = box.children.isEmpty ? null : box.children.first;
    if (head is MdLeaf && head.kind == MdKind.paragraph) {
      final leaf =
          MdLeaf(
              head.line,
              MdKind.note,
              text: head.text,
              lastLine: head.lastLine,
            )
            ..parent = box
            ..label = node.label;
      box.children[0] = leaf;
      if (box.children.length > 1) {
        box.unsupported = 'a note with more than one block';
      }
    } else {
      box.unsupported = 'a note that does not start with words';
    }
    return box;
  }

  MdLeaf? _leaf(LeafNode leaf, MdBox? parent) {
    final raw = LeafText.linesOf(leaf, doc.lines);
    final first = leaf.lines.first.line;
    final last = leaf.lines.last.line;
    switch (leaf.kind) {
      case BlockKind.blank:
        return null;
      case BlockKind.paragraph when leaf.definition:
        return MdLeaf(
          first,
          MdKind.opaque,
          lastLine: last,
          raw: raw.join('\n'),
          opaque: ChapterLockReason.linkDefinition,
        );
      case BlockKind.paragraph when leaf.headingLevel > 0:
        return MdLeaf(
          first,
          MdKind.heading,
          text: LeafText.setextHeading(raw),
          level: leaf.headingLevel,
          lastLine: last,
        );
      case BlockKind.paragraph:
        return MdLeaf(
          first,
          MdKind.paragraph,
          text: LeafText.paragraph(raw),
          lastLine: last,
        );
      case BlockKind.heading:
        return MdLeaf(
          first,
          MdKind.heading,
          text: LeafText.atxHeading(raw.first),
          level: leaf.headingLevel,
          lastLine: last,
        );
      case BlockKind.thematicBreak:
        return MdLeaf(first, MdKind.rule, lastLine: last);
      case BlockKind.fencedCode:
        final parts = CodeHtml.fenceParts(LeafText.withLeftOver(leaf, raw));
        return MdLeaf(
          first,
          MdKind.code,
          lastLine: last,
          raw: '${parts.info}\n${parts.code.join('\n')}',
        );
      case BlockKind.indentedCode:
        return MdLeaf(
          first,
          MdKind.code,
          lastLine: last,
          raw: '\n${raw.map(_dedent).join('\n')}',
        );
      case BlockKind.table:
        return _table(first, last, raw);
      case BlockKind.math:
        return MdLeaf(
          first,
          MdKind.opaque,
          lastLine: last,
          raw: raw.join('\n'),
          opaque: ChapterLockReason.formulaBlock,
        );
      case BlockKind.frontmatter:
        return MdLeaf(
          first,
          MdKind.opaque,
          lastLine: last,
          raw: raw.join('\n'),
          opaque: ChapterLockReason.frontMatter,
        );
      case BlockKind.html:
        return MdLeaf(
          first,
          MdKind.opaque,
          lastLine: last,
          raw: raw.join('\n'),
          opaque: ChapterLockReason.htmlBlock,
        );
      case BlockKind.quote || BlockKind.listItem || BlockKind.div:
        return MdLeaf(
          first,
          MdKind.opaque,
          lastLine: last,
          raw: raw.join('\n'),
          opaque: ChapterLockReason.appBlock,
        );
    }
  }

  MdLeaf _table(int first, int last, List<String> raw) {
    final head = TableHtml.cellsOf(raw.first);
    final aligns = [
      for (final cell in TableHtml.cellsOf(raw[1]))
        '${cell.startsWith(':') ? 'l' : ''}${cell.endsWith(':') ? 'r' : ''}',
    ];
    String pad(List<String> cells, int at) =>
        at < cells.length ? cells[at] : '';
    final rows = [
      head,
      for (final line in raw.skip(2))
        [
          for (var at = 0; at < head.length; at++)
            pad(TableHtml.cellsOf(line), at),
        ],
    ];
    return MdLeaf(
      first,
      MdKind.table,
      lastLine: last,
      rows: rows,
      aligns: [
        for (var i = 0; i < head.length; i++)
          if (i < aligns.length) aligns[i] else '',
      ],
    );
  }

  static String _dedent(String line) =>
      line.replaceFirst(RegExp('^ {1,4}'), '');

  MdLeaf _opaque(int line, (int, int) span, ChapterLockReason why) => MdLeaf(
    span.$1,
    MdKind.opaque,
    lastLine: span.$2,
    raw: doc.linesText(span.$1, span.$2),
    opaque: why,
  );

  /// The first and last line a container's leaves cover.
  (int, int) _spanOf(BlockNode node) {
    final first = node.line;
    var last = node.line;
    void walk(BlockNode n) {
      switch (n) {
        case LeafNode():
          if (n.lines.isNotEmpty) {
            if (n.lines.last.line > last) last = n.lines.last.line;
          }
        case QuoteNode(:final children) ||
            FootnoteNode(:final children) ||
            ItemNode(:final children):
          children.forEach(walk);
        case ListNode(:final items):
          items.forEach(walk);
        case ColumnsNode(:final columns):
          columns.forEach(walk);
        case ColumnNode(:final children):
          children.forEach(walk);
      }
    }

    walk(node);
    while (last > first && doc.lines[last].trim().isEmpty) {
      last--;
    }
    return (first, last);
  }
}
