/// Finding words in a book (#1498): the note's find engine
/// (`markdown/edit/find_matcher.dart`) run over the paragraphs of the book,
/// off the UI isolate.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';

/// How many hits a search keeps: a word as common as "the" is in a long
/// book more often than a reader pages through, and a list of them would
/// cost more than it tells. The search says it stopped.
const int bookFindLimit = 5000;

/// One hit: paragraph `paragraph` of the book's `BookText`, the characters
/// `[start, end)` of it.
typedef BookHit = ({int paragraph, int start, int end});

/// What a search found, in reading order.
final class BookFound {
  /// A search's result.
  const new({required this.hits, this.truncated = false});

  /// No hits.
  static const BookFound none = BookFound(hits: []);

  /// The hits, in the order the book is read.
  final List<BookHit> hits;

  /// Whether the search stopped at [bookFindLimit] hits: the book may have
  /// more.
  final bool truncated;
}

/// The hits of [query] in [book], here: every paragraph read for it with the
/// note's own matcher (case apart, a literal), up to [limit] hits.
BookFound findInBook(
  BookText book,
  String query, {
  FindOptions options = const FindOptions(),
  int limit = bookFindLimit,
}) {
  final matcher = FindMatcher(query, options);
  if (query.isEmpty || matcher.error != null) return BookFound.none;
  final starts = <int>[];
  final ends = <int>[];
  final hits = <BookHit>[];
  for (var index = 0; index < book.count; index++) {
    final before = starts.length;
    matcher.matchLine(book.paragraph(index), 0, starts, ends, limit: limit);
    for (var at = before; at < starts.length; at++) {
      hits.add((paragraph: index, start: starts[at], end: ends[at]));
    }
    if (starts.length >= limit) {
      return BookFound(hits: hits, truncated: true);
    }
  }
  return BookFound(hits: hits);
}

/// [findInBook], on an isolate.
Future<BookFound> searchBook(
  BookText book,
  String query, {
  FindOptions options = const FindOptions(),
}) => runApart(() => findInBook(book, query, options: options));
