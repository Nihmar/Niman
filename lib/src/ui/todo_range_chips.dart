import 'package:flutter/material.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_view.dart';
import 'package:niman/src/ui/todo_filter_labels.dart';

/// The due ranges over a phone's task list, one press each: the same choice
/// the Filter sheet has, which keeps the tokens.
final class TodoRangeChips extends StatelessWidget {
  /// The chips setting [view]'s due range.
  const new({required this.view, super.key});

  /// The filter shown and edited.
  final TodoListView view;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const Key('todo-range-chips'),
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 8,
      children: [
        for (final range in TodoDueRange.values)
          ChoiceChip(
            key: Key('todo-range-${range.name}'),
            label: Text(todoDueRangeLabel(range)),
            selected: view.filter.dueRange == range,
            onSelected: (_) => view.setDueRange(range),
          ),
      ],
    ),
  );
}
