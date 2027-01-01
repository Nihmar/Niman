import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/search_filter_chips.dart';
import 'package:niman/src/ui/search_filters_button.dart';
import 'package:niman/src/ui/search_help_dialog.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/search_order_button.dart';
import 'package:niman/src/ui/search_phone/search_phone_field.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
import 'package:niman/src/ui/search_phone/search_phone_options.dart';
import 'package:niman/src/ui/search_replace_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The top of the Search screen: the query box with its Clear and, where
/// a pointer aims, its Words/Contains toggle (#712), the row under it
/// with the segmented mode, the order (#1506), the Filters and the help
/// (#1502), Replace and Tags, the chips of the filters in the box, and the
/// replace panel when replace mode is on.
final class SearchQueryBar extends StatelessWidget {
  /// Creates the bar over [query].
  const new({
    required this.query,
    required this.memory,
    required this.focusNode,
    required this.dense,
    required this.contains,
    required this.session,
    required this.filters,
    required this.onAddFilter,
    required this.onRemoveFilter,
    required this.canReplace,
    required this.onSubmitted,
    required this.onClear,
    required this.onContainsChanged,
    required this.onReplace,
    required this.onOpenTags,
    required this.panel,
    required this.order,
    required this.onOrder,
    this.save,
    this.phone,
    super.key,
  });

  /// The query box's text.
  final TextEditingController query;

  /// The query box's focus, whose keys step through the hits.
  final FocusNode focusNode;

  /// Whether the mode is a toggle in the field rather than a segmented
  /// row: where the platform is a pointer, and where the pane is narrow.
  final bool dense;

  /// Whether the search is a contains scan rather than whole words.
  final bool contains;

  /// The open library, for what the Filters menu picks from.
  final LibrarySession session;

  /// The filters in the box: chips under the row, and the field's icon
  /// says the box is filtering.
  final List<QueryFilter> filters;

  /// Adds the text of a filter to the box.
  final ValueChanged<String> onAddFilter;

  /// Takes a filter out of the box.
  final void Function(QueryFilter filter) onRemoveFilter;

  /// Whether the Replace button shows.
  final bool canReplace;

  /// The search action of a touch keyboard.
  final VoidCallback onSubmitted;

  /// Empties the box.
  final VoidCallback onClear;

  /// Switches between whole words (false) and contains (true).
  final ValueChanged<bool> onContainsChanged;

  /// Enters replace mode across every matching note.
  final VoidCallback onReplace;

  /// Opens the Tags screen; the tags button shows only when set.
  final VoidCallback? onOpenTags;

  /// The replace panel under the row, or null outside replace mode.
  final Widget? panel;

  /// The order of the results.
  final SearchOrder order;

  /// Puts the results in another order; null while they can be in one only.
  final ValueChanged<SearchOrder>? onOrder;

  /// The button that saves the query (#1462), after the Filters and the help
  /// wherever they are; null shows none.
  final Widget? save;

  /// Where the saved searches are kept.
  final SearchMemory memory;

  /// Set where this is the phone's page: one search bar with the way back,
  /// its ⋮ menu holding Replace, the bookmark, the palette, the order, the
  /// mode, Tags and the help, and Filters left to the chips.
  final SearchPhoneHost? phone;

  @override
  Widget build(BuildContext context) {
    if (phone case final phone?) {
      return SearchPhoneField(
        onBack: phone.onBack,
        query: query,
        focusNode: focusNode,
        filters: filters,
        onRemoveFilter: onRemoveFilter,
        onSubmitted: onSubmitted,
        onClear: onClear,
        panel: panel,
        options: SearchPhoneOptions(
          query: query,
          memory: memory,
          onReplace: canReplace ? onReplace : null,
          onPalette: () => phone.onPalette(context),
          order: order,
          onOrder: onOrder,
          contains: contains,
          onContainsChanged: onContainsChanged,
          onOpenTags: onOpenTags,
        ),
      );
    }
    // The Filters menu, the help and the bookmark of a saved search (#1462):
    // in the row after Replace where a pointer aims, in the field itself on a
    // phone, where the row has no room — and the help is in the Filters menu,
    // to leave the field room for the text.
    final tools = [
      SearchFiltersButton(session: session, onAdd: onAddFilter, help: !dense),
      if (dense) const SearchHelpButton(),
      ?save,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          TextField(
            key: const Key('search-query'),
            controller: query,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            // The search action of a touch keyboard (a hardware
            // Enter is the focus node's).
            onSubmitted: (_) => onSubmitted(),
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              // The icon says which of the two the box is doing, so a
              // filter that matched is visible before the results are.
              prefixIcon: Icon(
                filters.isNotEmpty ? Icons.filter_alt_outlined : Icons.search,
              ),
              suffixIcon: dense || query.text.isNotEmpty || tools.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      // The row is anchored at the field's end and
                      // grows leftwards: Clear, which comes and
                      // goes, sits on that side, so the toggle at
                      // the end never moves under a pointer on it
                      // (#782). Beside the toggle it is as compact
                      // as the toggle, or the field would grow
                      // taller and shift the toggle down.
                      children: [
                        if (query.text.isNotEmpty)
                          IconButton(
                            key: const Key('search-clear'),
                            icon: const Icon(Icons.close),
                            visualDensity: VisualDensity.compact,
                            onPressed: onClear,
                          ),
                        if (!dense) ...tools,
                        if (dense) _modeToggle(),
                      ],
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              // Words or contains is a toggle inside the field where a
              // pointer aims (#712); a phone keeps the segmented row.
              // It takes what the buttons leave: its two words are cut before
              // the row is wider than a narrow phone.
              Expanded(
                child: dense
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _modeSwitch(),
                      ),
              ),
              SearchOrderButton(order: order, onChanged: onOrder),
              if (canReplace) SearchReplaceButton(onPressed: onReplace),
              if (dense) ...tools,
              if (onOpenTags != null)
                IconButton(
                  key: const Key('open-tags'),
                  tooltip: AppStrings.openTagsTooltip,
                  icon: const Icon(Icons.sell_outlined),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onOpenTags,
                ),
            ],
          ),
          SearchFilterChips(filters: filters, onRemove: onRemoveFilter),
          ?panel,
        ],
      ),
    );
  }

  /// Words/contains as a segmented button, on a phone.
  Widget _modeSwitch() => SegmentedButton<bool>(
    key: const Key('search-mode'),
    segments: [
      for (final (value, label) in [
        (false, AppStrings.searchModeWords),
        (true, AppStrings.searchModeContains),
      ])
        ButtonSegment(
          value: value,
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    selected: {contains},
    onSelectionChanged: (selection) => onContainsChanged(selection.single),
    showSelectedIcon: false,
    style: const ButtonStyle(visualDensity: VisualDensity.compact),
  );

  /// Words/contains as a toggle in the query field, where a pointer aims
  /// (#712): selected means contains, unselected means whole words.
  Widget _modeToggle() => IconButton(
    key: const Key('search-mode-toggle'),
    tooltip: contains
        ? AppStrings.searchModeContains
        : AppStrings.searchModeWords,
    isSelected: contains,
    visualDensity: VisualDensity.compact,
    icon: const Icon(Icons.abc),
    onPressed: () => onContainsChanged(!contains),
  );
}
