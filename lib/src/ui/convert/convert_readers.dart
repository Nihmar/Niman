/// What the dialog reads before it asks (#1548): how many notes a folder
/// holds, and what a single book or page is — all off the UI isolate.
library;

import 'package:niman/src/convert/convert_count.dart';
import 'package:niman/src/convert/convert_source.dart';
import 'package:niman/src/epub/epub_conversion.dart';
import 'package:niman/src/import/html/html_conversion.dart';
import 'package:niman/src/ui/convert/convert_form.dart';
import 'package:niman/src/ui/convert_words.dart';

/// How many notes the library-relative folders hold.
typedef ConvertCounter = Future<int> Function(List<String> folders);

/// What the book is; throws when it cannot be converted.
typedef ConvertBookReader = Future<ConvertSourceInfo> Function(
  ConvertSource book,
);

/// What the page is when it is a book; null when it is a page.
typedef ConvertPageReader = Future<ConvertSourceInfo?> Function(
  ConvertSource page,
);

/// The three readings.
final class ConvertReaders {
  /// Reads with the given functions.
  const new({required this.count, required this.book, required this.page});

  /// The readings that run on isolates, for the library at [root].
  factory real(String root) => ConvertReaders(
    count: (folders) => countNotesOnDisk(root, folders),
    book: (book) async {
      final preview = await previewEpubOnIsolate(
        book.path,
        convertWords(),
        name: book.name,
      );
      return (
        title: preview.title,
        authors: preview.authors,
        notes: preview.notes,
        folders: preview.folders,
      );
    },
    page: (page) async {
      final preview = await previewHtmlOnIsolate(
        page.path,
        convertWords(),
        name: page.name,
      );
      if (preview == null) return null;
      return (
        title: preview.title,
        authors: preview.authors,
        notes: preview.notes,
        folders: preview.folders,
      );
    },
  );

  /// Counts the notes of folders.
  final ConvertCounter count;

  /// Reads a book.
  final ConvertBookReader book;

  /// Reads a page.
  final ConvertPageReader page;
}
