import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/ui/menu_choice_item.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_sort_toggle.dart' show sortOrderLabel;

/// The order of the search results (#1462, #1506): relevance, last modified
/// or name, in a menu that checks the one in use.
final class SearchOrderButton extends StatelessWidget {
  /// Creates the menu with [order] checked; with no [onChanged] it stays in
  /// its place, disabled: the results cannot be put in another order.
  const new({required this.order, required this.onChanged, super.key});

  /// The order in use.
  final SearchOrder order;

  /// Takes the order chosen.
  final ValueChanged<SearchOrder>? onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<SearchOrder>(
    key: const Key('search-order'),
    tooltip: AppStrings.todoSortTooltip,
    icon: const Icon(Icons.sort),
    style: const ButtonStyle(visualDensity: VisualDensity.compact),
    enabled: onChanged != null,
    onSelected: onChanged,
    itemBuilder: (context) => [
      for (final choice in SearchOrder.values)
        menuChoiceItem(
          context,
          key: Key('search-order-${choice.name}'),
          value: choice,
          checked: choice == order,
          label: searchOrderLabel(choice),
        ),
    ],
  );
}

/// What a menu calls [order].
String searchOrderLabel(SearchOrder order) => switch (order) {
  SearchOrder.relevance => AppStrings.searchOrderRelevance,
  SearchOrder.modified => sortOrderLabel(TreeOrder.modified),
  SearchOrder.name => sortOrderLabel(TreeOrder.name),
};
