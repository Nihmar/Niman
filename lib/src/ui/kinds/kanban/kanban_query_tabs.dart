import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_column_count.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_limit_sheet.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_actions.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_cards.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

enum _Action { setLimit, clearLimit, toggleCollapsed }

/// A board over a tag query on a phone, or in a body too narrow for lanes
/// (#1489): one column at a time, a tab per column with its count against
/// its limit, and a ⋮ for the selected column's limit and collapse.
final class KanbanQueryTabs extends StatelessWidget {
  /// The tabs over [columns].
  const new({required this.columns, required this.actions, super.key});

  /// The columns, the unsorted one first when there is one.
  final List<QueryColumn> columns;

  /// What the board shares.
  final KanbanQueryActions actions;

  @override
  Widget build(BuildContext context) {
    if (columns.isEmpty) return const SizedBox.shrink();
    return DefaultTabController(
      key: ValueKey(columns.length),
      length: columns.length,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _strip()),
              Builder(
                builder: (context) {
                  final tabs = DefaultTabController.of(context);
                  return ListenableBuilder(
                    listenable: tabs,
                    builder: (context, _) =>
                        _menu(context, columns[tabs.index]),
                  );
                },
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              key: const Key('kanban-pages'),
              children: [for (final column in columns) _page(column)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _strip() {
    return Material(
      type: MaterialType.transparency,
      child: TabBar(
        key: const Key('kanban-tabs'),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        tabs: [
          for (var i = 0; i < columns.length; i++)
            Tab(
              key: Key('kanban-tab-$i'),
              height: 48,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    columns[i].unsorted
                        ? AppStrings.kanbanUnsorted
                        : columns[i].name,
                  ),
                  const SizedBox(width: 6),
                  KanbanColumnCount(
                    textKey: Key('kanban-tab-count-$i'),
                    count: columns[i].cards.length,
                    limit: columns[i].unsorted
                        ? null
                        : actions.settings.limitOf(columns[i].name),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _page(QueryColumn column) {
    if (column.unsorted || !actions.settings.isCollapsed(column.name)) {
      return KanbanQueryCards(
        column: column,
        actions: actions,
        draggable: false,
      );
    }
    return Center(
      child: OutlinedButton.icon(
        key: const Key('kanban-column-expand'),
        icon: const Icon(Icons.unfold_more),
        label: Text(AppStrings.kanbanExpandColumn),
        onPressed: () =>
            actions.edits.setCollapsed(column.name, collapsed: false),
      ),
    );
  }

  Future<void> _askLimit(BuildContext context, QueryColumn column) async {
    final edits = actions.edits;
    final limit = await askKanbanLimit(
      context,
      current: actions.settings.limitOf(column.name),
    );
    if (limit != null) edits.setLimit(column.name, limit);
  }

  void _run(BuildContext context, QueryColumn column, _Action action) {
    switch (action) {
      case _Action.setLimit:
        unawaited(_askLimit(context, column));
      case _Action.clearLimit:
        actions.edits.setLimit(column.name, null);
      case _Action.toggleCollapsed:
        actions.edits.setCollapsed(
          column.name,
          collapsed: !actions.settings.isCollapsed(column.name),
        );
    }
  }

  Widget _menu(BuildContext context, QueryColumn column) {
    final collapsed = actions.settings.isCollapsed(column.name);
    return PopupMenuButton<_Action>(
      key: const Key('kanban-column-menu'),
      enabled: !column.unsorted,
      tooltip: AppStrings.kanbanColumnActions,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => _run(context, column, action),
      itemBuilder: (context) => [
        menuItem<_Action>(
          context,
          key: const Key('kanban-column-limit'),
          value: _Action.setLimit,
          child: Text(AppStrings.kanbanSetLimit),
        ),
        if (actions.settings.limitOf(column.name) != null)
          menuItem<_Action>(
            context,
            key: const Key('kanban-column-clear-limit'),
            value: _Action.clearLimit,
            child: Text(AppStrings.kanbanClearLimit),
          ),
        menuItem<_Action>(
          context,
          key: const Key('kanban-column-collapse'),
          value: _Action.toggleCollapsed,
          child: Text(
            collapsed
                ? AppStrings.kanbanExpandColumn
                : AppStrings.kanbanCollapseColumn,
          ),
        ),
      ],
    );
  }
}
