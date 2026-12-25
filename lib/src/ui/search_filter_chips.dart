import 'package:flutter/material.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The filters of the query in the box, as chips under it (#1502): what was
/// recognised, in the short form it is typed in, each one taken out of the
/// text by its own delete button.
final class SearchFilterChips extends StatelessWidget {
  /// Creates the chips of [filters].
  const new({required this.filters, required this.onRemove, super.key});

  /// The filters, in the order they were typed.
  final List<QueryFilter> filters;

  /// Takes a filter out of the text.
  final void Function(QueryFilter filter) onRemove;

  @override
  Widget build(BuildContext context) {
    if (filters.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 6,
        children: [
          for (final filter in filters)
            InputChip(
              key: Key('search-chip-${filter.label}'),
              avatar: Icon(_icon(filter.kind), size: 16),
              label: Text(filter.label),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onDeleted: () => onRemove(filter),
            ),
        ],
      ),
    );
  }

  static IconData _icon(FilterKind kind) => switch (kind) {
    FilterKind.tag => Icons.sell_outlined,
    FilterKind.field => Icons.tune,
    FilterKind.folder => Icons.folder_outlined,
    FilterKind.modified => Icons.edit_calendar_outlined,
    FilterKind.created => Icons.event_outlined,
    FilterKind.hasLinks => Icons.link,
    FilterKind.hasTasks => Icons.check_box_outlined,
    FilterKind.linksTo => Icons.call_made,
  };
}
