/// A book of the Shelf, as the index has it (#1522).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:path/path.dart' as p;

/// One EPUB, PDF or comic of the library.
@immutable
final class ShelfBook {
  /// The book of the index row [id].
  const new({
    required this.id,
    required this.path,
    required this.kind,
    this.title,
    this.authors = const [],
    this.series,
    this.seriesIndex,
    this.year,
    this.publisher,
    this.language,
    this.identifier,
    this.chapters,
    this.fingerprint,
  });

  /// The id of the file's row in `notes`.
  final int id;

  /// The file's library-relative path.
  final String path;

  /// What the file is.
  final BookKind kind;

  /// The title the file gives itself; null when it gives none, or was not
  /// read yet. [name] is what to show.
  final String? title;

  /// The names of the authors, in the book's order.
  final List<String> authors;

  /// The series the book belongs to.
  final String? series;

  /// Its place in the series, as written.
  final String? seriesIndex;

  /// The year it was published.
  final int? year;

  /// Who published it.
  final String? publisher;

  /// The language, as the book writes it.
  final String? language;

  /// The ISBN, or whatever identifies the book.
  final String? identifier;

  /// How many chapters it has (`BookDetails.chapters`); null for a book that
  /// is no EPUB, or was not read yet.
  final int? chapters;

  /// What tells the file's content apart: what its cover is kept by. Null
  /// while the file was never read.
  final String? fingerprint;

  /// What the book is shown as: its title, or the file's name.
  String get name => title ?? p.url.basenameWithoutExtension(path);
}
