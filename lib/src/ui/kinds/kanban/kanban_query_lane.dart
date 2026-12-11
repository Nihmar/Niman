import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_collapsed_lane.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_column_count.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_column_view.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_limit_sheet.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_actions.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_cards.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

enum _Action { setLimit, clearLimit, collapse }

/// One column of a board over a tag query, on a wide window (#1489): a lane
/// with its name, its count against its limit, a ⋮ for the limit and the
/// collapse, and its cards. A card dropped on it is moved to it; the lane of
/// the notes with no value takes none.
final class KanbanQueryLane extends StatelessWidget {
  /// The lane of [column].
  const new({required this.column, required this.actions, super.key});

  /// The column.
  final QueryColumn column;

  /// What the board shares.
  final KanbanQueryActions actions;

  String get _name => column.unsorted ? AppStrings.kanbanUnsorted : column.name;

  Future<void> _askLimit(BuildContext context) async {
    final edits = actions.edits;
    final limit = await askKanbanLimit(
      context,
      current: actions.settings.limitOf(column.name),
    );
    if (limit != null) edits.setLimit(column.name, limit);
  }

  void _run(BuildContext context, _Action action) {
    switch (action) {
      case _Action.setLimit:
        unawaited(_askLimit(context));
      case _Action.clearLimit:
        actions.edits.setLimit(column.name, null);
      case _Action.collapse:
        actions.edits.setCollapsed(column.name, collapsed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = KanbanPalette.of(context);
    final settings = actions.settings;
    final limit = column.unsorted ? null : settings.limitOf(column.name);
    if (!column.unsorted && settings.isCollapsed(column.name)) {
      return KanbanCollapsedLane(
        name: column.name,
        count: column.cards.length,
        limit: limit,
        onExpand: () =>
            actions.edits.setCollapsed(column.name, collapsed: false),
      );
    }
    return DragTarget<QueryNote>(
      onWillAcceptWithDetails: (_) => !column.unsorted,
      onAcceptWithDetails: (details) {
        if ((details.data.value ?? '').toLowerCase() !=
            column.name.toLowerCase()) {
          actions.move(details.data, column.name);
        }
      },
      builder: (context, hovering, _) => SizedBox(
        width: KanbanColumnView.width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.column,
            borderRadius: BorderRadius.circular(14),
            border: hovering.isEmpty
                ? null
                : Border.all(color: palette.focus, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, limit),
              Expanded(
                child: KanbanQueryCards(
                  column: column,
                  actions: actions,
                  draggable: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, int? limit) {
    final palette = KanbanPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                _name,
                key: const Key('kanban-column-name'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          const SizedBox(width: 8),
          KanbanColumnCount(
            textKey: const Key('kanban-column-count'),
            count: column.cards.length,
            limit: limit,
          ),
          if (column.unsorted)
            const SizedBox(width: 12)
          else
            PopupMenuButton<_Action>(
              key: const Key('kanban-column-menu'),
              tooltip: AppStrings.kanbanColumnActions,
              icon: Icon(Icons.more_vert, size: 18, color: palette.muted),
              onSelected: (action) => _run(context, action),
              itemBuilder: (context) => [
                menuItem<_Action>(
                  context,
                  key: const Key('kanban-column-limit'),
                  value: _Action.setLimit,
                  child: Text(AppStrings.kanbanSetLimit),
                ),
                if (limit != null)
                  menuItem<_Action>(
                    context,
                    key: const Key('kanban-column-clear-limit'),
                    value: _Action.clearLimit,
                    child: Text(AppStrings.kanbanClearLimit),
                  ),
                menuItem<_Action>(
                  context,
                  key: const Key('kanban-column-collapse'),
                  value: _Action.collapse,
                  child: Text(AppStrings.kanbanCollapseColumn),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
