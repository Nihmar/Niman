/// What a write-back changed, block by block, for the screen that asks the
/// user to confirm (#1534).
library;

import 'package:niman/src/epub/edit/chapter_align.dart';

/// What was done to a block.
enum ChapterChangeKind {
  /// Its words changed.
  changed,

  /// Its words are the same and its formatting is not.
  reformatted,

  /// It is new.
  added,

  /// It is gone.
  removed,
}

/// One block's change.
final class ChapterChange {
  /// A change of [kind].
  const new({
    required this.kind,
    required this.oldText,
    required this.newText,
    required this.line,
    required this.oldFirstLine,
    required this.oldLastLine,
    required this.newFirstLine,
    required this.newLastLine,
  });

  /// What was done.
  final ChapterChangeKind kind;

  /// The block as the chapter's Markdown had it; empty when it is new.
  final String oldText;

  /// The block as it was edited; empty when it is gone.
  final String newText;

  /// The line of the edited Markdown to show it at: where the block is, or
  /// where it was.
  final int line;

  /// The lines of the chapter's Markdown the block covered; -1 when it is
  /// new.
  final int oldFirstLine;

  /// See [oldFirstLine].
  final int oldLastLine;

  /// The lines of the edited Markdown it covers; for a block that is gone,
  /// the line it was taken out of: both are the line it stood before.
  final int newFirstLine;

  /// See [newFirstLine].
  final int newLastLine;

  /// Where each character of [oldText] went in [newText]: the stretches
  /// that are in both, for what points into a block by its characters.
  List<TextRun> get keptText => keptRuns(oldText, newText);
}

/// [edited], the edited Markdown, with [change] undone: the block as it
/// was, or none where it was added, or back where it was taken out.
///
/// The lines after it move: the other changes are read again from a
/// write-back of the result.
String revertChange(String edited, ChapterChange change) {
  final lines = edited.split('\n');
  final old = change.oldText.isEmpty ? <String>[] : change.oldText.split('\n');
  switch (change.kind) {
    case ChapterChangeKind.changed || ChapterChangeKind.reformatted:
      lines.replaceRange(change.newFirstLine, change.newLastLine + 1, old);
    case ChapterChangeKind.added:
      var from = change.newFirstLine;
      var to = change.newLastLine + 1;
      // A blank line goes with it, or two would stand together.
      if (to < lines.length && lines[to].trim().isEmpty) {
        to++;
      } else if (from > 0 && lines[from - 1].trim().isEmpty) {
        from--;
      }
      lines.removeRange(from, to);
    case ChapterChangeKind.removed:
      final at = change.newFirstLine.clamp(0, lines.length);
      lines.insertAll(at, [...old, '']);
  }
  return lines.join('\n');
}
