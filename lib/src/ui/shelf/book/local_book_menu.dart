import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The **⋮** menu of a narrow library book's page (#1524): what the buttons
/// have no room for. Nothing when there is nothing to offer.
final class LocalBookMenu extends StatelessWidget {
  /// A menu with **Read again from the start**, **Open note** and **Set
  /// cover…**; a null one is left out.
  const new({
    required this.onReadAgain,
    required this.onOpenNote,
    this.onSetCover,
    super.key,
  });

  /// Opens the book at its start; null when the book has no place.
  final VoidCallback? onReadAgain;

  /// Opens the companion note; null when there is none.
  final VoidCallback? onOpenNote;

  /// Asks for a cover for the book; null when it cannot be given one.
  final VoidCallback? onSetCover;

  @override
  Widget build(BuildContext context) {
    final again = onReadAgain;
    final note = onOpenNote;
    final cover = onSetCover;
    if (again == null && note == null && cover == null) {
      return const SizedBox.shrink();
    }
    return PopupMenuButton<VoidCallback>(
      key: const Key('local-book-menu'),
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        if (again != null)
          menuItem(
            context,
            value: again,
            child: Text(AppStrings.shelfReadAgain),
          ),
        if (note != null)
          menuItem(
            context,
            value: note,
            child: Text(AppStrings.annotationOpenNote),
          ),
        if (cover != null)
          menuItem(
            context,
            key: const Key('local-book-menu-cover'),
            value: cover,
            child: Text(AppStrings.epubCoverMenu),
          ),
      ],
    );
  }
}
