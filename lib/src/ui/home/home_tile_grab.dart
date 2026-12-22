/// What a Home tile being edited, or its corner, is dragged by.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Hands a drag of [child] to the editor: at once by a mouse, a trackpad or
/// a pen, and by a finger after a long press — so a finger that only means
/// to scroll the Home still scrolls it.
///
/// A plain pan would lose to the page's scroll on a touch screen: the
/// scroll claims a vertical move first.
final class HomeTileGrab extends StatelessWidget {
  /// Tells [onStart] where a drag began, on screen, then [onUpdate] and
  /// [onEnd]; without [hold] a finger drags at once too, as from a handle.
  const new({
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.child,
    this.hold = true,
    super.key,
  });

  /// Called with the point the drag began at; false refuses it, as one of a
  /// second finger.
  final bool Function(Offset at) onStart;

  /// Called as it moves.
  final GestureDragUpdateCallback onUpdate;

  /// Called at its end: `drop` false for one that was taken away.
  final void Function({required bool drop}) onEnd;

  /// Whether a finger presses a moment before it drags.
  final bool hold;

  /// What is grabbed.
  final Widget child;

  Drag? _start(Offset at) =>
      onStart(at) ? _TileDrag(onUpdate: onUpdate, onEnd: onEnd) : null;

  @override
  Widget build(BuildContext context) {
    const precise = {
      PointerDeviceKind.mouse,
      PointerDeviceKind.trackpad,
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
    };
    // The device's own slop, the one its scroll views use: with a larger one
    // the page would scroll before the handle is dragged.
    final settings = MediaQuery.maybeGestureSettingsOf(context);
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        ImmediateMultiDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              ImmediateMultiDragGestureRecognizer
            >(
              () => ImmediateMultiDragGestureRecognizer(
                supportedDevices: {
                  ...precise,
                  if (!hold) PointerDeviceKind.touch,
                },
              ),
              (recognizer) => recognizer
                ..gestureSettings = settings
                ..onStart = _start,
            ),
        if (hold)
          DelayedMultiDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                DelayedMultiDragGestureRecognizer
              >(
                () => DelayedMultiDragGestureRecognizer(
                  supportedDevices: {PointerDeviceKind.touch},
                ),
                (recognizer) => recognizer
                  ..gestureSettings = settings
                  ..onStart = _start,
              ),
      },
      child: child,
    );
  }
}

/// One drag of a tile, handed to the editor.
final class _TileDrag extends Drag {
  new({required this.onUpdate, required this.onEnd});

  final GestureDragUpdateCallback onUpdate;
  final void Function({required bool drop}) onEnd;

  @override
  void update(DragUpdateDetails details) => onUpdate(details);

  @override
  void end(DragEndDetails details) => onEnd(drop: true);

  /// A gesture the arena took away, or a pointer lost: the tile goes back
  /// where it was (#686).
  @override
  void cancel() => onEnd(drop: false);
}
