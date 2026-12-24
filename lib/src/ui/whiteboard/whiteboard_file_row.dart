import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/links/stem_rank.dart' show folderOf;
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_drag.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// A file of the library offered to a whiteboard: its kind, its name, where
/// it is, and whether the whiteboard has it already.
final class WhiteboardFileRow extends StatelessWidget {
  /// The row of the file at library-relative [path].
  const new({
    required this.path,
    required this.onTap,
    this.here = false,
    this.selected = false,
    this.draggable = false,
    this.name,
    this.icon,
    this.about,
    super.key,
  });

  /// The file.
  final String path;

  /// Chosen.
  final VoidCallback onTap;

  /// Whether the whiteboard has a card of it.
  final bool here;

  /// Whether the keys are on it.
  final bool selected;

  /// Whether it can be dragged onto the whiteboard, as a row of the tree is.
  final bool draggable;

  /// What it is called, when it is not its file's name.
  final String? name;

  /// Its icon, when it is not its file's.
  final IconData? icon;

  /// What is said of it under its name, in the place of its folder.
  final String? about;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final about = this.about ?? folderOf(path);
    final row = ListTile(
      key: Key('whiteboard-note-$path'),
      dense: true,
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      selectedColor: theme.colorScheme.onSecondaryContainer,
      leading: Icon(
        icon ?? fileIconFor(path),
        size: 20,
        color: here ? muted : null,
      ),
      title: Text(
        name ?? whiteboardFileName(path),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: here ? TextStyle(color: muted) : null,
      ),
      subtitle: about.isEmpty
          ? null
          : Text(about, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: here
          ? Tooltip(
              message: AppStrings.whiteboardAlreadyHere,
              excludeFromSemantics: true,
              child: Icon(
                Icons.check_circle_outline,
                semanticLabel: AppStrings.whiteboardAlreadyHere,
                size: 18,
                color: muted,
              ),
            )
          : null,
      onTap: onTap,
    );
    if (!draggable) return row;
    // The data of a dragged tree row, which the surface takes already.
    final data = [path];
    final feedback = _Feedback(path: path);
    if (TreeRowDrag.holdToDrag) {
      return LongPressDraggable<List<String>>(
        data: data,
        feedback: feedback,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        child: row,
      );
    }
    return Draggable<List<String>>(
      data: data,
      feedback: feedback,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      // The wheel and the trackpad scroll the list.
      allowedButtonsFilter: (buttons) => buttons == kPrimaryButton,
      child: row,
    );
  }
}

final class _Feedback extends StatelessWidget {
  const new({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 4,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(fileIconFor(path), size: 18),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Text(
              whiteboardFileName(path),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}
