/// What the readers made of the library's books, by book (#1523).
library;

import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// A snapshot of what is said of the books outside their files: in the
/// companion notes, in `.niman/reading.json` and in `.niman/books.json`. It
/// holds the books something is said of, which are few beside the library's,
/// by the id of their row; the index knows the rest.
final class ShelfFacts {
  /// The facts given.
  const new({
    this.places = const {},
    this.chapters = const {},
    this.opened = const [],
    this.finished = const {},
    this.ratings = const {},
    this.rated = const [],
    this.catalogs = const {},
  });

  /// How far through each book opened the reader is; null when it is not
  /// known.
  final Map<int, double?> places;

  /// The chapter the reader is in, of the books opened whose reader said.
  final Map<int, ReadingChapter> chapters;

  /// The books opened, the latest first.
  final List<int> opened;

  /// The books read.
  final Set<int> finished;

  /// The stars of the books that have some.
  final Map<int, int> ratings;

  /// The books with stars, the most first, then by title.
  final List<int> rated;

  /// The catalog each book that was downloaded came from.
  final Map<int, String> catalogs;

  /// The books begun and not read through. [readThrough] is where a book
  /// counts as at its end.
  Set<int> reading(double readThrough) => {
    for (final MapEntry(:key, :value) in places.entries)
      if (ShelfReadState.of(
            finished: finished.contains(key),
            placed: true,
            progress: value,
            readThrough: readThrough,
          ) ==
          ShelfReadState.reading)
        key,
  };

  /// What [book] is in the grid.
  ShelfItem itemOf(ShelfBook book, Set<int> reading) => ShelfItem(
    book,
    state: finished.contains(book.id)
        ? ShelfReadState.read
        : reading.contains(book.id)
        ? ShelfReadState.reading
        : ShelfReadState.unread,
    rating: ratings[book.id],
    progress: places[book.id],
    chapter: chapters[book.id],
    catalogId: catalogs[book.id],
  );

  /// The books the facts' filters of [filter] keep (null for any) and the
  /// ones they leave out. The filters that need the notes' text are not here.
  ({Set<int>? among, Set<int> except}) narrow(
    ShelfFilter filter,
    Set<int> reading,
  ) {
    Set<int>? among;
    final except = <int>{};
    void keep(Set<int> ids) => among = among?.intersection(ids) ?? ids;
    switch (filter.state) {
      case ShelfReadState.read:
        keep(finished);
      case ShelfReadState.reading:
        keep(reading);
      case ShelfReadState.unread:
        except
          ..addAll(finished)
          ..addAll(reading);
      case null:
        break;
    }
    switch (filter.stars) {
      case null:
        break;
      case ShelfFilter.unrated:
        except.addAll(ratings.keys);
      case final least:
        keep({
          for (final MapEntry(:key, :value) in ratings.entries)
            if (value >= least) key,
        });
    }
    if (filter.origin case final origin?) {
      final id = origin.catalogId;
      if (id == null) {
        except.addAll(catalogs.keys);
      } else {
        keep({
          for (final MapEntry(:key, :value) in catalogs.entries)
            if (value == id) key,
        });
      }
    }
    return (among: among?.difference(except), except: except);
  }
}
