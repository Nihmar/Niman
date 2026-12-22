import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Sets the selection's bar beside what is selected: above it, below it when
/// there is no room above, and always whole on the screen.
///
/// Flutter's toolbar guesses the height it will need and may end up over the
/// words; this one knows the bar's, whatever the text's size made of it. A
/// selection that leaves no room on either side — a page of it — has the bar
/// on the roomier one, at the screen's edge.
final class SelectionBarPlacement extends StatelessWidget {
  /// Places [child] over [above] or under [below], the middle of the
  /// selection's top and bottom in the coordinates of the box this fills.
  const new({
    required this.above,
    required this.below,
    required this.gapAbove,
    required this.gapBelow,
    required this.child,
    super.key,
  });

  /// The middle of the selection's top.
  final Offset above;

  /// The middle of the selection's bottom.
  final Offset below;

  /// What is left free over the selection, a handle's height included where
  /// one stands there.
  final double gapAbove;

  /// What is left free under it, the handles' height included.
  final double gapBelow;

  /// The bar.
  final Widget child;

  /// What the bar leaves free round the screen's edge.
  static const double margin = 8;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return CustomSingleChildLayout(
      delegate: _Placement(
        above: above.dy - gapAbove,
        below: below.dy + gapBelow,
        centre: (above.dx + below.dx) / 2,
        room: EdgeInsets.fromLTRB(
          safe.left + margin,
          safe.top + margin,
          safe.right + margin,
          math.max(safe.bottom, keyboard) + margin,
        ),
      ),
      child: child,
    );
  }
}

final class _Placement extends SingleChildLayoutDelegate {
  const new({
    required this.above,
    required this.below,
    required this.centre,
    required this.room,
  });

  /// The lowest the bar's foot may be over the selection.
  final double above;

  /// The highest its head may be under it.
  final double below;

  final double centre;
  final EdgeInsets room;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(room);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = room.top;
    final bottom = size.height - room.bottom;
    final double y;
    if (above - childSize.height >= top) {
      y = above - childSize.height;
    } else if (below + childSize.height <= bottom) {
      y = below;
    } else {
      y = above - top > bottom - below ? top : bottom - childSize.height;
    }
    double kept(double value, double low, double high) =>
        math.max(low, math.min(value, high));
    return Offset(
      kept(
        centre - childSize.width / 2,
        room.left,
        size.width - room.right - childSize.width,
      ),
      kept(y, top, bottom - childSize.height),
    );
  }

  @override
  bool shouldRelayout(_Placement old) =>
      above != old.above ||
      below != old.below ||
      centre != old.centre ||
      room != old.room;
}
