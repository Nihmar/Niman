import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The sizes a note tree row is drawn at (#296).
///
/// A row is the folder chevron's slot, then the icon's, then the name: a
/// file leaves the chevron's slot empty, so its icon and its name stand
/// under those of the folders beside it.
///
/// A phone's row takes a thumb: 40 px tall, with a 48 px target for the
/// folder chevron. A mouse needs far less, and the phone's sizes on a
/// desktop read as a touch app on a mouse screen — so a pointer surface
/// gets rows about a third shorter and narrow slots, which start every name
/// closer to the edge.
enum TreeRowMetrics {
  /// A touch screen's rows.
  touch._(
    height: 40,
    inset: 0,
    chevronSlot: 48,
    iconSlot: 24,
    indent: 16,
    chevronSize: 18,
    headingInset: 12,
    boxSlot: 48,
    boxSize: 22,
  ),

  /// A pointer's rows.
  pointer._(
    height: 28,
    inset: 4,
    chevronSlot: 18,
    iconSlot: 20,
    indent: 12,
    chevronSize: 16,
    headingInset: 5,
    boxSlot: 32,
    boxSize: 18,
  );

  new _({
    required this.height,
    required this.inset,
    required this.chevronSlot,
    required this.iconSlot,
    required this.indent,
    required this.chevronSize,
    required this.headingInset,
    required this.boxSlot,
    required this.boxSize,
  });

  /// The metrics [context]'s theme asks for.
  static TreeRowMetrics of(BuildContext context) =>
      pointerDense(Theme.of(context)) ? pointer : touch;

  /// A row's height.
  final double height;

  /// The room before a row at the root.
  final double inset;

  /// The width of the slot the folder chevron sits in.
  final double chevronSlot;

  /// The width of the slot the folder's or the file's icon sits in.
  final double iconSlot;

  /// How far in each folder level moves its rows.
  final double indent;

  /// The folder chevron's size.
  final double chevronSize;

  /// The room before the pinned heading's chevron: on a pointer, what puts
  /// it over the rows' chevrons.
  final double headingInset;

  /// The width of the slot a row's check box sits in, at the row's end
  /// (#1549): a thumb's target on a touch screen.
  final double boxSlot;

  /// The check box glyph's size.
  final double boxSize;

  /// Where a row [depth] levels in starts.
  double rowStart(int depth) => inset + depth * indent;
}
