/// The alignment of two Markdown texts of one chapter, block by block
/// (#1534): public, since #1536 moves highlights, links and the reading
/// position with it.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';
import 'package:niman/src/epub/edit/chapter_md_canon.dart';
import 'package:niman/src/epub/edit/chapter_pairing.dart';

/// One block of a chapter's Markdown: a paragraph, a heading, a list
/// item, a table, a note.
final class ChapterMdBlock {
  /// A block.
  const new({
    required this.index,
    required this.firstLine,
    required this.lastLine,
    required this.text,
  });

  /// Its place among the blocks of its text.
  final int index;

  /// Its first line, from zero.
  final int firstLine;

  /// Its last line.
  final int lastLine;

  /// Its lines.
  final String text;
}

/// What became of the blocks of one text in the other.
final class ChapterAlignment {
  /// An alignment.
  const new(this.oldBlocks, this.newBlocks, this.entries);

  /// The blocks of the first text.
  final List<ChapterMdBlock> oldBlocks;

  /// The blocks of the second.
  final List<ChapterMdBlock> newBlocks;

  /// What became of each, in the second's order.
  final List<BlockAlign> entries;
}

/// The alignment of [oldMarkdown] with [newMarkdown], two texts of one
/// chapter.
///
/// Blocks that say the same are kept, however the Markdown writes them
/// (`*a*` or `_a_`); of the rest, those that share most of their words are
/// the same block changed, so a paragraph split is a block changed and a
/// block added, and two joined are a block changed and a block removed. A
/// block that moved a little is kept, `moved`.
ChapterAlignment alignChapterMarkdown(String oldMarkdown, String newMarkdown) {
  final oldDoc = MdDoc(oldMarkdown.replaceAll('\r\n', '\n'));
  final newDoc = MdDoc(newMarkdown.replaceAll('\r\n', '\n'));
  final entries = alignLeaves(
    oldDoc,
    newDoc,
    MdReading.shape(oldDoc),
    MdReading.shape(newDoc),
  );
  List<ChapterMdBlock> blocks(MdDoc doc) => [
    for (final (i, leaf) in doc.leaves.indexed)
      ChapterMdBlock(
        index: i,
        firstLine: leaf.line,
        lastLine: leaf.lastLine < leaf.line ? leaf.line : leaf.lastLine,
        text: doc.linesText(
          leaf.line,
          leaf.lastLine < leaf.line ? leaf.line : leaf.lastLine,
        ),
      ),
  ];
  return ChapterAlignment(blocks(oldDoc), blocks(newDoc), entries);
}
