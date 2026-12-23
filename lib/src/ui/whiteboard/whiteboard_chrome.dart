/// The whiteboard surface's chrome (#1609): the bar of tools at the foot and
/// the view a broken file gets, as its text with the reason.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The tools at the foot of a whiteboard surface.
final class WhiteboardToolbar extends StatelessWidget {
  /// The bar over the surface.
  const new({
    required this.canUndo,
    required this.onAddText,
    required this.onUndo,
    required this.onZoomOut,
    required this.onZoomIn,
    required this.onFit,
    super.key,
  });

  /// Whether there is an edit to undo.
  final bool canUndo;

  /// Adds a text card at the middle of the view.
  final VoidCallback onAddText;

  /// Takes back the last edit.
  final VoidCallback onUndo;

  /// Zooms the surface out.
  final VoidCallback onZoomOut;

  /// Zooms the surface in.
  final VoidCallback onZoomIn;

  /// Fits every card on the screen.
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('whiteboard-toolbar'),
      elevation: 4,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const Key('whiteboard-add-text'),
              tooltip: AppStrings.whiteboardAddText,
              icon: const Icon(Icons.note_add_outlined),
              onPressed: onAddText,
            ),
            IconButton(
              key: const Key('whiteboard-undo'),
              tooltip: AppStrings.actionUndo,
              icon: const Icon(Icons.undo),
              onPressed: canUndo ? onUndo : null,
            ),
            IconButton(
              key: const Key('whiteboard-zoom-out'),
              tooltip: AppStrings.zoomOut,
              icon: const Icon(Icons.zoom_out),
              onPressed: onZoomOut,
            ),
            IconButton(
              key: const Key('whiteboard-zoom-in'),
              tooltip: AppStrings.zoomIn,
              icon: const Icon(Icons.zoom_in),
              onPressed: onZoomIn,
            ),
            IconButton(
              key: const Key('whiteboard-fit'),
              tooltip: AppStrings.whiteboardFit,
              icon: const Icon(Icons.fit_screen_outlined),
              onPressed: onFit,
            ),
          ],
        ),
      ),
    );
  }
}

/// A file that is not JSON Canvas, shown as its text with the reason.
final class WhiteboardUnreadableView extends StatelessWidget {
  /// The broken file as [unread] says.
  const new({required this.unread, super.key});

  /// What is wrong, and the file's text when it was read.
  final WhiteboardUnreadable unread;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: const Key('whiteboard-unreadable'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.whiteboardUnreadable,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              unread.reason,
              key: const Key('whiteboard-unreadable-reason'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('whiteboard-unreadable-text'),
                child: SelectableText(
                  unread.text ?? '',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
