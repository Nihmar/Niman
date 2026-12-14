/// Why an edited chapter could not be written back (#1534).
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';

/// What went wrong: a code for the interface to say in its own words.
enum ChapterFailureReason {
  /// The edit touches a block that is read-only, or the chapter is; the
  /// failure's `lock` says why.
  readOnly,

  /// The Markdown has something a chapter cannot say (a callout, an HTML
  /// block, a formula block, front matter, a link definition, columns); the
  /// failure's `lock` says which.
  notStorable,

  /// A note was added: a chapter's notes are the book's.
  noteAdded,

  /// A note's text was taken out while the chapter still cites it.
  noteStillCited,

  /// A reference to a note the Markdown does not define.
  danglingNote,

  /// A table's columns were added or taken out.
  tableColumns,

  /// A table's columns were given an alignment.
  tableAlignment,

  /// A table's rows were moved.
  tableRowsMoved,

  /// A box was added to an item, or taken off it.
  taskBox,

  /// A block was made a kind of block it cannot be made.
  kindChange,

  /// There is no place in the chapter for a block.
  noPlace,

  /// The formatting of a block cannot be changed: its words run several
  /// paragraphs into one.
  formatting,

  /// A block taken out would run the text on either side of it into one
  /// paragraph.
  runsMerge,

  /// An item or a note with more than one block.
  itemShape,

  /// The edit leaves the chapter with no text.
  emptyChapter,

  /// A block of the book could not be read safely.
  unreadable,

  /// The written chapter does not read back as it was edited.
  mismatch,

  /// The written chapter is not well-formed XML.
  malformed,
}

/// A chapter that was not written, and the block that is why.
final class ChapterWriteFailure implements Exception {
  /// A failure of [reason] at [line] of the edited Markdown, whose text
  /// there is [excerpt].
  const new(
    this.reason,
    this.line,
    this.excerpt,
    this.detail, {
    this.original = false,
    this.lock,
  });

  /// What went wrong.
  final ChapterFailureReason reason;

  /// The line of the edited Markdown it is about, from zero; -1 when it is
  /// about the chapter.
  final int line;

  /// The text of that line, cut short.
  final String excerpt;

  /// What is wrong with it, English, for the log.
  final String detail;

  /// Whether [line] is a line of the chapter's own Markdown, not of the
  /// edited one: the block is one the edit took out.
  final bool original;

  /// For [ChapterFailureReason.readOnly] and
  /// [ChapterFailureReason.notStorable], what makes the block so.
  final ChapterLock? lock;

  @override
  String toString() =>
      'ChapterWriteFailure(${reason.name}, line ${line + 1}): $detail'
      '${excerpt.isEmpty ? '' : ' — $excerpt'}';
}

/// [text] cut to what a message can quote.
String excerptOf(String text) {
  final line = text.split('\n').first.trim();
  return line.length <= 60 ? line : '${line.substring(0, 57)}...';
}
