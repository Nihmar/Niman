/// What a view marks on a note's lines beyond its colours, for an owner that
/// keeps track of them (#1535): the words changed since the note was
/// opened, and the lines that cannot be edited.
library;

/// The decorations a view paints, line by line.
abstract interface class SourceDecorations {
  /// The ranges of line [line] that read as changed, local to it.
  List<(int, int)> changedIn(int line);

  /// Why line [line] cannot be edited; null when it can.
  String? lockOf(int line);

  /// Whether [line] is the first of its locked block.
  bool opensLock(int line);
}
