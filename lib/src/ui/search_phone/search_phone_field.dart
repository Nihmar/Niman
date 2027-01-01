import 'package:flutter/material.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/search_filter_chips.dart';
import 'package:niman/src/ui/strings.dart';

/// The phone's query box: the field with its Clear and its ⋮ menu, the chips
/// of the filters in the box under it, and the replace panel in replace mode.
/// Replace and the bookmark are on the app bar, Filters among the chips.
final class SearchPhoneField extends StatelessWidget {
  /// The field over [query], with [options] at its end.
  const new({
    required this.query,
    required this.focusNode,
    required this.filters,
    required this.onRemoveFilter,
    required this.onSubmitted,
    required this.onClear,
    required this.options,
    required this.panel,
    super.key,
  });

  /// The query box's text.
  final TextEditingController query;

  /// The query box's focus, whose keys step through the hits.
  final FocusNode focusNode;

  /// The filters in the box.
  final List<QueryFilter> filters;

  /// Takes a filter out of the box.
  final void Function(QueryFilter filter) onRemoveFilter;

  /// The search action of a touch keyboard.
  final VoidCallback onSubmitted;

  /// Empties the box.
  final VoidCallback onClear;

  /// The menu at the field's end.
  final Widget options;

  /// The replace panel under the field, or null outside replace mode.
  final Widget? panel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          TextField(
            key: const Key('search-query'),
            controller: query,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSubmitted(),
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              prefixIcon: Icon(
                filters.isNotEmpty ? Icons.filter_alt_outlined : Icons.search,
              ),
              // Clear comes and goes at the left of the menu, which keeps the
              // end: nothing moves under a thumb already on it.
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListenableBuilder(
                    listenable: query,
                    builder: (context, _) => query.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            key: const Key('search-clear'),
                            tooltip: MaterialLocalizations.of(context)
                                .clearButtonTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: onClear,
                          ),
                  ),
                  options,
                ],
              ),
              border: const OutlineInputBorder(),
            ),
          ),
          SearchFilterChips(filters: filters, onRemove: onRemoveFilter),
          ?panel,
        ],
      ),
    );
  }
}
