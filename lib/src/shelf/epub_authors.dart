/// Who an EPUB's authors are, out of its creators (#1522).
library;

import 'package:niman/src/epub/epub_creator.dart';
import 'package:niman/src/shelf/book_author.dart';

/// The authors among [creators], in the book's order, each once.
///
/// A creator whose role is clearly not an author's is left out, unless that
/// would leave no one: a book that names only an illustrator is by them.
List<BookAuthor> epubAuthors(List<EpubCreator> creators) {
  final named = [
    for (final creator in creators)
      BookAuthor(creator.name, fileAs: creator.fileAs),
  ];
  final writers = [
    for (final (place, creator) in creators.indexed)
      if (creator.isAuthor) named[place],
  ];
  return _once(writers.isEmpty ? named : writers);
}

List<BookAuthor> _once(List<BookAuthor> authors) {
  final seen = <String>{};
  return [
    for (final author in authors)
      if (seen.add(author.name)) author,
  ];
}
