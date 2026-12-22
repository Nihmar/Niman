/// The phone's two columns: which tile takes how much room in them, and the
/// widget that lays them out.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/ui/home/home_column_render.dart';
import 'package:niman/src/ui/home/home_grid.dart';

/// One tile's room: its columns, its height, and whether that height is the
/// least it takes, its content making it taller.
typedef HomeColumnSlot = ({int columns, double height, bool fit});

/// The room [tile] takes on a phone.
HomeColumnSlot homeColumnSlot(HomeTile tile) {
  final (:columns, :rows) = tile.phoneSize;
  return (
    columns: columns,
    height: rows == null ? 0 : HomeGridMetrics.heightOf(rows),
    fit: tile.kind?.phoneFits ?? false,
  );
}

/// The tile held by a drag: its index, where it is drawn instead of its
/// place, and whether its handle was on its left corner when it was taken.
typedef HomeColumnLift = ({int index, Rect rect, bool leftHandle});

/// Tiles in the phone's two columns, an actions tile as tall as its buttons
/// turn out.
final class HomeColumnLayout extends MultiChildRenderObjectWidget {
  /// Places [tiles] by [slots], one each.
  ///
  /// While editing, each has a handle in [handles], on its right corner or,
  /// for a tile in the right column, mirrored on its left one: the side it
  /// grows to. The [lifted] tile is drawn over the others with [ghost] in
  /// its place, and the column is [minHeight] tall at least.
  new({
    required this.slots,
    required List<Widget> tiles,
    List<Widget> handles = const [],
    Widget? ghost,
    this.lifted,
    this.minHeight = 0,
    super.key,
  }) : assert(tiles.length == slots.length, 'a slot per tile'),
       assert(
         handles.isEmpty || handles.length == tiles.length,
         'a handle per tile',
       ),
       assert((lifted == null) == (ghost == null), 'a ghost for a drag'),
       hasHandles = handles.isNotEmpty,
       super(children: [...tiles, ...handles, ?ghost]);

  /// Each tile's room, in order.
  final List<HomeColumnSlot> slots;

  /// Whether the tiles have handles.
  final bool hasHandles;

  /// The tile being dragged, or null.
  final HomeColumnLift? lifted;

  /// The least height: a column that shrank under a drag would scroll the
  /// page, and take the tile away from the finger.
  final double minHeight;

  @override
  RenderHomeColumn createRenderObject(BuildContext context) =>
      RenderHomeColumn(this);

  @override
  void updateRenderObject(BuildContext context, RenderHomeColumn renderObject) {
    renderObject.config = this;
  }
}
