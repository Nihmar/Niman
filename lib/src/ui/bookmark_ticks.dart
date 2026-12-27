/// The bookmarks on a reader's progress track (#1575): a tick each, and a tap
/// near one goes to it.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A bookmark on a track: how far along it, from 0 at the left to 1, and which
/// it is of the file's.
typedef BookmarkTick = ({double at, int index});

/// [child], a track, with [ticks] over it.
///
/// A tap within [reach] of one goes to it, the nearest first; any other tap,
/// and every drag, is the track's own.
final class BookmarkTicks extends StatelessWidget {
  /// The track with the bookmarks at [ticks], a tap going through [onOpen].
  const new({
    required this.ticks,
    required this.onOpen,
    required this.child,
    super.key,
  });

  /// Where the bookmarks are along the track.
  final List<BookmarkTick> ticks;

  /// Goes to the bookmark at an index.
  final ValueChanged<int> onOpen;

  /// The track, across the whole width.
  final Widget child;

  /// How far from a tick a tap is still on it.
  static const double reach = 10;

  static const double _width = 3;
  static const double _height = 12;

  /// The bookmark a tap at [dx] of a track [width] wide is on; null when it is
  /// near none.
  static int? indexNear(List<BookmarkTick> ticks, double dx, double width) {
    BookmarkTick? nearest;
    double away(BookmarkTick tick) => (tick.at * width - dx).abs();
    for (final tick in ticks) {
      if (away(tick) > reach) continue;
      if (nearest == null || away(tick) < away(nearest)) nearest = tick;
    }
    return nearest?.index;
  }

  @override
  Widget build(BuildContext context) {
    if (ticks.isEmpty) return child;
    final color = Theme.of(context).colorScheme.tertiary;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        int? near(Offset at) => indexNear(ticks, at.dx, width);
        return Stack(
          alignment: Alignment.center,
          children: [
            child,
            for (final tick in ticks)
              Positioned(
                key: Key('bookmark-tick-${tick.index}'),
                left: (tick.at * width - _width / 2).clamp(
                  0,
                  width < _width ? 0 : width - _width,
                ),
                width: _width,
                height: _height,
                child: IgnorePointer(child: ColoredBox(color: color)),
              ),
            // Over the track, so that its tap comes before the track's own,
            // which has every other.
            Positioned.fill(
              child: RawGestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                gestures: {
                  _TickTap: GestureRecognizerFactoryWithHandlers<_TickTap>(
                    _TickTap.new,
                    (tap) => tap
                      ..takes = ((at) => near(at) != null)
                      ..onTapUp = (details) {
                        if (near(details.localPosition) case final index?) {
                          onOpen(index);
                        }
                      },
                  ),
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A tap that is taken only where [takes] says so, and is left to what is
/// under it anywhere else.
final class _TickTap extends TapGestureRecognizer {
  bool Function(Offset at) takes = (_) => false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      takes(event.localPosition) && super.isPointerAllowed(event);
}
