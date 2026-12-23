/// What the Shelf's grid can be ordered by (#1523).
library;

/// The orders the user picks from.
enum ShelfSort {
  /// The books opened, the latest first; then the others by title.
  lastRead,

  /// The books not read yet, then those being read, then the read ones; each
  /// group by title.
  unread,

  /// By title; the books of one series by their place in it, when only that
  /// series is shown.
  title,

  /// By the first author, then by title.
  author,

  /// The books with stars, the most first; then the others by title.
  rating,

  /// By the date the file came, the newest first.
  added,

  /// By the year they were published, the newest first; those of no known
  /// year last.
  year,
}
