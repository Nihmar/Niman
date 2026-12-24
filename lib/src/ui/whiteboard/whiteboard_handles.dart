/// The points around the selected card (#1610): the corners it is resized
/// from, and the middle of each side, where an arrow is drawn from.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_gestures.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart'
    show WhiteboardCorner;

/// A card smaller than this on screen has no room for its points.
const double _leastShown = 24;

/// The corners of [box].
Map<WhiteboardCorner, Offset> whiteboardCorners(Rect box) => {
  WhiteboardCorner.topLeft: box.topLeft,
  WhiteboardCorner.topRight: box.topRight,
  WhiteboardCorner.bottomLeft: box.bottomLeft,
  WhiteboardCorner.bottomRight: box.bottomRight,
};

/// The point of [node] under the pixel [at], the card being drawn in [screen]:
/// the nearest within [reach], or null. On a small card the points leave the
/// middle to the card itself.
WhiteboardPress? whiteboardHandleAt(
  WhiteboardNode node,
  Rect screen,
  Offset at, {
  required double reach,
}) {
  if (screen.shortestSide < _leastShown) return null;
  WhiteboardPress? best;
  final inside = screen.contains(at);
  final room = screen.shortestSide / 4;
  var nearest = inside && room < reach ? room : reach;
  void offer(Offset point, WhiteboardPress press) {
    final distance = (at - point).distance;
    if (distance > nearest) return;
    nearest = distance;
    best = press;
  }

  final box = whiteboardRectOf(node);
  for (final MapEntry(key: corner, value: point) in whiteboardCorners(
    screen,
  ).entries) {
    offer(point, PressCorner(node.id, corner, box));
  }
  for (final side in WhiteboardSide.values) {
    offer(side.middleOf(screen), PressSide(node.id, side));
  }
  return best;
}

/// Draws the points of [node], following it.
final class WhiteboardHandles extends StatelessWidget {
  /// The points of [node], sized for a thumb when [touch].
  const new({
    required this.node,
    required this.viewport,
    required this.preview,
    required this.touch,
    super.key,
  });

  /// The selected card.
  final WhiteboardNode node;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Where a gesture has the card.
  final WhiteboardPreview preview;

  /// Whether a thumb takes them.
  final bool touch;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewport, preview]),
    builder: (context, _) {
      final screen = viewport.rectToScreen(preview.rectOf(node));
      final hidden =
          screen.shortestSide < _leastShown ||
          preview.pull != null ||
          !screen.overlaps(Offset.zero & viewport.size);
      final scheme = Theme.of(context).colorScheme;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (!hidden) ...[
            for (final side in WhiteboardSide.values)
              _point(
                key: ValueKey('whiteboard-connect-handle-${side.name}'),
                at: side.middleOf(screen),
                cursor: SystemMouseCursors.precise,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.primary, width: 2),
                ),
              ),
            for (final MapEntry(key: corner, value: at) in whiteboardCorners(
              screen,
            ).entries)
              _point(
                key: ValueKey('whiteboard-handle-${corner.name}'),
                at: at,
                cursor: switch (corner) {
                  WhiteboardCorner.topLeft || WhiteboardCorner.bottomRight =>
                    SystemMouseCursors.resizeUpLeftDownRight,
                  WhiteboardCorner.topRight || WhiteboardCorner.bottomLeft =>
                    SystemMouseCursors.resizeUpRightDownLeft,
                },
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ],
      );
    },
  );

  Widget _point({
    required Key key,
    required Offset at,
    required MouseCursor cursor,
    required Decoration decoration,
  }) {
    final target = touch ? 28.0 : 18.0;
    final drawn = touch ? 14.0 : 10.0;
    return Positioned.fromRect(
      key: key,
      rect: Rect.fromCenter(center: at, width: target, height: target),
      // For the pointer's shape alone: the press is the surface's, which knows
      // which point is nearest.
      child: MouseRegion(
        opaque: false,
        cursor: cursor,
        child: Center(
          child: SizedBox.square(
            dimension: drawn,
            child: DecoratedBox(decoration: decoration),
          ),
        ),
      ),
    );
  }
}
