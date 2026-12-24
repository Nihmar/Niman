/// The surface of a whiteboard (#1609): its layers, from the ground up — the
/// groups, the arrows, the cards, the points of the selected one — and the
/// pointers over them.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/diagram_builder/connect_line_painter.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrows_painter.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_focus.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_handles.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_inline_editor.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_layer.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_painters.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pointer.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Draws [scene], the cards [open] has now.
final class WhiteboardSurface extends StatelessWidget {
  /// The surface of [open], for a thumb when [touch].
  const new({
    required this.open,
    required this.scene,
    required this.root,
    required this.services,
    required this.touch,
    required this.focus,
    required this.onEditorDone,
    super.key,
  });

  /// The open whiteboard.
  final WhiteboardWorkings open;

  /// Its cards.
  final WhiteboardScene scene;

  /// The library's folder, or null outside one.
  final String? root;

  /// What the library lends.
  final NoteServices services;

  /// Whether a finger works on it.
  final bool touch;

  /// Where the keyboard goes: a press asks for the surface's.
  final WhiteboardFocus focus;

  /// The text was left.
  final VoidCallback onEditorDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final direction = Directionality.of(context);
    final controller = open.controller;
    final selection = controller.selection;
    final viewport = open.viewport;
    final preview = controller.preview;
    final node = selection.editing == null && selection.connecting == null
        ? scene.nodes[selection.single]
        : null;
    WhiteboardPatchesPainter patches({required bool groups}) =>
        WhiteboardPatchesPainter(
          scene: scene,
          viewport: viewport,
          preview: preview,
          groups: groups,
          scheme: scheme,
          labels: controller.labels,
          nameStyle: (theme.textTheme.labelMedium ?? const TextStyle())
              .copyWith(color: scheme.onSurface),
          direction: direction,
        );
    WhiteboardNodeLayer layer({required bool groups}) => WhiteboardNodeLayer(
      scene: scene,
      viewport: viewport,
      preview: preview,
      groups: groups,
      always: {?selection.editing},
      look: (node) => (
        selection.nodes.contains(node.id),
        selection.editing == node.id,
        open.previews.reading,
        root,
      ),
      builder: _card,
    );
    return Listener(
      onPointerDown: _pressed,
      onPointerSignal: _signalled,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          WhiteboardPointerRecognizer:
              GestureRecognizerFactoryWithHandlers<WhiteboardPointerRecognizer>(
                () => WhiteboardPointerRecognizer(controller.gestures),
                (recognizer) => recognizer.gestures = controller.gestures,
              ),
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) =>
                    recognizer.onTapUp = (details) =>
                        controller.tapSurface(details.localPosition),
              ),
        },
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  key: const Key('whiteboard-background'),
                  painter: WhiteboardBackgroundPainter(
                    viewport: viewport,
                    dots: scheme.outlineVariant.withValues(alpha: 0.6),
                    surface: scheme.surface,
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: patches(groups: true),
                  child: layer(groups: true),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  key: const Key('whiteboard-arrows'),
                  painter: WhiteboardArrowsPainter(
                    scene: scene,
                    viewport: viewport,
                    preview: preview,
                    labels: controller.labels,
                    scheme: scheme,
                    labelStyle: (theme.textTheme.bodySmall ?? const TextStyle())
                        .copyWith(color: scheme.onSurface),
                    direction: direction,
                    selected: selection.arrow,
                  ),
                ),
              ),
              CustomPaint(
                painter: patches(groups: false),
                child: layer(groups: false),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: WhiteboardRingsPainter(
                    scene: scene,
                    viewport: viewport,
                    preview: preview,
                    rings: (node) => _ring(node, scheme),
                  ),
                ),
              ),
              IgnorePointer(child: _pull(scheme)),
              if (node != null)
                WhiteboardHandles(
                  node: node,
                  viewport: viewport,
                  preview: preview,
                  touch: touch,
                ),
              if (scene.nodes.isEmpty)
                IgnorePointer(
                  child: Center(
                    child: Text(
                      AppStrings.whiteboardEmpty,
                      key: const Key('whiteboard-empty'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(WhiteboardNode node, WhiteboardCardDetail detail) {
    final controller = open.controller;
    if (controller.selection.editing == node.id) {
      return Focus(
        focusNode: focus.editor,
        canRequestFocus: false,
        skipTraversal: true,
        child: WhiteboardInlineEditor(
          nodeId: node.id,
          initialText: node.text ?? '',
          onChanged: (text) => controller.write(node.id, text),
          onDone: onEditorDone,
        ),
      );
    }
    // The keyboard is the surface's, which goes from card to card itself.
    return ExcludeFocus(
      child: WhiteboardCardView(
        node: node,
        detail: node.isGroup && detail == WhiteboardCardDetail.full
            ? WhiteboardCardDetail.title
            : detail,
        onOpen: () => controller.tapNode(node.id),
        root: root,
        services: services,
        preview: detail == WhiteboardCardDetail.full
            ? open.previews.of(node)
            : null,
        selected: controller.selection.nodes.contains(node.id),
        onLookFor: () => open.flows.lookFor(node),
      ),
    );
  }

  /// The outline of a card an arrow would lead to, and of a selected one that
  /// is only a patch.
  ({Color color, double width})? _ring(
    WhiteboardNode node,
    ColorScheme scheme,
  ) {
    final selection = open.controller.selection;
    final connecting = selection.connecting;
    if (connecting != null) {
      if (connecting.target == node.id) {
        return (color: scheme.tertiary, width: 3);
      }
      return connecting.from == node.id
          ? (color: scheme.primary, width: 2)
          : null;
    }
    return open.viewport.distance == WhiteboardDistance.far &&
            selection.nodes.contains(node.id)
        ? (color: scheme.primary, width: 2)
        : null;
  }

  /// The arrow being drawn from a card's side to the pointer.
  Widget _pull(ColorScheme scheme) {
    final preview = open.controller.preview;
    final viewport = open.viewport;
    return ListenableBuilder(
      listenable: preview,
      builder: (context, _) {
        final pull = preview.pull;
        final from = scene.nodes[pull?.from];
        if (pull == null || from == null) return const SizedBox.expand();
        final target = scene.nodes[pull.target];
        return CustomPaint(
          key: const Key('whiteboard-pull'),
          painter: ConnectLinePainter(
            from: viewport.toScreen(pull.side.middleOf(whiteboardRectOf(from))),
            to: viewport.toScreen(pull.to),
            target: target == null
                ? null
                : viewport.rectToScreen(whiteboardRectOf(target)),
            color: scheme.primary,
          ),
          size: Size.infinite,
        );
      },
    );
  }

  void _pressed(PointerDownEvent event) {
    if (!open.controller.writesAt(event.localPosition)) {
      focus.surface.requestFocus();
    }
  }

  void _signalled(PointerSignalEvent event) {
    final viewport = open.viewport;
    if (event is! PointerScrollEvent && event is! PointerScaleEvent) return;
    // The text being written may scroll under the pointer: it is asked first.
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      if (event is PointerScaleEvent) {
        viewport.zoomTo(viewport.zoom * event.scale, at: event.localPosition);
      } else if (event is PointerScrollEvent) {
        final keys = HardwareKeyboard.instance;
        final by = event.scrollDelta;
        if (keys.isControlPressed || keys.isMetaPressed) {
          viewport.zoomTo(
            viewport.zoom * math.exp(-by.dy * 0.0015),
            at: event.localPosition,
          );
        } else {
          viewport.panBy(
            keys.isShiftPressed && by.dx == 0 ? Offset(-by.dy, 0) : -by,
          );
        }
      }
    });
  }
}
