import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/ui/menu_choice_item.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/search_help_dialog.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/search_order_button.dart' show searchOrderLabel;
import 'package:niman/src/ui/strings.dart';

/// What the menu at the end of the phone's query box can do besides what the
/// chips do.
enum _Option { replace, save, palette, words, contains, tags, help }

/// The ⋮ in the phone's search bar: Replace, the bookmark of the query, the
/// command palette, the order of the notes, whole words or contains, the Tags
/// screen and the grammar of the box — what a row of buttons holds where a
/// pointer aims, and a phone has no room for.
final class SearchPhoneOptions extends StatelessWidget {
  /// The menu over [query], with [order] and [contains] checked; [onReplace]
  /// is null while there is nothing to replace, [onOrder] while
  /// the results cannot be in another order, and [onOpenTags] null where there
  /// is no Tags screen.
  const new({
    required this.query,
    required this.memory,
    required this.onReplace,
    required this.onPalette,
    required this.order,
    required this.onOrder,
    required this.contains,
    required this.onContainsChanged,
    required this.onOpenTags,
    super.key,
  });

  /// The query box's text, which the bookmark saves.
  final TextEditingController query;

  /// Where the saved searches are kept.
  final SearchMemory memory;

  /// Replaces the query's words across the matching notes, or null.
  final VoidCallback? onReplace;

  /// Opens the command palette.
  final VoidCallback onPalette;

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
          key: const Key('search-replace'),
          value: _Option.replace,
          enabled: onReplace != null,
          child: Text(AppStrings.replaceTooltip),
        ),
        menuItem<Object>(
          context,
          key: const Key('search-save'),
          value: _Option.save,
          enabled: query.text.trim().isNotEmpty,
          child: Text(
            memory.isSavedQuery(query.text.trim())
                ? AppStrings.searchUnsaveQuery
                : AppStrings.searchSaveQuery,
          ),
        ),
        menuItem<Object>(
          context,
          key: const Key('search-open-palette'),
          value: _Option.palette,
          child: Text(AppStrings.commandPaletteTitle),
        ),
        menuDivider(context),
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
      case _Option.replace:
        onReplace?.call();
      case _Option.save:
        memory.toggleSaved(query.text.trim());
      case _Option.palette:
        onPalette();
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
