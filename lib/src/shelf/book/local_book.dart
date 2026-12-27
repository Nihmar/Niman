/// A book of the library as its own page shows it (#1524).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// A book with everything its reader left on it: the place, the verdict, the
/// passages marked, and where the file came from.
@immutable
final class LocalBook {
  /// The [book] and whatever is known of it.
  const new(
    this.book, {
    this.state = ShelfReadState.unread,
    this.progress,
    this.verdict = FileVerdict.none,
    this.companion,
    this.catalogId,
    this.marks = const [],
    this.bookmarks = const [],
    this.rewriteBar,
  });

  /// The book, as the index has it.
  final ShelfBook book;

  /// Whether it was read: the grid's partition.
  final ShelfReadState state;

  /// How far through it the reader is, 0 to 1; null when it was not opened or
  /// the reader did not say.
  final double? progress;

  /// Its stars, the day it was read and its review.
  final FileVerdict verdict;

  /// The companion note the verdict is in, library-relative; null while the
  /// book has none.
  final String? companion;

  /// The catalog it was downloaded from (`Catalog.id`); null when it was
  /// added by hand.
  final String? catalogId;

  /// Its highlights and annotations, in the notes' order.
  final List<AnnotationMark> marks;

  /// Its bookmarks (#1575), in the notes' order.
  final List<AnnotationMark> bookmarks;

  /// Why an EPUB would not take a change of its details or its cover now;
  /// null when it would, and for a book of another kind, which takes none.
  final EpubNotRewritten? rewriteBar;
}
