/// What the library's `searchBooks` setting asks of the books' reading
/// (#1510): to read, to stop and delete what it read, or to stop and keep it.
library;

/// The state of the switch as the reading follows it.
enum BooksSwitch {
  /// On, in a settings file that was read, and Search itself is on: the shelf
  /// is read.
  on,

  /// Off, in a settings file that was read, or switched off here: the reading
  /// stops and the books' file is deleted, which is what off is for.
  off,

  /// Not known to be either: no library is open, the file is not read yet, it
  /// is missing, unreadable or invalid (the defaults stand in for it), or
  /// Search itself is off. The reading stops and keeps its file: it took
  /// hours, and the file may only be late, or half-synced.
  held,
}
