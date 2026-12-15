import 'package:flutter/material.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';

/// EPUB, PDF and Comics: the kind of file (#1523). Choosing the kind in force
/// again turns it off.
final class ShelfKindChips extends StatelessWidget {
  /// The chips over [controls]; keys `shelf-kind-epub`, `shelf-kind-pdf` and
  /// `shelf-kind-comic`.
  const new({required this.controls, super.key});

  /// What the chips show and change.
  final ShelfControls controls;

  @override
  Widget build(BuildContext context) {
    final filter = controls.filter;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final kind in BookKind.values)
          ShelfChip(
            key: Key('shelf-kind-${kind.name}'),
            label: ShelfLabels.kind(kind),
            selected: filter.kind == kind,
            onTap: () => controls.onFilter(
              filter.copyWith(kind: () => filter.kind == kind ? null : kind),
            ),
          ),
      ],
    );
  }
}
