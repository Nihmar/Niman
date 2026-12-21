/// The tree column's sort control (issue #100, split out of `shell.dart`):
/// the orders in a menu, on the column's header and on the phone's Files app
/// bar.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/ui/menu_choice_item.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The tree's sort control: the orders in a menu, with the chevron turned
/// to say the direction (#726).
///
/// It sits in the column's header and, on a phone, in the Files app bar;
/// both show the same control over the same setting. Choosing an order keeps
/// the direction that is on — the two menu entries under the divider are how
/// it turns over.
///
/// Where the app bar has no room for the `TreeViewToggle` pair, passing
/// [view] and [onView] puts the view at the top of this same menu: a
/// **View** heading and the two choices (#727).
final class TreeSortToggle extends StatelessWidget {
  /// Creates the control; [sort] is the order in force.
  const new({
    required this.sort,
    required this.onSort,
    this.view,
    this.onView,
    super.key,
  });

  /// The order and direction in force.
  final TreeSort sort;

  /// Applies what the menu chose; the shell persists it.
  final ValueChanged<TreeSort> onSort;

  /// The view in force, when the menu carries the switch (#727).
  final TreeView? view;

  /// Applies the view chosen from the menu; null hides the group.
  final ValueChanged<TreeView>? onView;

  @override
  Widget build(BuildContext context) {
    final view = this.view;
    final onView = this.onView;
    return PopupMenuButton<Object>(
      key: const Key('toggle-sort'),
      // Its name, as a tooltip and to a screen reader: without one both
      // fall back to Flutter's generic "Show menu" (#785). The to-do
      // list's sort button already says it, in every language — and where
      // the menu carries the view pair too (#727) the name says both,
      // from the two words every locale already has: a third label for
      // the one control would be a string nothing else reads.
      tooltip: view == null
          ? AppStrings.todoSortTooltip
          : '${AppStrings.todoSortTooltip} · ${AppStrings.viewGroup}',
      icon: AnimatedRotation(
        turns: sort.descending ? 0.5 : 0,
        duration: const Duration(milliseconds: 180),
        child: const Icon(Icons.unfold_more),
      ),
      onSelected: (choice) {
        if (choice is TreeSort) {
          onSort(choice);
        } else if (choice is TreeView) {
          onView?.call(choice);
        }
      },
      itemBuilder: (context) => [
        if (view != null && onView != null) ...[
          _menuHeading(context, AppStrings.viewGroup),
          menuChoiceItem<Object>(
            context,
            key: const Key('view-list'),
            value: TreeView.list,
            checked: view == TreeView.list,
            label: AppStrings.viewList,
          ),
          menuChoiceItem<Object>(
            context,
            key: const Key('view-grid'),
            value: TreeView.grid,
            checked: view == TreeView.grid,
            label: AppStrings.viewGrid,
          ),
          menuDivider(context),
        ],
        for (final order in TreeOrder.values)
          menuChoiceItem<Object>(
            context,
            key: Key('sort-${order.name}'),
            value: TreeSort.of(order, descending: sort.descending),
            checked: order == sort.order,
            label: sortOrderLabel(order),
          ),
        menuDivider(context),
        menuChoiceItem<Object>(
          context,
          key: const Key('sort-ascending'),
          value: TreeSort.of(sort.order, descending: false),
          checked: !sort.descending,
          label: AppStrings.sortAscending,
        ),
        menuChoiceItem<Object>(
          context,
          key: const Key('sort-descending'),
          value: TreeSort.of(sort.order, descending: true),
          checked: sort.descending,
          label: AppStrings.sortDescending,
        ),
      ],
    );
  }

  /// The small heading over a group, as the mockup's **View** (#727).
  PopupMenuItem<Object> _menuHeading(BuildContext context, String label) {
    return menuItem<Object>(
      context,
      enabled: false,
      height: pointerDense(Theme.of(context)) ? 24 : 28,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// What an order reads as in the sort menu.
String sortOrderLabel(TreeOrder order) => switch (order) {
  // The frames of the Home whose fields these names are (#535): one word
  // each, in every language the app already speaks.
  TreeOrder.name => AppStrings.homeSearchName,
  TreeOrder.modified => AppStrings.sortLastModified,
  TreeOrder.created => AppStrings.sortDateCreated,
  TreeOrder.size => AppStrings.sortSize,
};
