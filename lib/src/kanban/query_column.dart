import 'package:niman/src/kanban/query_note.dart';

/// One column of a query board (#1489).
final class QueryColumn {
  /// Creates a column.
  const new({required this.name, required this.cards, this.unsorted = false});

  /// The field value the column stands for; empty for the [unsorted] one.
  final String name;

  /// The cards, in path order.
  final List<QueryNote> cards;

  /// Whether this is the column of the notes the board's columns do not
  /// take: no value, or one the board does not list. It is not a value a
  /// card can be moved into.
  final bool unsorted;
}
