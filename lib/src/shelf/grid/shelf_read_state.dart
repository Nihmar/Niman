/// Whether a book was read (#1523, #1524).
library;

/// The read state of a book: every book has exactly one.
enum ShelfReadState {
  /// Begun and not read: it has a place, short of its end.
  reading,

  /// Neither begun nor read.
  unread,

  /// Its companion note has the day it was finished, wherever a reader is in
  /// it now.
  read,
}
