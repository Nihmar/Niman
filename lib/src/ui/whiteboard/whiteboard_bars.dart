/// The bars at the foot of a desktop's whiteboard (#1609, #1610): the tools
/// in the middle, the zoom at the end.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_add_sheet.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_focus.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';

/// What can be added, and undo and redo.
final class WhiteboardToolbar extends StatelessWidget {
  /// The tools of [open].
  const new({required this.open, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// The name in its key of what each button adds.
  static const Map<WhiteboardAddKind, String> _names = {
    WhiteboardAddKind.text: 'text',
    WhiteboardAddKind.libraryFile: 'note',
    WhiteboardAddKind.newNote: 'new-note',
    WhiteboardAddKind.systemFile: 'file',
    WhiteboardAddKind.webPage: 'link',
    WhiteboardAddKind.group: 'group',
  };

  @override
  Widget build(BuildContext context) => _Bar(
    key: const Key('whiteboard-toolbar'),
    children: [
      for (final MapEntry(key: kind, value: name) in _names.entries)
        IconButton(
          key: Key('whiteboard-add-$name'),
          tooltip: whiteboardAddLabel(kind),
          icon: Icon(whiteboardAddIcon(kind)),
          onPressed: () => open.adding.add(kind),
        ),
      WhiteboardUndoButton(open: open),
      IconButton(
        key: const Key('whiteboard-redo'),
        tooltip: AppStrings.shortcutRedo,
        icon: const Icon(Icons.redo),
        onPressed: open.session.canRedo ? open.controller.commands.redo : null,
      ),
    ],
  );
}

/// Takes back the last edit.
final class WhiteboardUndoButton extends StatelessWidget {
  /// The button of [open].
  const new({required this.open, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('whiteboard-undo'),
    tooltip: AppStrings.actionUndo,
    icon: const Icon(Icons.undo),
    onPressed: open.session.canUndo ? open.flows.undo : null,
  );
}

/// The zoom: out, how much, in, and everything on screen.
final class WhiteboardZoomBar extends StatelessWidget {
  /// The zoom of [viewport]; [onFit] shows everything.
  const new({required this.viewport, required this.onFit, super.key});

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Shows everything.
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) => _Bar(
    key: const Key('whiteboard-zoom-bar'),
    children: [
      IconButton(
        key: const Key('whiteboard-zoom-out'),
        tooltip: AppStrings.zoomOut,
        icon: const Icon(Icons.remove),
        onPressed: () => viewport.zoomTo(viewport.zoom / whiteboardZoomStep),
      ),
      Tooltip(
        message: AppStrings.whiteboardZoomTo100,
        child: TextButton(
          key: const Key('whiteboard-zoom-percent'),
          style: TextButton.styleFrom(
            // Wide enough for 400%: the bar does not move as it changes.
            minimumSize: const Size(56, 40),
            padding: EdgeInsets.zero,
          ),
          onPressed: () => viewport.zoomTo(1),
          child: ListenableBuilder(
            listenable: viewport,
            builder: (context, _) =>
                Text('${(viewport.zoom * 100).round()}%', maxLines: 1),
          ),
        ),
      ),
      IconButton(
        key: const Key('whiteboard-zoom-in'),
        tooltip: AppStrings.zoomIn,
        icon: const Icon(Icons.add),
        onPressed: () => viewport.zoomTo(viewport.zoom * whiteboardZoomStep),
      ),
      IconButton(
        key: const Key('whiteboard-fit'),
        tooltip: AppStrings.whiteboardFit,
        icon: const Icon(Icons.fit_screen_outlined),
        onPressed: onFit,
      ),
    ],
  );
}

/// A floating bar, on as many lines as the window makes it take.
final class _Bar extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 4,
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    ),
  );
}

/// Both bars at the foot: the tools in the middle and the zoom at the end, one
/// over the other where there is no room beside.
final class WhiteboardFoot extends StatelessWidget {
  /// The foot of [open]; without [onFit] it has no zoom, as the List has none.
  const new({required this.open, this.onFit, super.key});

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Shows everything.
  final VoidCallback? onFit;

  /// The least width the two take side by side.
  static const double _beside = 860;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final tools = WhiteboardFocus.ordered(3, WhiteboardToolbar(open: open));
      final onFit = this.onFit;
      final zoom = onFit == null
          ? null
          : WhiteboardFocus.ordered(
              4,
              WhiteboardZoomBar(viewport: open.viewport, onFit: onFit),
            );
      return Padding(
        padding: const EdgeInsets.all(12),
        child: constraints.maxWidth >= _beside
            ? Stack(
                children: [
                  Align(alignment: Alignment.bottomCenter, child: tools),
                  if (zoom != null)
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: zoom,
                    ),
                ],
              )
            : Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [?zoom, tools],
                ),
              ),
      );
    },
  );
}
