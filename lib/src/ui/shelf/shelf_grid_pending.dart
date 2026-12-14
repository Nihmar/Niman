import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Where the library's grid of covers goes (#1523), and what it says until
/// then: the covers, the filters and the sort need the index to know the
/// library's books (#1522), and nothing here stands in for them.
final class ShelfGridPending extends StatelessWidget {
  /// The state in the grid's place.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.grid_view_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.shelfGridPending,
            key: const Key('shelf-grid-pending'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
