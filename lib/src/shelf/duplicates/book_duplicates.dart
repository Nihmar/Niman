/// The duplicate books of a library, as they are shown and chosen from.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/shelf/duplicates/book_likeness.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// One of the books of a group.
@immutable
final class BookDuplicate {
  /// The book [item], whose file is [file]. [noted] says whether a note is
  /// about it, [reviewed] and [annotated] what such notes have, and [content]
  /// is the same for the files found identical.
  const new({
    required this.item,
    required this.file,
    this.noted = false,
    this.reviewed = false,
    this.annotated = false,
    this.content,
  });

  /// The book, with what its reader made of it.
  final ShelfItem item;

  /// Its file: the size, the date and how many notes name it.
  final Attachment file;

  /// Whether a note is about it: its stars and its review are there.
  final bool noted;

  /// Whether it has a review.
  final bool reviewed;

  /// Whether it has highlights.
  final bool annotated;

  /// What tells its content apart among the group's; null when no other file
  /// is the same.
  final String? content;

  /// The book.
  ShelfBook get book => item.book;

  /// Its library-relative path.
  String get path => item.book.path;

  /// Whether a reading place is kept for it.
  bool get isPlaced =>
      item.progress != null ||
      item.chapter != null ||
      item.state == ShelfReadState.reading;

  /// Whether the file is the same as that of [other].
  bool isSameAs(BookDuplicate other) =>
      content != null && content == other.content;

  /// Whether the reading place is lost when [kept] takes the place of this
  /// one: that has a place of its own, or is of a kind the place says nothing
  /// of.
  bool losesPlaceTo(BookDuplicate kept) =>
      isPlaced &&
      (kept.isPlaced || (!isSameAs(kept) && kept.book.kind != book.kind));

  /// Which of the two to keep, the one more was made of first; then the one
  /// more notes name, an EPUB before a PDF before a comic, and the shorter
  /// path.
  static int byWorth(BookDuplicate a, BookDuplicate b) {
    int marks(BookDuplicate one) =>
        (one.annotated ? 4 : 0) +
        (one.reviewed ? 2 : 0) +
        (one.item.rating != null || one.item.state == ShelfReadState.read
            ? 1
            : 0);
    for (final order in [
      marks(b).compareTo(marks(a)),
      (b.item.progress ?? 0).compareTo(a.item.progress ?? 0),
      b.file.uses.compareTo(a.file.uses),
      a.book.kind.index.compareTo(b.book.kind.index),
      a.path.length.compareTo(b.path.length),
    ]) {
      if (order != 0) return order;
    }
    return a.path.compareTo(b.path);
  }
}

/// Some books that look like one.
@immutable
final class BookDuplicates {
  /// The group of [books], alike by [likeness]; the one to keep unless
  /// another is picked is put first.
  new(Iterable<BookDuplicate> books, this.likeness)
    : books = List.unmodifiable(books.toList()..sort(BookDuplicate.byWorth));

  /// The books.
  final List<BookDuplicate> books;

  /// Why they look like one.
  final BookLikeness likeness;

  /// The title the group goes by.
  String get name => books.first.book.name;

  /// Their files, as the library merges them.
  DuplicateGroup get files =>
      DuplicateGroup([for (final book in books) book.file]);
}

/// Some books the user said are no duplicates: the key they are taken back by
/// (`DismissedBooks`), and the books there still are.
typedef BooksSetAside = ({String key, List<ShelfBook> books});

/// What a search found.
typedef BookDuplicatesFound = ({
  List<BookDuplicates> groups,
  List<BooksSetAside> aside,
  int waiting,
});

/// The duplicate books of the open library, and the ones the user said are
/// none.
abstract interface class BookDuplicatesSource {
  /// Searches the library: the identical files first, then the surest. Null
  /// when [stop] was asked for.
  Future<BookDuplicatesFound?> find({required DuplicateStop stop});

  /// Remembers that the books of [group] are no duplicates. The key to take
  /// that back by; null when it could not be written.
  Future<String?> setAside(BookDuplicates group);

  /// Forgets that the books of the group of [key] are no duplicates.
  Future<void> takeBack(String key);
}
