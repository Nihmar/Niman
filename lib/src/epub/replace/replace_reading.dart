/// A chapter's Markdown read for a replace (#1537): the leaves that are
/// searched, and what the chapter is made of, to tell that a replacement
/// changed words and nothing else.
library;

import 'package:niman/src/epub/read_aloud_text.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_node.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A chapter, read.
final class ReplaceReading {
  /// Reads [markdown].
  factory of(String markdown) {
    final buffer = SourceBuffer.fromText(markdown);
    final scan = DocumentScan.of(buffer);
    final parser = ReadParser()..scope = scan.scope;
    final leaves = <ReadableLeaf>[];
    final shape = StringBuffer();
    final inlines = <ReadInline>[];
    for (final block in scan.blocks) {
      final read = parser.of(block, buffer);
      leaves.addAll(readableLeaves(read));
      // A note's blocks stand among the others: which they are is said here.
      if (block.footnote != 0) shape.write('note ${block.footnote} ');
      _shapeOf(read, read.node, shape, inlines);
    }
    return ReplaceReading._(markdown, leaves, '$shape', inlines);
  }

  const new _(this.markdown, this.leaves, this.shape, this.inlines);

  /// The text read.
  final String markdown;

  /// The leaves that are searched, in order.
  final List<ReadableLeaf> leaves;

  /// The blocks, and the lines of those that are not words.
  final String shape;

  /// The words of every heading, paragraph, item and quote, those with
  /// nothing to search too, in order.
  final List<ReadInline> inlines;

  static void _shapeOf(
    ReadBlock block,
    BlockNode node,
    StringBuffer out,
    List<ReadInline> inlines,
  ) {
    void inside(String name, Iterable<BlockNode> children) {
      out.write('($name');
      for (final child in children) {
        _shapeOf(block, child, out, inlines);
      }
      out.write(')');
    }

    switch (node) {
      case QuoteNode(:final children, :final callout):
        inside('quote ${callout?.title}', children);
      case FootnoteNode(:final label, :final children):
        inside('note $label', children);
      case ListNode(:final items):
        inside('list ${node.ordered} ${node.start}', items);
      case ItemNode(:final children):
        inside('item ${block.taskOf(node)}', children);
      case ColumnsNode(:final columns):
        inside('columns', columns);
      case ColumnNode(:final children):
        inside('column', children);
      case LeafNode(kind: BlockKind.blank):
        break;
      case LeafNode(:final kind, :final headingLevel, :final definition):
        final leaf = block.leaf(node);
        final inline = leaf.inline;
        out.write('<${kind.name} $headingLevel $definition');
        if (inline == null || definition) {
          leaf.lines.forEach(out.writeln);
        } else {
          inlines.add(inline);
        }
        out.write('>');
    }
  }
}
