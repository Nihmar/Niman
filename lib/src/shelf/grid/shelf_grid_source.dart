/// What the Shelf's grid asks for (#1523).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';

/// Books in an order, and where the next page starts.
@immutable
final class ShelfGridPage {
  /// The page of [items]; [next] is null when it is the last.
  const new(this.items, {this.next});

  /// The books, in order.
  final List<ShelfItem> items;

  /// Where the next page starts, for [ShelfGridSource.page] with the same
  /// filter and order.
  final ShelfGridCursor? next;
}

/// Where a page of the grid ended.
@immutable
final class ShelfGridCursor {
  /// The place after [ranked] of the books that come first (those opened, or
  /// with stars), and after [rest] among the others; or, in an order by the
  /// books' read state, after [rest] in the group of the state at [group].
  const new({this.ranked = 0, this.group = 0, this.rest});

  /// How many of the books that come first were gone through.
  final int ranked;

  /// How many of the read states' groups were gone through.
  final int group;

  /// The last of the others, or of the group; null before the first of them.
  final ShelfBookCursor? rest;
}

/// The books of the open library, for the grid, its filters and its counts.
/// Nothing here opens a book.
abstract interface class ShelfGridSource {
  /// At most [limit] books that pass [filter], in the order of [sort],
  /// reversed when [descending] is given to; null keeps the order's own
  /// direction. From where the page before ended ([after], its `next`).
  Future<ShelfGridPage> page({
    ShelfFilter filter = ShelfFilter.none,
    ShelfSort sort = ShelfSort.lastRead,
    bool? descending,
    ShelfGridCursor? after,
    int limit = 60,
  });

  /// The library-relative paths of every book that passes [filter], in no
  /// order: what *Select all* takes, without reading the books.
  Future<List<String>> paths({ShelfFilter filter = ShelfFilter.none});

  /// How many books there are, whatever the filters.
  Future<ShelfCounts> counts();

  /// The authors whose name has [matching] in it (every one when it is
  /// empty), in the order they are filed, [limit] at most.
  Future<List<ShelfName>> authors({String matching = '', int limit = 200});

  /// The series, as [authors].
  Future<List<ShelfName>> series({String matching = '', int limit = 200});
}
