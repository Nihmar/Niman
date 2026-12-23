/// A book as the Shelf's grid draws it (#1523).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// A book with what its reader made of it.
@immutable
final class ShelfItem {
  /// The [book], [state] and whatever else is known of it.
  const new(
    this.book, {
    this.state = ShelfReadState.unread,
    this.rating,
    this.progress,
    this.chapter,
    this.catalogId,
  });

  /// The book.
  final ShelfBook book;

  /// Whether it was read.
  final ShelfReadState state;

  /// Its stars, 1 to 5; null when it has none.
  final int? rating;

  /// How far through it the reader is, 0 to 1; null when it was not opened or
  /// the reader did not say.
  final double? progress;

  /// The chapter the reader is in; null when it was not opened, or its reader
  /// did not say.
  final ReadingChapter? chapter;

  /// The catalog the book was downloaded from (`Catalog.id`); null for a book
  /// put in the folder by hand.
  final String? catalogId;

  /// What the tile's bar shows, 0 to 1, or null for no bar: a book that was
  /// read is full, wherever it was left.
  double? get bar => state == ShelfReadState.read ? 1 : progress;

  /// How many chapters the book has, by its reader when it said, which leaves
  /// out the ones with no text; null when that is not known.
  int? get chapters => chapter?.of ?? book.chapters;

  /// The chapter the reader is in, of a book that was not read.
  ReadingChapter? get chapterReached =>
      state == ShelfReadState.read ? null : chapter;
}
