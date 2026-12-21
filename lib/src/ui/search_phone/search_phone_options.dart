import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/ui/menu_choice_item.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/search_help_dialog.dart';
import 'package:niman/src/ui/search_order_button.dart' show searchOrderLabel;
import 'package:niman/src/ui/strings.dart';

/// What the menu at the end of the phone's query box can do besides what the
/// chips do.
enum _Option { words, contains, tags, help }

/// The ⋮ in the phone's query box: the order of the notes, whole words or
/// contains, the Tags screen and the grammar of the box — what the row under
/// the box holds where a pointer aims, and a phone has no room for.
final class SearchPhoneOptions extends StatelessWidget {
  /// The menu, with [order] and [contains] checked; [onOrder] is null while
  /// the results cannot be in another order, and [onOpenTags] null where there
  /// is no Tags screen.
  const new({
    required this.order,
    required this.onOrder,
    required this.contains,
    required this.onContainsChanged,
    required this.onOpenTags,
    super.key,
  });

  /// The order of the notes.
  final SearchOrder order;

  /// Puts the notes in another order; null while they can be in one only.
  final ValueChanged<SearchOrder>? onOrder;

  /// Whether the search is a contains scan rather than whole words.
  final bool contains;

  /// Switches between whole words (false) and contains (true).
  final ValueChanged<bool> onContainsChanged;

  /// Opens the Tags screen, or null.
  final VoidCallback? onOpenTags;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Object>(
      key: const Key('search-options'),
      tooltip: AppStrings.tabMore,
      icon: const Icon(Icons.more_vert),
      onSelected: (choice) => _selected(context, choice),
      itemBuilder: (context) => [
        menuItem<Object>(
          context,
          enabled: false,
          child: Text(AppStrings.todoSortTooltip),
        ),
        for (final choice in SearchOrder.values)
          menuChoiceItem<Object>(
            context,
            key: Key('search-order-${choice.name}'),
            value: choice,
            checked: choice == order,
            enabled: onOrder != null,
            label: searchOrderLabel(choice),
          ),
        menuDivider(context),
        for (final (option, label) in [
          (_Option.words, AppStrings.searchModeWords),
          (_Option.contains, AppStrings.searchModeContains),
        ])
          menuChoiceItem<Object>(
            context,
            key: Key('search-options-${option.name}'),
            value: option,
            checked: (option == _Option.contains) == contains,
            label: label,
          ),
        menuDivider(context),
        if (onOpenTags != null)
          menuItem<Object>(
            context,
            key: const Key('open-tags'),
            value: _Option.tags,
            child: Text(AppStrings.openTagsTooltip),
          ),
        menuItem<Object>(
          context,
          key: const Key('search-help'),
          value: _Option.help,
          child: Text(AppStrings.searchHelpTitle),
        ),
      ],
    );
  }

  void _selected(BuildContext context, Object choice) {
    switch (choice) {
      case SearchOrder():
        onOrder?.call(choice);
      case _Option.words:
        onContainsChanged(false);
      case _Option.contains:
        onContainsChanged(true);
      case _Option.tags:
        onOpenTags?.call();
      case _Option.help:
        unawaited(showSearchHelp(context));
    }
  }
}
