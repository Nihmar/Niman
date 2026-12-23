import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The **⋮** menu of a narrow library book's page (#1524): what the buttons
/// have no room for. Nothing when there is nothing to offer.
final class LocalBookMenu extends StatelessWidget {
  /// A menu with **Read again from the start**, **Open note**, **Edit
  /// details…**, **Set cover…** and, apart, **Delete**; a null one is left
  /// out.
  const new({
    required this.onReadAgain,
    required this.onOpenNote,
    this.onEditDetails,
    this.onSetCover,
    this.rewriteBar,
    this.onDelete,
    super.key,
  });

  /// Opens the book at its start; null when the book has no place.
  final VoidCallback? onReadAgain;

  /// Opens the companion note; null when there is none.
  final VoidCallback? onOpenNote;

  /// Asks what the book is to say of itself; null when it cannot be changed.
  final VoidCallback? onEditDetails;

  /// Asks for a cover for the book; null when it cannot be given one.
  final VoidCallback? onSetCover;

  /// Why the book would not take either now: the two are greyed with it.
  final String? rewriteBar;

  /// Deletes the book; null where nothing can be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final again = onReadAgain;
    final note = onOpenNote;
    final edit = onEditDetails;
    final cover = onSetCover;
    final delete = onDelete;
    final others = [again, note, edit, cover].nonNulls.isNotEmpty;
    if (!others && delete == null) return const SizedBox.shrink();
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
        if (edit != null)
          _rewrite(
            context,
            'local-book-menu-edit',
            AppStrings.epubDetailsMenu,
            edit,
          ),
        if (cover != null)
          _rewrite(
            context,
            'local-book-menu-cover',
            AppStrings.epubCoverMenu,
            cover,
          ),
        if (delete != null) ...[
          if (others) menuDivider(context),
          menuItem(
            context,
            key: const Key('local-book-menu-delete'),
            value: delete,
            child: Text(
              AppStrings.actionDelete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }

  PopupMenuItem<VoidCallback> _rewrite(
    BuildContext context,
    String key,
    String label,
    VoidCallback run,
  ) {
    final why = rewriteBar;
    return menuItem(
      context,
      key: Key(key),
      value: run,
      enabled: why == null,
      child: why == null
          ? Text(label)
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  Text(why, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
    );
  }
}
