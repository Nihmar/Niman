/// The whiteboard surface's chrome (#1609): the bar of tools at the foot and
/// the view a broken file gets, as its text with the reason.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The tools at the foot of a whiteboard surface.
final class WhiteboardToolbar extends StatelessWidget {
  /// The bar over the surface.
  const new({
    required this.canUndo,
    required this.canRedo,
    required this.onAddText,
    required this.onAddNote,
    required this.onAddLink,
    required this.onAddGroup,
    required this.onEdit,
    required this.onColor,
    required this.onUndo,
    required this.onRedo,
    required this.onDelete,
    required this.onConnect,
    required this.connecting,
    required this.listMode,
    required this.onToggleList,
    required this.onBringFront,
    required this.onSendBack,
    required this.onTurnIntoNote,
    required this.onZoomOut,
    required this.onZoomIn,
    required this.onFit,
    super.key,
  });

  /// Whether there is an edit to undo.
  final bool canUndo;

  /// Whether there is an undone edit to redo.
  final bool canRedo;

  /// Adds a text card at the middle of the view.
  final VoidCallback onAddText;

  /// Opens the note picker to add a file card.
  final VoidCallback onAddNote;

  /// Asks for a web address and adds a link card.
  final VoidCallback onAddLink;

  /// Adds a group around the selection or in the middle of the view.
  final VoidCallback onAddGroup;

  /// Edits the selected text card in place; null when none is selected.
  final VoidCallback? onEdit;

  /// Changes the colour of the selected cards; null when none is selected.
  final ValueChanged<String?>? onColor;

  /// Takes back the last edit.
  final VoidCallback onUndo;

  /// Repeats the edit taken back last.
  final VoidCallback onRedo;

  /// Deletes the selected cards; null when nothing is selected.
  final VoidCallback? onDelete;

  /// Starts or ends connecting the selected card to another; null when
  /// nothing is selected.
  final VoidCallback? onConnect;

  /// Whether the surface is waiting for the second end of an arrow.
  final bool connecting;

  /// Whether the list is shown instead of the surface.
  final bool listMode;

  /// Switches between the surface and the list.
  final VoidCallback onToggleList;

  /// Brings the selected card to the front; null when not applicable.
  final VoidCallback? onBringFront;

  /// Sends the selected card to the back; null when not applicable.
  final VoidCallback? onSendBack;

  /// Turns the selected text card into a note; null when not applicable.
  final VoidCallback? onTurnIntoNote;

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
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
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
                key: const Key('whiteboard-add-note'),
                tooltip: AppStrings.newNoteTitle,
                icon: const Icon(Icons.description_outlined),
                onPressed: onAddNote,
              ),
              IconButton(
                key: const Key('whiteboard-add-link'),
                tooltip: AppStrings.menuAddLink,
                icon: const Icon(Icons.link_outlined),
                onPressed: onAddLink,
              ),
              IconButton(
                key: const Key('whiteboard-add-group'),
                tooltip: AppStrings.diagramBuilderGroup,
                icon: const Icon(Icons.dashboard_outlined),
                onPressed: onAddGroup,
              ),
              IconButton(
                key: const Key('whiteboard-edit'),
                tooltip: AppStrings.todoEditAction,
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
              PopupMenuButton<String>(
                key: const Key('whiteboard-color'),
                enabled: onColor != null,
                tooltip: AppStrings.diagramBuilderColour,
                icon: const Icon(Icons.palette_outlined),
                onSelected: (value) =>
                    onColor?.call(value == 'none' ? null : value),
                itemBuilder: (context) => [
                  for (var n = 1; n <= 6; n++)
                    menuItem<String>(
                      context,
                      key: Key('whiteboard-color-$n'),
                      value: '$n',
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: whiteboardColor('$n'),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${AppStrings.diagramBuilderColour} $n'),
                        ],
                      ),
                    ),
                  menuItem<String>(
                    context,
                    key: const Key('whiteboard-color-none'),
                    value: 'none',
                    child: Text(AppStrings.actionClear),
                  ),
                ],
              ),
              IconButton(
                key: const Key('whiteboard-connect'),
                tooltip: AppStrings.diagramBuilderDragToConnect,
                isSelected: connecting,
                icon: const Icon(Icons.polyline_outlined),
                selectedIcon: const Icon(Icons.polyline),
                onPressed: onConnect,
              ),
              IconButton(
                key: const Key('whiteboard-delete'),
                tooltip: AppStrings.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
              IconButton(
                key: const Key('whiteboard-list-toggle'),
                tooltip: listMode ? AppStrings.viewGrid : AppStrings.viewList,
                isSelected: listMode,
                icon: const Icon(Icons.view_list_outlined),
                selectedIcon: const Icon(Icons.grid_view_outlined),
                onPressed: onToggleList,
              ),
              IconButton(
                key: const Key('whiteboard-undo'),
                tooltip: AppStrings.actionUndo,
                icon: const Icon(Icons.undo),
                onPressed: canUndo ? onUndo : null,
              ),
              IconButton(
                key: const Key('whiteboard-redo'),
                tooltip: AppStrings.shortcutRedo,
                icon: const Icon(Icons.redo),
                onPressed: canRedo ? onRedo : null,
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
              if (onBringFront != null ||
                  onSendBack != null ||
                  onTurnIntoNote != null)
                PopupMenuButton<String>(
                  key: const Key('whiteboard-more'),
                  tooltip: AppStrings.noteMenuTooltip,
                  icon: const Icon(Icons.more_horiz),
                  onSelected: (choice) {
                    switch (choice) {
                      case 'front':
                        onBringFront?.call();
                      case 'back':
                        onSendBack?.call();
                      case 'note':
                        onTurnIntoNote?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (onBringFront != null)
                      menuItem<String>(
                        context,
                        key: const Key('whiteboard-bring-front'),
                        value: 'front',
                        child: Text(AppStrings.kanbanMoveUp),
                      ),
                    if (onSendBack != null)
                      menuItem<String>(
                        context,
                        key: const Key('whiteboard-send-back'),
                        value: 'back',
                        child: Text(AppStrings.kanbanMoveDown),
                      ),
                    if (onTurnIntoNote != null)
                      menuItem<String>(
                        context,
                        key: const Key('whiteboard-turn-note'),
                        value: 'note',
                        child: Text(AppStrings.newNoteTitle),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A file that is not JSON Canvas, shown as its text with the reason.
final class WhiteboardUnreadableView extends StatelessWidget {
  /// The broken file as [unread] says.
  const new({required this.unread, this.onOpenHistory, super.key});

  /// What is wrong, and the file's text when it was read.
  final WhiteboardUnreadable unread;

  /// Opens the file's history, where a version that can be read may be; null
  /// offers none.
  final VoidCallback? onOpenHistory;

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
            if (onOpenHistory case final open?)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('whiteboard-unreadable-history'),
                  onPressed: open,
                  icon: const Icon(Icons.history),
                  label: Text(AppStrings.noteHistoryTitle),
                ),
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
