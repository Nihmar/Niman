/// Why an edited chapter could not be written back (#1534).
library;

/// What went wrong.
enum ChapterFailureReason {
  /// The edit touches a block that is read-only, or the chapter is.
  readOnly,

  /// The Markdown has something a chapter cannot say: a callout, an HTML
  /// block, a new note, a table of another shape.
  unsupported,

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
  });

  /// What went wrong.
  final ChapterFailureReason reason;

  /// The line of the edited Markdown it is about, from zero; -1 when it is
  /// about the chapter.
  final int line;

  /// The text of that line, cut short.
  final String excerpt;

  /// What is wrong with it, in words.
  final String detail;

  /// Whether [line] is a line of the chapter's own Markdown, not of the
  /// edited one: the block is one the edit took out.
  final bool original;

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
