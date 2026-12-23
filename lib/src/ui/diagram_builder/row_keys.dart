import 'package:niman/src/diagrams/builder/draft_part.dart';

/// The identity of rows that have none of their own (#1415): slices, arrows,
/// messages and notes are plain values, so a list that reorders them keeps
/// a key for each, and follows the rows from draft to draft (#1583) — the
/// form is not the only one that edits them: the drawing and undo do too.
final class RowKeys {
  /// Keys for [rows].
  new(List<Object> rows) : _rows = rows, _next = rows.length {
    _keys = [for (var i = 0; i < rows.length; i++) i];
  }

  List<Object> _rows;
  late List<int> _keys;
  int _next;

  /// The key of the row at [index].
  int operator [](int index) => _keys[index];

  /// How many rows there are.
  int get length => _keys.length;

  /// The rows are now [rows]: each one that was there keeps its key,
  /// wherever it went, and a new one gets a key never used before.
  void follow(List<Object> rows) {
    if (identical(rows, _rows)) return;
    _keys = [
      for (final from in followRows(_rows, rows))
        if (from < 0) _next++ else _keys[from],
    ];
    _rows = rows;
  }
}
