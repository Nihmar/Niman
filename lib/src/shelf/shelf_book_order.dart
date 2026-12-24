/// The orders the Shelf's books are paged in (#1522).
library;

import 'package:niman/src/db/shelf_books_table.dart';

/// An order of the books. Each reads an index of its own from where the page
/// before ended (`shelf_books_table.dart`).
enum ShelfBookOrder {
  /// By title.
  title(['title_key', 'id']),

  /// By the first author, then by title; the books that name none last.
  author(['author_key', 'title_key', 'id'], unknown: shelfNoKey),

  /// By series and the place in it; the books of none last, by title.
  series([
    'series_key',
    'series_index_key',
    'title_key',
    'id',
  ], unknown: shelfNoKey),

  /// By the date the file came, the newest first.
  added(['added', 'id'], descending: true),

  /// By the year they were published, the newest first, then by title; the
  /// books that say none last.
  year(['year_key', 'title_key', 'id'], unknown: shelfNoYearKey),

  /// By the number of chapters, the most first, then by title; the books
  /// whose count is not known last.
  chapters(['chapters_key', 'title_key', 'id'], unknown: shelfNoChaptersKey);

  new(this.columns, {this.descending = false, this.unknown});

  /// The columns of `shelf_books` the order goes by, the id last.
  final List<String> columns;

  /// Whether the greatest comes first.
  final bool descending;

  /// The first column's value in the books without what the order goes by,
  /// greater than any other, or null where every book has it. They come last
  /// whichever way the order is read.
  final Object? unknown;
}
