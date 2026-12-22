/// A tile of the phone's column in the finger's hand: where it is drawn, and
/// the Home a drop now would make.
library;

import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:niman/src/home/home_column_placement.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/ui/home/home_column_layout.dart';
import 'package:niman/src/ui/home/home_column_render.dart';
import 'package:niman/src/ui/home/home_grid.dart';
import 'package:niman/src/ui/home/home_phone_steps.dart';

/// One drag, from the moment the tile was taken.
@immutable
final class HomeColumnDrag {
  const new _({
    required this.id,
    required this.resize,
    required this.leftHandle,
    required this.height,
    required this.target,
    required this.rect,
    required this._grabbed,
    required this._from,
    required this._boxes,
  });

  /// Takes the tile at [index] of [layout]'s column, drawn in [box], at the
  /// point [at] on screen: to move it, or to [resize] it by its corner.
  factory start(
    HomeLayout layout,
    int index,
    RenderHomeColumn box,
    Offset at, {
    required bool resize,
  }) {
    final tiles = layout.column;
    final from = box.rectOf(index);
    return HomeColumnDrag._(
      id: tiles[index].id,
      resize: resize,
      leftHandle: box.onRight(index),
      height: box.size.height,
      target: layout,
      rect: from,
      grabbed: box.globalToLocal(at),
      from: from,
      boxes: {for (final (i, room) in box.boxes.indexed) tiles[i].id: room},
    );
  }

  /// The tile.
  final String id;

  /// Whether its corner is what moves.
  final bool resize;

  /// Whether that corner was the left one.
  final bool leftHandle;

  /// How tall the column was: it is no shorter while the drag lasts.
  final double height;

  /// The Home a drop now would make; the very one shown when it would change
  /// nothing.
  final HomeLayout target;

  /// Where the tile is drawn.
  final Rect rect;

  /// Where the tile was taken by, and the rectangle it had.
  final Offset _grabbed;
  final Rect _from;

  /// The room every tile had.
  final Map<String, HomeColumnBox> _boxes;

  /// This drag with the finger at [pointer] on screen, over [layout] drawn
  /// in [box]; one that changes nothing when a sync took the tile away.
  HomeColumnDrag to(Offset pointer, HomeLayout layout, RenderHomeColumn box) {
    final index = layout.column.indexWhere((t) => t.id == id);
    if (index < 0) return _with(layout, rect);
    final delta = box.globalToLocal(pointer) - _grabbed;
    return resize
        ? _resized(layout, index, box, delta)
        : _moved(layout, index, box, _from.shift(delta));
  }

  HomeColumnDrag _with(HomeLayout target, Rect rect) => HomeColumnDrag._(
    id: id,
    resize: resize,
    leftHandle: leftHandle,
    height: height,
    target: target,
    rect: rect,
    grabbed: _grabbed,
    from: _from,
    boxes: _boxes,
  );

  HomeColumnBox _boxOf(HomeTile tile) {
    final slot = homeColumnSlot(tile);
    return _boxes[tile.id] ?? (columns: slot.columns, height: slot.height);
  }

  HomeColumnDrag _moved(
    HomeLayout layout,
    int index,
    RenderHomeColumn box,
    Rect rect,
  ) {
    final tiles = layout.column;
    final to = nearestHomePlace(
      [
        for (final t in tiles)
          if (t.id != id) _boxOf(t),
      ],
      _boxOf(tiles[index]),
      left: rect.left,
      top: rect.top,
      width: box.size.width,
      gap: HomeGridMetrics.gap,
      from: index,
    );
    return _with(to == index ? layout : layout.moved(id, to), rect);
  }

  HomeColumnDrag _resized(
    HomeLayout layout,
    int index,
    RenderHomeColumn box,
    Offset delta,
  ) {
    final tile = layout.column[index];
    final least = tile.kind!.phoneLeast;
    final half = box.widthOf(1);
    final full = box.widthOf(HomeTile.phoneColumnCount);
    final width = (_from.width + (leftHandle ? -delta.dx : delta.dx)).clamp(
      box.widthOf(least.columns),
      full,
    );
    final height = max(
      HomeGridMetrics.heightOf(least.rows),
      _from.height + delta.dy,
    );
    final columns = width - half < full - width ? 1 : HomeTile.phoneColumnCount;
    final size = homePhoneSizeNear(
      tile,
      columns: columns,
      height: height,
      content: tile.kind!.phoneFits
          ? box.contentHeight(index, box.widthOf(columns))
          : 0,
    );
    return _with(
      size == tile.phoneSize ? layout : layout.put(tile.sizedOnPhone(size)),
      Rect.fromLTWH(
        leftHandle ? _from.right - width : _from.left,
        _from.top,
        width,
        height,
      ),
    );
  }
}
