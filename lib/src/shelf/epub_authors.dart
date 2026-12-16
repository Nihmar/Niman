/// Who an EPUB's authors are, out of its creators (#1522).
library;

import 'package:niman/src/epub/epub_creator.dart';
import 'package:niman/src/shelf/book_author.dart';

/// The MARC relator codes of a part that is clearly not an author's: a
/// creator who only illustrated, translated or edited the book is not
/// listed beside the one who wrote it.
const Set<String> _notAuthorRoles = {
  'adp', // adapter
  'bkd', // book designer
  'bkp', // book producer
  'clb', // collaborator
  'cov', // cover designer
  'csl', // consultant
  'ctb', // contributor
  'dsr', // designer
  'edt', // editor
  'ill', // illustrator
  'mte', // metal-engraver
  'oth', // other
  'pbl', // publisher
  'pdr', // project director
  'pht', // photographer
  'prt', // printer
  'red', // redactor
  'rev', // reviewer
  'trl', // translator
};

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
      if (!_notAuthorRoles.contains(creator.role?.toLowerCase())) named[place],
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
