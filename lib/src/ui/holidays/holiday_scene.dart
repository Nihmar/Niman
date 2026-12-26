/// The scene of a big holiday, standing on the bottom edge: of the Home, after
/// its last tile, and of a pane with no note open.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/holidays/holiday_art.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';

/// Where a scene can end without cutting a thing in two: its near part, which
/// a phone shows and which leaves the top of it empty, and the whole of it.
const Rect _near = Rect.fromLTRB(0, 36, 557, 220);
const Rect _whole = Rect.fromLTRB(0, 0, 1180, 220);

/// The largest a scene is drawn; a wider one goes on, turned over.
const double _largest = 1.25;

/// How a scene fills a width.
({Rect window, double scale, double height}) _fit(double width) {
  final window = width <= _near.width * _largest ? _near : _whole;
  final scale = math.min(width / window.width, _largest);
  return (window: window, scale: scale, height: window.height * scale);
}

/// The scene of [holiday] over the width it is given, as tall as that makes it.
final class HolidayScene extends StatelessWidget {
  /// Draws [holiday]'s scene; it [moves] once a day.
  const new({required this.holiday, this.moves = false, super.key});

  /// A big holiday.
  final Holiday holiday;

  /// Whether it moves.
  final bool moves;

  /// How tall a scene [width] wide is.
  static double heightFor(double width) => _fit(width).height;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final (:window, :scale, :height) = _fit(box.maxWidth);
      return SizedBox(
        key: const Key('holiday-scene'),
        height: height,
        child: HolidayArt(
          name: '${holiday.id}_scene',
          window: window,
          scale: scale,
          mirrored: true,
          moves: moves,
        ),
      );
    },
  );
}

/// [child] in the middle of a pane, with today's scene at the bottom where it
/// fits under [child] whole.
final class HolidayPane extends StatelessWidget {
  /// Stands the scene under [child].
  const new({required this.child, super.key});

  /// What the pane shows.
  final Widget child;

  @override
  Widget build(BuildContext context) => HolidayBuilder(
    builder: (context, holiday) => CustomMultiChildLayout(
      delegate: _PaneLayout(),
      children: [
        LayoutId(id: _PaneSlot.child, child: child),
        if (holiday != null && holiday.big)
          LayoutId(
            id: _PaneSlot.scene,
            child: HolidayScene(holiday: holiday),
          ),
      ],
    ),
  );
}

enum _PaneSlot { child, scene }

final class _PaneLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final child = layoutChild(_PaneSlot.child, BoxConstraints.loose(size));
    final under = (size.height - child.height) / 2;
    positionChild(
      _PaneSlot.child,
      Offset((size.width - child.width) / 2, under),
    );
    if (!hasChild(_PaneSlot.scene)) return;
    final height = HolidayScene.heightFor(size.width);
    final fits = height <= under;
    layoutChild(
      _PaneSlot.scene,
      BoxConstraints.tight(fits ? Size(size.width, height) : Size.zero),
    );
    positionChild(_PaneSlot.scene, Offset(0, fits ? size.height - height : 0));
  }

  @override
  bool shouldRelayout(_PaneLayout old) => false;
}
