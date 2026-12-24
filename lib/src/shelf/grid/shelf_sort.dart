/// What the Shelf's grid can be ordered by (#1523).
library;

/// The orders the user picks from.
enum ShelfSort {
  /// The books opened, the latest first; then the others by title.
  lastRead(descending: true),

  /// The books not read yet, then those being read, then the read ones; each
  /// group by title.
  unread,

  /// By title; the books of one series by their place in it, when only that
  /// series is shown.
  title,

  /// By the first author, then by title.
  author,

  /// The books with stars, the most first; then the others by title.
  rating(descending: true),

  /// By the date the file came, the newest first.
  added(descending: true),

  /// By the year they were published, the newest first; those of no known
  /// year last.
  year(descending: true),

  /// By the number of chapters, as the tile says it, the most first; the
  /// books whose count is not known last.
  chapters(descending: true);

  new({this.descending = false});

  /// Whether the order starts the other way round: the latest read, the most
  /// stars, the newest date or year, the most chapters first.
  final bool descending;
}
