import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The handle a row is dragged by: 48 dp high, named for a screen reader.
final class RowDragHandle extends StatelessWidget {
  /// The handle of the row at [index] of a reorderable list.
  const new({required this.index, this.width = 40, super.key});

  /// The row's index.
  final int index;

  /// How wide the handle answers: 40 dp in a row packed with fields.
  final double width;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: AppStrings.diagramBuilderDragHandle,
      child: Tooltip(
        message: AppStrings.diagramBuilderDragHandle,
        child: SizedBox(
          width: width,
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
