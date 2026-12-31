/// The row of a table a line draws, asked with the caret's spot.
library;

import 'package:niman/src/markdown/edit/caret_spot.dart';
import 'package:niman/src/markdown/render/live_table_row.dart';

/// Lays a table's line out for the caret's spot, and remembers the row it last
/// answered with: the one the line is drawn as, which tells whether a new
/// widget of the line would draw another.
final class SourceTableRow {
  /// The row [_rowAt] answers with.
  new(this._rowAt);

  final LiveTableRow? Function(CaretSpot at) _rowAt;

  /// The last answer.
  LiveTableRow? get drawn => _drawn;
  LiveTableRow? _drawn;

  /// The row with the caret at [at].
  LiveTableRow? call(CaretSpot at) => _drawn = _rowAt(at);
}
