/// What a library book's page asks and does (#1524).
library;

import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// The books of the open library, one at a time, and what their reader says
/// of them. The verdict is read from the companion note on disk and written
/// there, never anywhere else.
abstract interface class LocalBookSource {
  /// Whether the library annotates: without it there are no stars, no review
  /// and no marks to show or to write, and the notes are left alone.
  bool get annotates;

  /// The book at library-relative [path]; null when the library has none
  /// there.
  Future<LocalBook?> read(String path);

  /// Fires when what [read] says of the book at [path] may have changed with
  /// no change of the library: the changes of its text that wait to be saved.
  Stream<void> changesOf(String path);

  /// What [book] says it is about; null when it does not. It is read off the
  /// file, and so apart from [read].
  Future<String?> describe(ShelfBook book);

  /// Gives the book at [path] [stars], 1 to 5, or takes them away when null.
  Future<void> rate(String path, int? stars);

  /// Says the book at [path] was read today, or, when not [read], that it was
  /// not.
  Future<void> markRead(String path, {required bool read});

  /// Makes [review] the book's review; an empty one takes it away.
  Future<void> writeReview(String path, String review);
}
