/// A whiteboard's surface with the bars over it (#1609, #1611): where each is
/// on a desktop, a tablet and a phone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_drag.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_bars.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_beside.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_focus.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_overlays.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_selection_bar.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The surface and its bars.
final class WhiteboardSurfaceView extends StatefulWidget {
  /// The surface [surface] draws at its size, with the bars of [open].
  const new({
    required this.open,
    required this.scene,
    required this.surface,
    required this.focus,
    required this.onKey,
    required this.onFit,
    required this.menuKey,
    required this.active,
    required this.touch,
    required this.narrow,
    super.key,
  });

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  /// Draws the surface at a size.
  final Widget Function(Size size) surface;

  /// Where the keyboard goes.
  final WhiteboardFocus focus;

  /// The surface's keys.
  final FocusOnKeyEventCallback onKey;

  /// Shows everything.
  final VoidCallback onFit;

  /// The menu of the other commands of what is selected.
  final GlobalKey<PopupMenuButtonState<VoidCallback>> menuKey;

  /// Whether the tab is the one in front.
  final bool active;

  /// Whether a finger works on it.
  final bool touch;

  /// Whether it has a phone's width.
  final bool narrow;

  @override
  State<WhiteboardSurfaceView> createState() => _WhiteboardSurfaceViewState();
}

final class _WhiteboardSurfaceViewState extends State<WhiteboardSurfaceView> {
  final GlobalKey _surfaceKey = GlobalKey();

  WhiteboardWorkings get _open => widget.open;

  // Dropping a row of the tree.

  static bool _takes(DragTargetDetails<List<String>> details) {
    final row = TreeRowDrag.dragged.value;
    final folder =
        row != null && row.isDir && details.data.every((p) => p == row.path);
    return details.data.isNotEmpty && !folder;
  }

  void _dropped(DragTargetDetails<List<String>> details) {
    final box = _surfaceKey.currentContext?.findRenderObject();
    if (box is! RenderBox) return;
    final at = _open.viewport.toWorld(box.globalToLocal(details.offset));
    unawaited(_open.adding.addRows(details.data, at: at));
  }

  @override
  Widget build(BuildContext context) {
    final WhiteboardSurfaceView(:scene, :touch, :narrow, :focus) = widget;
    final selection = _open.controller.selection;
    final connecting = selection.connecting;
    final selected = !selection.isEmpty && selection.editing == null;
    final bar = connecting == null && selected
        ? Focus(
            focusNode: focus.bar,
            canRequestFocus: false,
            skipTraversal: true,
            child: WhiteboardSelectionBar(
              open: _open,
              scene: scene,
              menuKey: widget.menuKey,
              shape: !touch
                  ? WhiteboardBarShape.icons
                  : narrow
                  ? WhiteboardBarShape.edge
                  : WhiteboardBarShape.floating,
            ),
          )
        : null;
    return KeyedSubtree(
      key: const Key('whiteboard-pane'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          WhiteboardFocus.ordered(
            1,
            DragTarget<List<String>>(
              onWillAcceptWithDetails: _takes,
              onAcceptWithDetails: _dropped,
              builder: (context, _, _) => Focus(
                focusNode: focus.surface,
                autofocus: widget.active,
                onKeyEvent: widget.onKey,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: AppStrings.whiteboardKindWhiteboard,
                  value: _spoken(scene),
                  child: LayoutBuilder(
                    key: _surfaceKey,
                    builder: (context, constraints) =>
                        widget.surface(constraints.biggest),
                  ),
                ),
              ),
            ),
          ),
          if (bar != null && !touch)
            WhiteboardFocus.ordered(
              2,
              WhiteboardBeside(
                box: _selectedBox(scene),
                viewport: _open.viewport,
                preview: _open.controller.preview,
                child: bar,
              ),
            ),
          if (bar != null && touch)
            Align(
              alignment: Alignment.bottomCenter,
              child: WhiteboardFocus.ordered(
                2,
                narrow
                    ? bar
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SizedBox(width: 440, child: bar),
                      ),
              ),
            ),
          if (!touch)
            WhiteboardFoot(open: _open, onFit: widget.onFit)
          else if (!narrow || bar == null)
            WhiteboardAddButton(open: _open),
          if (connecting != null)
            WhiteboardConnecting(open: _open, scene: scene)
          else
            WhiteboardTwiceButton(open: _open, scene: scene),
        ],
      ),
    );
  }

  /// What a screen reader is told is selected.
  String _spoken(WhiteboardScene scene) {
    final selection = _open.controller.selection;
    String nameOf(WhiteboardNode? node) =>
        node == null ? '' : whiteboardNodeTitle(node);
    if (selection.connecting?.target case final target?) {
      return nameOf(scene.nodes[target]);
    }
    if (selection.arrow case final id?) {
      final arrow = scene.arrow(id);
      if (arrow == null) return '';
      final label = arrow.edge.label ?? '';
      final line = AppStrings.whiteboardArrowFromTo(
        nameOf(arrow.from),
        nameOf(arrow.to),
      );
      return label.isEmpty ? line : '$line, $label';
    }
    final node = scene.nodes[selection.current ?? selection.single];
    final name = nameOf(node);
    return node != null && node.isGroup
        ? '${AppStrings.whiteboardKindGroup} $name'
        : name;
  }

  Rect _selectedBox(WhiteboardScene scene) {
    final selection = _open.controller.selection;
    if (selection.arrow case final id?) {
      final middle = scene.arrow(id)?.shape.middle ?? Offset.zero;
      return Rect.fromCenter(center: middle, width: 0, height: 24);
    }
    return WhiteboardScene.boundsOf([
          for (final id in selection.nodes) ?scene.nodes[id],
        ]) ??
        Rect.zero;
  }
}
