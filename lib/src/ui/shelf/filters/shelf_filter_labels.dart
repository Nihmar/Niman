import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/strings.dart';

/// What the filters and the orders are called (#1523).
abstract final class ShelfLabels {
  /// The ratings the menu offers, after "any rating".
  static const List<int> ratings = [
    ShelfFilter.rated,
    ShelfFilter.unrated,
    2,
    3,
    4,
    5,
  ];

  /// A read state.
  static String state(ShelfReadState state) => switch (state) {
    ShelfReadState.reading => AppStrings.shelfReading,
    ShelfReadState.unread => AppStrings.shelfUnread,
    ShelfReadState.read => AppStrings.shelfRead,
  };

  /// The title of the library's page under [filter]: the read state, when it
  /// is all the filter there is, and the Shelf's own name otherwise.
  static String title(ShelfFilter filter) {
    final state = filter.state;
    if (state != null && filter == ShelfFilter(state: state)) {
      return ShelfLabels.state(state);
    }
    return AppStrings.tabShelf;
  }

  /// A kind of file; the formats' names are the same in every language.
  static String kind(BookKind kind) => switch (kind) {
    BookKind.epub => 'EPUB',
    BookKind.pdf => 'PDF',
    BookKind.comic => AppStrings.shelfComics,
  };

  /// A rating filter, as [ShelfFilter.stars] holds it.
  static String stars(int stars) => switch (stars) {
    ShelfFilter.unrated => AppStrings.shelfUnrated,
    ShelfFilter.rated => AppStrings.shelfRated,
    5 => AppStrings.shelfStars(5),
    _ => AppStrings.shelfStarsAtLeast(stars),
  };

  /// An order.
  static String sort(ShelfSort sort) => switch (sort) {
    ShelfSort.lastRead => AppStrings.shelfSortLastRead,
    ShelfSort.unread => AppStrings.shelfSortUnread,
    ShelfSort.title => AppStrings.shelfSortTitle,
    ShelfSort.author => AppStrings.shelfAuthor,
    ShelfSort.rating => AppStrings.shelfRating,
    ShelfSort.added => AppStrings.shelfSortAdded,
    ShelfSort.year => AppStrings.epubDetailsYear,
    ShelfSort.chapters => AppStrings.shelfSortChapters,
  };

  /// An origin: the catalog's name, which a catalog taken off since leaves
  /// as the word for the filter.
  static String origin(ShelfOrigin origin, List<Catalog> catalogs) {
    final id = origin.catalogId;
    if (id == null) return AppStrings.shelfInFolderOnly;
    for (final catalog in catalogs) {
      if (catalog.id == id) return catalog.name;
    }
    return AppStrings.shelfOrigin;
  }
}
