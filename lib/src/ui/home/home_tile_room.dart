/// What a Home tile finds room for: half a phone's width, or one row, or
/// large text leave less than the tile was drawn for, and it shows less
/// rather than everything cut.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// Whether [width] holds what takes [wanted] pixels at the text's own size:
/// larger text needs more.
bool homeTileHolds(BuildContext context, double width, double wanted) {
  const body = 14.0;
  return width >= wanted * MediaQuery.textScalerOf(context).scale(body) / body;
}

/// The height of a tile's row that is pressed: a thumb's, or a mouse's.
double homeRowHeight(BuildContext context) =>
    pointerDense(Theme.of(context)) ? 32 : kMinInteractiveDimension;

/// The width under which a tile is a narrow one: its buttons are icons, its
/// rows drop what stands at their end.
const double narrowHomeTile = 130;

/// What stands at the end of a tile's row — a date, how far a book is — in
/// half of the row's [width] at most: what the row is about comes first. A
/// longer one shrinks: cut, it is another date.
final class HomeRowEnd extends StatelessWidget {
  /// Holds [child] at the end of a row [width] wide.
  const new({required this.width, required this.child, super.key});

  /// The row's whole width.
  final double width;

  /// The text, on one line.
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width / 2),
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}

/// A tile's [head], [body] and [foot] one under the other, as many as the
/// height holds: the [foot] — a button — before the [head], and that before
/// the [body]. One that does not fit is left out whole.
final class HomeTileStack extends StatelessWidget {
  /// Stacks the parts there are; with [fill] the [body] takes the height
  /// that is left, the [foot] at the bottom, else each is as tall as it is.
  const new({this.head, this.body, this.foot, this.fill = false, super.key});

  /// The line at the top.
  final Widget? head;

  /// What is under it.
  final Widget? body;

  /// The button at the foot.
  final Widget? foot;

  /// Whether [body] fills the height left.
  final bool fill;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomMultiChildLayout(
      delegate: _StackLayout(fill: fill),
      children: [
        if (head case final head?) LayoutId(id: _Part.head, child: head),
        if (body case final body?) LayoutId(id: _Part.body, child: body),
        if (foot case final foot?) LayoutId(id: _Part.foot, child: foot),
      ],
    ),
  );
}

enum _Part { head, body, foot }

final class _StackLayout extends MultiChildLayoutDelegate {
  new({required this.fill});

  final bool fill;

  static const double _gap = 4;

  /// The least height a filling body is shown at: less is a slice of a row.
  static const double _sliver = 20;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints(maxWidth: size.width);
    final wide = BoxConstraints.tightFor(width: size.width);
    // Out of the clip, where nothing of it is drawn, hit or read out.
    final away = Offset(0, size.height + 1);
    var left = size.height;
    var top = 0.0;
    double? foot;
    if (hasChild(_Part.foot)) {
      foot = layoutChild(_Part.foot, loose).height;
      left -= foot;
    }
    // The room a part takes: itself, and the gap to the one after it.
    bool take(_Part part, double height) {
      final fits = height + (foot == null ? 0 : _gap) <= left;
      positionChild(part, fits ? Offset(0, top) : away);
      if (!fits) return false;
      top += height + _gap;
      left -= height + _gap;
      return true;
    }

    if (hasChild(_Part.head)) {
      take(_Part.head, layoutChild(_Part.head, wide).height);
    }
    if (hasChild(_Part.body)) {
      final height = max<double>(0, left - (foot == null ? 0 : _gap));
      final own = layoutChild(
        _Part.body,
        fill ? wide.tighten(height: height) : wide,
      ).height;
      if (fill && height < _sliver) {
        positionChild(_Part.body, away);
      } else {
        take(_Part.body, own);
      }
    }
    if (foot != null) {
      positionChild(
        _Part.foot,
        Offset(0, fill ? max(0, size.height - foot) : top),
      );
    }
  }

  @override
  bool shouldRelayout(_StackLayout old) => old.fill != fill;
}
