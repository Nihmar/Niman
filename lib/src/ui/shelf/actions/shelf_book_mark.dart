import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection.dart';

/// Whether a book is selected, drawn over its cover while there is a
/// selection: its box in the corner, and an outline and a tint once it is
/// taken. It lies over the cover and takes no room, so nothing moves when a
/// selection starts.
final class ShelfBookMark extends StatelessWidget {
  /// The mark of the book at [path] in [selection].
  const new({required this.path, required this.selection, super.key});

  /// The book's library-relative path.
  final String path;

  /// The books selected.
  final ShelfSelection selection;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ListenableBuilder(
      listenable: selection.marks,
      builder: (context, _) {
        if (!selection.selecting) return const SizedBox.expand();
        final scheme = Theme.of(context).colorScheme;
        final marked = selection.contains(path);
        return DecoratedBox(
          key: Key('shelf-mark-$path'),
          decoration: BoxDecoration(
            color: marked ? scheme.primary.withValues(alpha: 0.16) : null,
            borderRadius: BorderRadius.circular(3),
            border: marked ? Border.all(color: scheme.primary, width: 3) : null,
          ),
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  marked ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 22,
                  color: marked ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
