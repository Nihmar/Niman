/// Where a document's reading position is kept and found again (#281): the
/// seam `ReadingTracker` follows a reader through, so a book of a library
/// (`ReadingPositions`, synced with it) and a book opened from outside any
/// library (`OutsideBooks`, on the device) are tracked by one thing.
library;

import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_chapter.dart';

/// A keyed store of reading positions.
abstract interface class PositionStore {
  /// Where the document under [key] was left; null when it never was, or
  /// the entry does not read.
  Future<BookLocation?> read(String key);

  /// Records that the document under [key] was left at [location], with how
  /// far through it that is ([progress], 0 to 1) when the reader knows (#1473),
  /// and in which [chapter] of a book.
  Future<void> write(
    String key,
    BookLocation location, {
    double? progress,
    ReadingChapter? chapter,
  });
}
