/// Where a book opened from outside any library keeps its place.
library;

import 'package:niman/src/reading/position_store.dart';

/// A book's place in a [PositionStore] that is not a library's: the store
/// and the key the book is found under (`outsideBookKey`).
final class OutsidePlace {
  /// The place of the book under [key] in [store].
  const new(this.store, this.key);

  /// The store the position is kept in.
  final PositionStore store;

  /// The book's key in [store].
  final String key;
}
