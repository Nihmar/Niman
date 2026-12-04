/// The area the reader draws on a comic's page (#1420): a box in the
/// primary colour with a handle at each corner to adjust it, once it is
/// drawn. The box carries the leader the area's menu hangs from.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_area.dart';

/// How far a finger is from a handle and still holds it, on screen.
const double _grab = 22;

/// How wide a handle is drawn, on screen.
const double _dot = 14;

/// The area [area] of a page [size] big, zoomed to [zoom].
final class ComicAreaSelection extends StatelessWidget {
  /// Draws [area], fractions of the page, hung to [link]; with handles unless
  /// it is still [drawing].
  const new({
    required this.area,
    required this.size,
    required this.zoom,
    required this.link,
    required this.drawing,
    required this.onHold,
    required this.onDrag,
    required this.onRelease,
    super.key,
  });

  /// The area, as fractions of the page.
  final Rect area;

  /// The page's size on screen before the zoom.
  final Size size;

  /// How far the page is zoomed: what is drawn on top of it keeps its size.
  final double zoom;

  /// What the area's menu follows.
  final LayerLink link;

  /// Whether the reader is still drawing the area: the handles wait.
  final bool drawing;

  /// A handle was taken, at a point of the screen.
  final void Function(ComicCorner corner, Offset global) onHold;

  /// A handle moved to a point of the screen.
  final ValueChanged<Offset> onDrag;

  /// A handle was let go.
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    final colour = Theme.of(context).colorScheme.primary;
    final scale = 1 / zoom;
    final rect = Rect.fromLTRB(
      area.left * size.width,
      area.top * size.height,
      area.right * size.width,
      area.bottom * size.height,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: rect,
          child: CompositedTransformTarget(
            link: link,
            // The box takes the taps that land in it, so they do not turn the
            // page or drop the area.
            child: GestureDetector(
              key: const Key('comic-area'),
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colour.withValues(alpha: 0.12),
                  border: Border.all(color: colour, width: 2 * scale),
                ),
              ),
            ),
          ),
        ),
        if (!drawing)
          for (final corner in ComicCorner.values)
            _handle(corner, corner.of(rect), colour, scale),
      ],
    );
  }

  Widget _handle(ComicCorner corner, Offset at, Color colour, double scale) =>
      Positioned(
        left: at.dx - _grab * scale,
        top: at.dy - _grab * scale,
        width: 2 * _grab * scale,
        height: 2 * _grab * scale,
        child: GestureDetector(
          key: Key('comic-area-handle-${corner.name}'),
          behavior: HitTestBehavior.opaque,
          // From where the finger came down, so the slop before a drag begins
          // does not leave the corner behind.
          dragStartBehavior: DragStartBehavior.down,
          onPanStart: (details) => onHold(corner, details.globalPosition),
          onPanUpdate: (details) => onDrag(details.globalPosition),
          onPanEnd: (_) => onRelease(),
          onPanCancel: onRelease,
          child: Center(
            child: Container(
              width: _dot * scale,
              height: _dot * scale,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: colour, width: 2 * scale),
              ),
            ),
          ),
        ),
      );
}
