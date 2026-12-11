import 'package:flutter/material.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';

/// How many cards a column holds (#1489): the number alone, or, when the
/// column has a limit, `count/limit` — in the error colour once it holds more
/// than the limit allows. The limit warns; it never refuses a card.
final class KanbanColumnCount extends StatelessWidget {
  /// The count of a column holding [count] cards under [limit] (null: none).
  const new({required this.count, this.limit, this.textKey, super.key});

  /// The key of the text, which the tests read the count from.
  final Key? textKey;

  /// How many cards the column holds.
  final int count;

  /// The column's card limit, or null.
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final limit = this.limit;
    final over = limit != null && count > limit;
    return Text(
      limit == null ? '$count' : '$count/$limit',
      key: textKey,
      style: theme.textTheme.labelMedium?.copyWith(
        color: over ? theme.colorScheme.error : KanbanPalette.of(context).muted,
        fontWeight: over ? FontWeight.w700 : null,
      ),
    );
  }
}
