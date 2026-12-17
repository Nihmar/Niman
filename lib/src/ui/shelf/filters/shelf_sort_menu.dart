import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/filters/shelf_menu_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// The order of the grid, in the menu that checks the one in use (#1523).
final class ShelfSortMenu extends StatelessWidget {
  /// The menu over [controls]; its keys are `shelf-sort` and `shelf-sort-0`
  /// to `shelf-sort-4`, in the order of [ShelfSort].
  const new({required this.controls, super.key});

  /// What the menu shows and changes.
  final ShelfControls controls;

  @override
  Widget build(BuildContext context) => ShelfMenuChip<ShelfSort>(
    name: 'shelf-sort',
    label: ShelfLabels.sort(controls.sort),
    title: AppStrings.shelfSort,
    current: controls.sort,
    choices: [
      for (final sort in ShelfSort.values) (sort, ShelfLabels.sort(sort)),
    ],
    onPicked: controls.onSort,
  );
}
