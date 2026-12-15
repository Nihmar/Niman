/// A page of the Shelf's books (#1522).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// Books in an order, and where the next page starts.
@immutable
final class ShelfBookPage {
  /// The page of [books]; [next] is null when it is the last.
  const new(this.books, {this.next});

  /// The books, in order.
  final List<ShelfBook> books;

  /// Where the next page starts, for `ShelfBookQueries.page`.
  final ShelfBookCursor? next;
}

/// The last book of a page, by the values its order goes by. It holds for the
/// order and the kind it was made with.
@immutable
final class ShelfBookCursor {
  /// The place after the book whose ordering columns are [values].
  const new(this.values);

  /// The values, one for each of `ShelfBookOrder.columns`.
  final List<Object> values;
}
