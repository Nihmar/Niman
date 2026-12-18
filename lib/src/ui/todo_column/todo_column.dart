/// The Todo place's left column: the due ranges, then the projects,
/// contexts and tags of the open tasks, each with how many it opens. A row
/// sets the shared list's filter; the selected one is the row the filter
/// matches exactly, and none is when the toolbar's filter matches no row.
///
/// The five ranges stand before the file is read, their counts' places
/// reserved; the counts and the groups arrive under them without moving a
/// row. The counts are derived once per snapshot and day, not per filter.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/todo/todo_column_counts.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_view.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_column/todo_column_row.dart';
import 'package:niman/src/ui/todo_filter_labels.dart';
import 'package:niman/src/ui/todo_list_actions.dart';

/// The column of the Todo place.
final class TodoColumn extends StatefulWidget {
  /// The column over [controller]'s tasks, setting [view]'s filter.
  ///
  /// [headerHeight] is the panes' tab row's, so the two rules meet; [clock]
  /// fixes the day in a test; [onPicked] hears a row pressed, for a column
  /// that lies over the page and closes with the pick.
  const new({
    required this.controller,
    required this.view,
    required this.headerHeight,
    this.clock,
    this.onPicked,
    super.key,
  });

  /// The tasks.
  final TodoController controller;

  /// The filter the rows set.
  final TodoListView view;

  /// The header's height.
  final double headerHeight;

  /// The wall-clock source for "today".
  final DateTime Function()? clock;

  /// Called after a row set the filter.
  final VoidCallback? onPicked;

  @override
  State<TodoColumn> createState() => _TodoColumnState();
}

final class _TodoColumnState extends State<TodoColumn> {
  static const _ranges = <TodoDueRange, IconData>{
    TodoDueRange.all: Icons.check_box_outlined,
    TodoDueRange.overdue: Icons.bolt_outlined,
    TodoDueRange.today: Icons.schedule_outlined,
    TodoDueRange.next7: Icons.date_range_outlined,
    TodoDueRange.noDate: Icons.calendar_today_outlined,
  };

  final TodoColumnCountsCache _cache = TodoColumnCountsCache();

  void _range(TodoDueRange range) {
    widget.view.showRange(range);
    widget.onPicked?.call();
  }

  void _token(String token) {
    widget.view.showToken(token);
    widget.onPicked?.call();
  }

  @override
  Widget build(BuildContext context) {
    final height = thumbDense(Theme.of(context)) ? 48.0 : 34.0;
    return Column(
      children: [
        ColumnHeader(
          name: 'todo',
          title: AppStrings.todoTitle,
          height: widget.headerHeight,
        ),
        const Divider(height: 1),
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([widget.controller, widget.view]),
            builder: (context, _) => _rows(context, height),
          ),
        ),
      ],
    );
  }

  Widget _rows(BuildContext context, double height) {
    final snapshot = widget.controller.snapshot;
    final counts = snapshot == null
        ? null
        : _cache.of(snapshot, todoDayOf(widget.clock));
    final groups = <(String, List<TodoTokenCount>)>[
      if (counts != null) ...[
        if (counts.projects.isNotEmpty)
          (AppStrings.todoColumnProjects, counts.projects),
        if (counts.contexts.isNotEmpty)
          (AppStrings.todoColumnContexts, counts.contexts),
        if (counts.tags.isNotEmpty) (AppStrings.todoColumnTags, counts.tags),
      ],
    ];
    var length = _ranges.length;
    for (final (_, tokens) in groups) {
      length += 1 + tokens.length;
    }
    return ListView.builder(
      key: const Key('todo-column-list'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: length,
      itemBuilder: (context, index) =>
          _item(context, index, height, counts, groups),
    );
  }

  /// The [index]th line: the five ranges, then each group's heading and
  /// its tokens.
  Widget _item(
    BuildContext context,
    int index,
    double height,
    TodoColumnCounts? counts,
    List<(String, List<TodoTokenCount>)> groups,
  ) {
    final view = widget.view;
    if (index < _ranges.length) {
      final MapEntry(key: range, value: icon) = _ranges.entries.elementAt(
        index,
      );
      return TodoColumnRow(
        key: Key('todo-column-${range.name}'),
        icon: icon,
        label: todoDueRangeLabel(range),
        count: counts?.ranges[range],
        height: height,
        selected: view.showsRange(range),
        onPressed: () => _range(range),
      );
    }
    var at = index - _ranges.length;
    for (final (label, tokens) in groups) {
      if (at == 0) return _heading(context, label);
      at--;
      if (at < tokens.length) {
        final token = tokens[at];
        return TodoColumnRow(
          key: Key('todo-column-${token.token}'),
          icon: Icons.label_outline,
          label: token.name,
          count: token.count,
          height: height,
          selected: view.showsToken(token.token),
          onPressed: () => _token(token.token),
        );
      }
      at -= tokens.length;
    }
    return const SizedBox.shrink();
  }

  Widget _heading(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Padding(
      key: Key('todo-column-group-$label'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
