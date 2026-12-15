import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The button that opens the Filters sheet (#1523): its icon is filled while
/// a filter that the row does not show is on.
final class ShelfFiltersButton extends StatelessWidget {
  /// The button; [on] says a filter in the sheet is on.
  const new({required this.on, required this.onPressed, super.key});

  /// Whether a filter of the sheet is on.
  final bool on;

  /// Opens the sheet.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('shelf-filters'),
    tooltip: AppStrings.shelfFilters,
    isSelected: on,
    icon: const Icon(Icons.filter_alt_outlined),
    selectedIcon: const Icon(Icons.filter_alt),
    onPressed: onPressed,
  );
}
