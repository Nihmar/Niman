/// What an open whiteboard has to tell the user about its file (#1608,
/// #1613).
library;

/// Something that happened between the whiteboard on screen and its file.
enum WhiteboardNotice {
  /// A text was changed here and on the disk: both are kept, as two cards.
  textKeptTwice,

  /// The disk had a version that could not be merged with this one: this one
  /// was saved, and the other is in the history.
  otherVersionKept,

  /// The file could not be written. The text is kept, and it is tried again.
  saveFailed,

  /// The file is no longer on disk. The text is kept, and only the user's
  /// word writes it again (`WhiteboardSession.retry`).
  fileGone,

  /// Something was not changed: the file gives its id to another card or arrow
  /// too, and no edit can tell which of them is meant.
  idTwice,
}
