/// A draft made on one version of a chapter, put on another (#1535): the
/// book changed on disk since — a sync brought another copy — and what the
/// user wrote is applied again where their paragraphs are unchanged in the
/// new book. What cannot be placed is returned, never dropped.
library;

import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_align_markdown.dart';

/// A chapter with a draft put on it.
typedef DraftMerged = ({String text, List<String> unplaced});

final RegExp _itemLine = RegExp(r'^\s*([-*+]|\d+[.)])\s');

/// The chapter [current] with what the user did to [base] — [user] is [base]
/// with their changes — done again, block by block.
///
/// A paragraph the user changed that [current] has as it was is changed; one
/// they removed is removed; one they added goes after the block that came
/// before it, when that block is in [current]. A paragraph the book changed
/// too, or removed, takes no change: the user's text is returned as
/// unplaced. [isLocked] says which lines of [current] cannot be edited.
DraftMerged mergeDraftChapter({
  required String base,
  required String user,
  required String current,
  required bool Function(int line) isLocked,
}) {
  final byUser = alignChapterMarkdown(base, user);
  final byBook = alignChapterMarkdown(base, current);
  final book = <int, BlockAlign>{
    for (final entry in byBook.entries)
      if (entry.oldIndex >= 0) entry.oldIndex: entry,
  };
  final replaced = <int, String>{};
  final removed = <int>{};
  final added = <int, List<String>>{};
  final unplaced = <String>[];
  // The block of [current] the last user block stands at: -1 before any.
  var anchor = -1;
  var anchored = true;
  bool free(int block) => !isLocked(byBook.newBlocks[block].firstLine);
  for (final entry in byUser.entries) {
    final then = entry.oldIndex < 0 ? null : book[entry.oldIndex];
    final now = then != null && then.newIndex >= 0 ? then.newIndex : -1;
    switch (entry.kind) {
      case AlignKind.kept:
        anchored = now >= 0;
        if (now >= 0) anchor = now;
      case AlignKind.changed:
        final text = byUser.newBlocks[entry.newIndex].text;
        if (then != null && then.kind == AlignKind.kept && free(now)) {
          replaced[now] = text;
        } else if (now >= 0 && byBook.newBlocks[now].text == text) {
          // The book says the same already.
        } else {
          unplaced.add(text);
        }
        anchored = now >= 0;
        if (now >= 0) anchor = now;
      case AlignKind.removed:
        if (then != null && then.kind == AlignKind.kept && free(now)) {
          removed.add(now);
        }
      case AlignKind.added:
        final text = byUser.newBlocks[entry.newIndex].text;
        if (anchored) {
          added.putIfAbsent(anchor, () => []).add(text);
        } else {
          unplaced.add(text);
        }
    }
  }
  final lines = current.replaceAll('\r\n', '\n').split('\n');
  final blocks = byBook.newBlocks;
  final at = <int>{...replaced.keys, ...removed, ...added.keys}.toList()
    ..sort((a, b) => b.compareTo(a));
  for (final block in at) {
    final first = block < 0 ? 0 : blocks[block].firstLine;
    final last = block < 0 ? -1 : blocks[block].lastLine;
    // From the bottom up, so the lines above keep their places.
    if (added.containsKey(block)) {
      final after = last + 1;
      final inserted = <String>[];
      for (final text in added[block]!) {
        final adjoins =
            _itemLine.hasMatch(text) &&
            block >= 0 &&
            _itemLine.hasMatch(blocks[block].text);
        if (!adjoins || inserted.isNotEmpty) inserted.add('');
        inserted.addAll(text.split('\n'));
      }
      if (block < 0) {
        // Before everything: the text, then a blank line.
        inserted
          ..removeAt(0)
          ..add('');
      }
      lines.insertAll(after, inserted);
    }
    if (replaced.containsKey(block)) {
      lines.replaceRange(first, last + 1, replaced[block]!.split('\n'));
    } else if (removed.contains(block)) {
      var to = last + 1;
      // A blank line goes with the block, so two do not meet.
      if (to < lines.length && lines[to].trim().isEmpty) {
        to++;
      } else if (first > 0 && lines[first - 1].trim().isEmpty) {
        lines.removeAt(first - 1);
        to--;
        lines.removeRange(first - 1, to);
        continue;
      }
      lines.removeRange(first, to);
    }
  }
  return (text: lines.join('\n'), unplaced: unplaced);
}
