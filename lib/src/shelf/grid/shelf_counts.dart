/// How many books the library has (#1523).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';

/// The library's books counted, whatever the filters.
@immutable
final class ShelfCounts {
  /// The counts by kind and by read state; what is not there is none.
  const new({this.kinds = const {}, this.states = const {}});

  /// No books.
  static const ShelfCounts none = ShelfCounts();

  /// How many of each kind.
  final Map<BookKind, int> kinds;

  /// How many in each read state; they add up to [all].
  final Map<ShelfReadState, int> states;

  /// How many books there are.
  int get all => kinds.values.fold(0, (sum, count) => sum + count);
}
