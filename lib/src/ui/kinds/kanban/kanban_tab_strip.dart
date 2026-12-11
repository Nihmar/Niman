import 'package:flutter/material.dart';
import 'package:niman/src/kanban/kanban_column.dart';
import 'package:niman/src/kanban/kanban_settings.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_column_count.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The strip along the top of the phone's board (#1168): one tab per column
/// with its name and its card count, the selected one underlined; a ⋮ for
/// the selected column (rename, delete) and a + that adds a column.
///
/// The ⋮ stays in its place on a board with no column and is disabled
/// there; the + is always live, so an empty board is never a dead end.
final class KanbanTabStrip extends StatelessWidget {
  /// The strip over [columns], driven by [controller] (null without any).
  const new({
    required this.columns,
    required this.controller,
    required this.onRename,
    required this.onDeleteColumn,
    required this.onAddColumn,
    required this.settings,
    required this.onSetLimit,
    required this.onClearLimit,
    required this.onToggleCollapsed,
    super.key,
  });

  /// The board's columns.
  final List<KanbanColumn> columns;

  /// The limits and collapsed columns of the board (#1489).
  final KanbanSettings settings;

  /// Asks for the card limit of the selected column.
  final VoidCallback onSetLimit;

  /// Takes the selected column's limit away.
  final VoidCallback onClearLimit;

  /// Collapses the selected column, or opens it again.
  final VoidCallback onToggleCollapsed;

  /// Selects the column; null when the board has none.
  final TabController? controller;

  /// Renames the selected column.
  final VoidCallback onRename;

  /// Deletes the selected column.
  final VoidCallback onDeleteColumn;

  /// Asks for the name of a column to add.
  final VoidCallback onAddColumn;

  /// The selected column, or null on a board with none.
  KanbanColumn? get _selected {
    final index = controller?.index;
    return index == null || index >= columns.length ? null : columns[index];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tabs = controller;
    return Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          Expanded(
            child: tabs == null
                ? const SizedBox(height: 48)
                : TabBar(
                    key: const Key('kanban-tabs'),
                    controller: tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      for (var i = 0; i < columns.length; i++)
                        Tab(
                          key: Key('kanban-tab-$i'),
                          height: 48,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    columns[i].name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                KanbanColumnCount(
                                  textKey: Key('kanban-tab-count-$i'),
                                  count: columns[i].cards.length,
                                  limit: settings.limitOf(columns[i].name),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          PopupMenuButton<VoidCallback>(
            key: const Key('kanban-column-menu'),
            enabled: tabs != null,
            tooltip: AppStrings.kanbanColumnActions,
            icon: const Icon(Icons.more_vert),
            onSelected: (run) => run(),
            itemBuilder: (context) => [
              menuItem<VoidCallback>(
                context,
                key: const Key('kanban-column-rename'),
                value: onRename,
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text(AppStrings.actionRename),
                  ],
                ),
              ),
              menuItem<VoidCallback>(
                context,
                key: const Key('kanban-column-limit'),
                value: onSetLimit,
                child: Row(
                  children: [
                    const Icon(Icons.speed_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text(AppStrings.kanbanSetLimit),
                  ],
                ),
              ),
              if (_selected != null &&
                  settings.limitOf(_selected!.name) != null)
                menuItem<VoidCallback>(
                  context,
                  key: const Key('kanban-column-clear-limit'),
                  value: onClearLimit,
                  child: Row(
                    children: [
                      const Icon(Icons.speed_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text(AppStrings.kanbanClearLimit),
                    ],
                  ),
                ),
              menuItem<VoidCallback>(
                context,
                key: const Key('kanban-column-collapse'),
                value: onToggleCollapsed,
                child: Row(
                  children: [
                    Icon(
                      _selected != null && settings.isCollapsed(_selected!.name)
                          ? Icons.unfold_more
                          : Icons.unfold_less,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _selected != null && settings.isCollapsed(_selected!.name)
                          ? AppStrings.kanbanExpandColumn
                          : AppStrings.kanbanCollapseColumn,
                    ),
                  ],
                ),
              ),
              menuItem<VoidCallback>(
                context,
                key: const Key('kanban-column-delete'),
                value: onDeleteColumn,
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 20, color: scheme.error),
                    const SizedBox(width: 12),
                    Text(
                      AppStrings.kanbanDeleteColumn,
                      style: TextStyle(color: scheme.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            key: const Key('kanban-add-column'),
            tooltip: AppStrings.kanbanAddColumn,
            icon: const Icon(Icons.add),
            onPressed: onAddColumn,
          ),
        ],
      ),
    );
  }
}
