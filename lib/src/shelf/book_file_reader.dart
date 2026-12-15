/// Reading a book file of any kind for the Shelf (#1522).
library;

import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/comic_book_reader.dart';
import 'package:niman/src/shelf/epub_book_reader.dart';
import 'package:niman/src/shelf/pdf_book_reader.dart';

/// Reads the book of [kind] at [path] (absolute): what it says of itself,
/// off the UI isolate. Throws a `BookBusy` or a `BookUnreadable`.
typedef ShelfBookRead = Future<BookDetails> Function(
  BookKind kind,
  String path,
);

/// The readers the app uses, one for each [BookKind].
Future<BookDetails> readBookFile(BookKind kind, String path) => switch (kind) {
  BookKind.epub => readEpubDetails(path),
  BookKind.pdf => readPdfDetails(path),
  BookKind.comic => readComicDetails(path),
};
