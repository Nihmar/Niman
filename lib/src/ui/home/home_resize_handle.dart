/// The corner a Home tile being edited is resized by.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/home/home_tile_grab.dart';

/// A corner handle, [size] square: larger than what it draws, for a finger.
final class HomeResizeHandle extends StatelessWidget {
  /// Hands its drag to the editor; without [hold] a finger drags at once.
  const new({
    required this.size,
    required this.hold,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    super.key,
  });

  /// The side of the target.
  final double size;

  /// Whether a finger presses a moment before it drags.
  final bool hold;

  /// The drag began, at a point on screen.
  final bool Function(Offset at) onStart;

  /// The drag moved.
  final GestureDragUpdateCallback onUpdate;

  /// The drag ended.
  final void Function({required bool drop}) onEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      // The menu's steps are the way without a pointer.
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeUpLeftDownRight,
          child: HomeTileGrab(
            hold: hold,
            onStart: onStart,
            onUpdate: onUpdate,
            onEnd: onEnd,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: hold
                    ? Icon(Icons.south_east, size: 16, color: scheme.primary)
                    // Over whatever row of the tile ends in this corner.
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            Icons.south_east,
                            size: 18,
                            color: scheme.primary,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
