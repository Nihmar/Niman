import 'package:flutter/material.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/ui/search_filter_chips.dart';
import 'package:niman/src/ui/strings.dart';

/// The top of the phone's Search page: one search bar with the way back, the
/// words, Clear and the ⋮ menu, in the place of an app bar; the chips of the
/// filters in it below, and the replace panel in replace mode.
final class SearchPhoneField extends StatelessWidget {
  /// The field over [query], with [options] at its end.
  const new({
    required this.onBack,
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

  /// Leaves the page.
  final VoidCallback onBack;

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
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          SearchBar(
            key: const Key('search-query'),
            controller: query,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSubmitted(),
            hintText: AppStrings.searchHint,
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: WidgetStatePropertyAll(
              colors.surfaceContainerHigh,
            ),
            constraints: const BoxConstraints(minHeight: 56),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 4),
            ),
            leading: BackButton(
              key: const Key('search-back'),
              onPressed: onBack,
            ),
            // Clear comes and goes at the left of the menu, which keeps the
            // end: nothing moves under a thumb already on it.
            trailing: [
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
          SearchFilterChips(filters: filters, onRemove: onRemoveFilter),
          ?panel,
        ],
      ),
    );
  }
}
