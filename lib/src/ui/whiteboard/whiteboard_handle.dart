/// What the shell asks of an open whiteboard, as it asks a note's view: the
/// keyboard, and files dropped on the window (#1610).
library;

/// An open whiteboard, reached through its key.
abstract interface class WhiteboardHandle {
  /// Whether files can be added to it now.
  bool get canAttach;

  /// Copies the files at [paths] into the library and adds a card for each;
  /// true when there were any.
  Future<bool> attachFiles(List<String> paths);

  /// Gives it the keyboard.
  void takeFocus();
}
