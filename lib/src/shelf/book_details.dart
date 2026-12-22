/// What a book file says about itself (#1522).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/shelf/book_author.dart';

/// The details read from a book file: what the index keeps of it.
@immutable
final class BookDetails {
  /// The details of a file; what it does not say is null or empty.
  const new({
    this.title,
    this.authors = const [],
    this.series,
    this.seriesIndex,
    this.year,
    this.publisher,
    this.language,
    this.identifier,
    this.fingerprint,
  });

  /// The title; null leaves the file name to stand for it.
  final String? title;

  /// The authors, in the book's order.
  final List<BookAuthor> authors;

  /// The series the book belongs to.
  final String? series;

  /// Its place in the series, as written: `3`, `12.5`, `Annual 1`.
  final String? seriesIndex;

  /// The year it was published.
  final int? year;

  /// Who published it.
  final String? publisher;

  /// The language, as the book writes it: `it`, `en-GB`.
  final String? language;

  /// The ISBN, or whatever identifies the book.
  final String? identifier;

  /// What tells the file's content apart (`book_fingerprint.dart`): the same
  /// for a file moved or renamed, another when the content changes.
  final String? fingerprint;
}
