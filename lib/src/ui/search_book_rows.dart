import 'package:flutter/material.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/ui/search_book_results.dart';
import 'package:niman/src/ui/search_excerpt_slot.dart';
import 'package:niman/src/ui/search_hit_path.dart';
import 'package:niman/src/ui/search_passage_group.dart';
import 'package:niman/src/ui/search_snippet.dart';
import 'package:niman/src/ui/search_task_events.dart';
import 'package:niman/src/ui/strings.dart';

/// How many rows the In books group takes in the results (#1510): its heading
/// and a row a book, none when no book was found.
int searchBookRowCount(SearchBookResults books) =>
    books.hits.isEmpty ? 0 : 1 + books.hits.length;

/// The row at [index] of the In books group: its heading, then a book.
/// [open] opens a book at one of its places.
Widget searchBookRow(
  BuildContext context,
  SearchBookResults books,
  int index, {
  required void Function(BookHit hit, String place) open,
}) {
  if (index == 0) {
    return searchSectionHeader(
      context,
      AppStrings.searchInBooks(books.hits.length),
      key: const Key('search-group-books'),
    );
  }
  return SearchBookRow(hit: books.hits[index - 1], books: books, onOpen: open);
}

/// What a place of a book is called in a list: a PDF's page number as the
/// page, an EPUB's chapter as its title.
String searchBookPlaceLabel(String place, String label) =>
    place.startsWith('page=') ? AppStrings.searchBookPage(label) : label;

/// One book of the In books group: its title, its file, how many places hold
/// the words, the best passage with where it is, and — on a tap on the count —
/// the other places, each of which opens the book there.
final class SearchBookRow extends StatelessWidget {
  /// The row of [hit], whose places [books] reads.
  const new({
    required this.hit,
    required this.books,
    required this.onOpen,
    super.key,
  });

  /// The book.
  final BookHit hit;

  /// Where its places and their passages are read.
  final SearchBookResults books;

  /// Opens the book at a place.
  final void Function(BookHit hit, String place) onOpen;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BookPlace>>(
      future: books.placesOf(hit),
      builder: (context, found) {
        final places = found.data ?? const <BookPlace>[];
        final first = places.firstOrNull;
        final open = books.isOpen(hit);
        return ListTile(
          key: Key('search-book-${hit.path}'),
          title: Text(hit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchHitPath(hit.path, trailing: _count(context, open)),
              SearchPassageGroup(
                key: const Key('search-book-passages'),
                open: open && places.length > 1,
                children: [
                  SearchExcerptSlot(
                    snippet: first == null ? null : _line(first),
                    loading: found.connectionState != ConnectionState.done,
                  ),
                  if (open)
                    for (final place in places.skip(1))
                      InkWell(
                        key: Key('search-book-place-${place.place}'),
                        onTap: () => onOpen(hit, place.place),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: SearchSnippet(_line(place)),
                        ),
                      ),
                ],
              ),
            ],
          ),
          onTap: () => onOpen(hit, hit.place),
        );
      },
    );
  }

  /// A place's line: where it is, then its passage.
  static String _line(BookPlace place) {
    final where = searchBookPlaceLabel(place.place, place.label);
    return place.passage.isEmpty ? where : '$where · ${place.passage}';
  }

  /// The count of places, which opens the others when there are some.
  Widget _count(BuildContext context, bool open) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final text = Text(
      AppStrings.searchMatches(hit.places),
      key: const Key('search-book-count'),
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
    if (hit.places < 2) {
      return Padding(padding: const EdgeInsets.only(left: 8), child: text);
    }
    return InkWell(
      key: const Key('search-book-toggle'),
      borderRadius: BorderRadius.circular(4),
      onTap: () => books.toggle(hit),
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            text,
            Icon(
              open ? Icons.expand_less : Icons.expand_more,
              size: 14,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
