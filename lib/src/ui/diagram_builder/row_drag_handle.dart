import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The handle a row is dragged by: 48 dp, named for a screen reader.
final class RowDragHandle extends StatelessWidget {
  /// The handle of the row at [index] of a reorderable list.
  const new({required this.index, super.key});

  /// The row's index.
  final int index;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: AppStrings.diagramBuilderDragHandle,
      child: Tooltip(
        message: AppStrings.diagramBuilderDragHandle,
        child: SizedBox(
          width: 40,
          height: 48,
          child: Icon(
            Icons.drag_indicator,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );
}
