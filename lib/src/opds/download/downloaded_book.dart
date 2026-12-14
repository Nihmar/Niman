/// A book taken from a catalog into the library (#1521).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/download/book_origin.dart';

/// Where a download ended: the file, and where it came from.
@immutable
final class DownloadedBook {
  /// The book at [path], taken from [origin]; [reused] when the library
  /// already held the same book.
  const new({required this.path, required this.reused, required this.origin});

  /// The file's library-relative path, slash-separated.
  final String path;

  /// Whether the same book, byte for byte, was already in the library under
  /// that name: nothing new was written.
  final bool reused;

  /// What was recorded in `.niman/books.json` for [path].
  final BookOrigin origin;
}
