/// The kinds of file the Shelf holds (#1522).
library;

import 'package:niman/src/comic/comic_files.dart';
import 'package:path/path.dart' as p;

/// What a book file is. [stored] is what the index writes: never renumber.
enum BookKind {
  /// An EPUB.
  epub(0),

  /// A PDF.
  pdf(1),

  /// A comic archive.
  comic(2);

  new(this.stored);

  /// The value of the index's `kind` column.
  final int stored;

  /// The kind the index stored as [value].
  static BookKind fromStored(int value) =>
      values.firstWhere((kind) => kind.stored == value);

  /// The kind of the file at [path], by its extension; null for a file that
  /// is not a book.
  static BookKind? of(String path) => switch (p.extension(path).toLowerCase()) {
    '.epub' => epub,
    '.pdf' => pdf,
    _ => isComicFile(path) ? comic : null,
  };
}
