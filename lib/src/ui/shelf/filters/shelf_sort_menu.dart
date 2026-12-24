import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_choice_row.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// The order of the grid and its direction, in the menu that checks the ones
/// in force (#1523).
final class ShelfSortMenu extends StatelessWidget {
  /// The menu over [controls]; its keys are `shelf-sort`, `shelf-sort-0` to
  /// `shelf-sort-7` in the order of [ShelfSort], and `shelf-sort-ascending`
  /// and `shelf-sort-descending`.
  const new({required this.controls, super.key});

  /// What the menu shows and changes.
  final ShelfControls controls;

  Future<void> _open(BuildContext context) async {
    final picked = await showActionSheet<Object>(
      context,
      title: AppStrings.shelfSort,
      anchor: menuAnchorOf(context),
      items: (sheet) => [
        for (final (index, sort) in ShelfSort.values.indexed)
          ShelfChoiceRow(
            key: Key('shelf-sort-$index'),
            label: ShelfLabels.sort(sort),
            checked: sort == controls.sort,
            onTap: () => Navigator.of(sheet).pop(sort),
          ),
        const Divider(height: 1),
        ShelfChoiceRow(
          key: const Key('shelf-sort-ascending'),
          label: AppStrings.sortAscending,
          checked: !controls.descending,
          onTap: () => Navigator.of(sheet).pop(false),
        ),
        ShelfChoiceRow(
          key: const Key('shelf-sort-descending'),
          label: AppStrings.sortDescending,
          checked: controls.descending,
          onTap: () => Navigator.of(sheet).pop(true),
        ),
      ],
    );
    if (picked is ShelfSort) controls.onSort(picked);
    if (picked is bool) controls.onDescending(picked);
  }

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => ShelfChip(
      key: const Key('shelf-sort'),
      label: ShelfLabels.sort(controls.sort),
      menu: true,
      icon: controls.descending ? Icons.arrow_downward : Icons.arrow_upward,
      onTap: () => _open(context),
    ),
  );
}
