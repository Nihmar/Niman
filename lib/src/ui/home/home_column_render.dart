/// The layout behind `HomeColumnLayout`: a render object, because where a
/// tile stands depends on how tall the ones before it turn out, and an
/// actions tile is as tall as its buttons wrap.
library;

import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:niman/src/home/home_column_placement.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/ui/home/home_column_layout.dart';
import 'package:niman/src/ui/home/home_grid.dart';

/// Where a child of [RenderHomeColumn] stands.
final class HomeColumnParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether it is drawn as in a mirror: a handle on a left corner.
  bool mirrored = false;
}

/// Lays out tiles, then their handles, then the ghost of a drag.
final class RenderHomeColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, HomeColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, HomeColumnParentData> {
  /// Lays out what [_config] says.
  new(this._config);

  static const double _gap = HomeGridMetrics.gap;

  HomeColumnLayout _config;

  /// What to lay out.
  HomeColumnLayout get config => _config;
  set config(HomeColumnLayout next) {
    _config = next;
    markNeedsLayout();
  }

  List<HomeColumnBox> _boxes = const [];
  List<HomeColumnPlace> _places = const [];

  /// Each tile's room as last laid out, in order.
  List<HomeColumnBox> get boxes => _boxes;

  /// Whether the tile at [index] stands in the right column.
  bool onRight(int index) => _places[index].column > 0;

  /// Where the tile at [index] is drawn, in this box.
  Rect rectOf(int index) {
    final child = getChildrenAsList()[index];
    return _data(child).offset & child.size;
  }

  /// A tile's width over [columns] of this box.
  double widthOf(int columns) => _widthOf(columns, size.width);

  static double _widthOf(int columns, double width) =>
      columns >= HomeTile.phoneColumnCount ? width : (width - _gap) / 2;

  /// How tall the tile at [index] is at [width] with no height asked of it:
  /// what an actions tile's buttons need.
  double contentHeight(int index, double width) => getChildrenAsList()[index]
      .getDryLayout(BoxConstraints.tightFor(width: width))
      .height;

  static HomeColumnParentData _data(RenderBox child) =>
      child.parentData! as HomeColumnParentData;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! HomeColumnParentData) {
      child.parentData = HomeColumnParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final children = getChildrenAsList();
    final count = _config.slots.length;
    final lifted = _config.lifted;
    _boxes = [
      for (final (i, slot) in _config.slots.indexed)
        (
          columns: slot.columns,
          height: _layOutTile(
            children[i],
            slot,
            _widthOf(slot.columns, width),
            held: i == lifted?.index ? lifted!.rect.size : null,
          ),
        ),
    ];
    final placed = placeHomeColumn(_boxes, gap: _gap);
    _places = placed.places;
    final step = _widthOf(1, width) + _gap;
    for (final (i, place) in _places.indexed) {
      final slot = Offset(place.column * step, place.top);
      final held = i == lifted?.index;
      _data(children[i]).offset = held ? lifted!.rect.topLeft : slot;
      if (_config.hasHandles) {
        _placeHandle(
          children[count + i],
          of: children[i],
          onLeft: held ? lifted!.leftHandle : place.column > 0,
        );
      }
      if (held) {
        final box = _boxes[i];
        children.last.layout(
          BoxConstraints.tight(Size(_widthOf(box.columns, width), box.height)),
        );
        _data(children.last).offset = slot;
      }
    }
    size = constraints.constrain(
      Size(width, max(placed.height, _config.minHeight)),
    );
  }

  /// Lays [child] out in [slot], [width] wide, or at the size it is [held]
  /// at; returns the height of its slot.
  double _layOutTile(
    RenderBox child,
    HomeColumnSlot slot,
    double width, {
    Size? held,
  }) {
    BoxConstraints sized(double width, double height) => BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: height,
      maxHeight: slot.fit ? double.infinity : height,
    );
    final own = sized(width, slot.height);
    if (held == null) {
      child.layout(own, parentUsesSize: true);
      return child.size.height;
    }
    child.layout(sized(held.width, held.height), parentUsesSize: true);
    return slot.fit ? child.getDryLayout(own).height : slot.height;
  }

  void _placeHandle(
    RenderBox handle, {
    required RenderBox of,
    required bool onLeft,
  }) {
    handle.layout(const BoxConstraints(), parentUsesSize: true);
    final tile = _data(of).offset & of.size;
    _data(handle)
      ..mirrored = onLeft
      ..offset = Offset(
        onLeft ? tile.left : tile.right - handle.size.width,
        tile.bottom - handle.size.height,
      );
  }

  /// The children from the bottom up: each tile under its handle, the ghost
  /// over them, and the lifted tile over that.
  Iterable<RenderBox> get _stacked sync* {
    final children = getChildrenAsList();
    final count = _config.slots.length;
    final lifted = _config.lifted?.index;
    Iterable<RenderBox> tile(int i) => [
      children[i],
      if (_config.hasHandles) children[count + i],
    ];
    for (var i = 0; i < count; i++) {
      if (i != lifted) yield* tile(i);
    }
    if (lifted == null) return;
    yield children.last;
    yield* tile(lifted);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _stacked) {
      final data = _data(child);
      if (data.mirrored) {
        context.pushTransform(
          needsCompositing,
          offset + data.offset,
          _mirror(child),
          (context, offset) => context.paintChild(child, offset),
        );
      } else {
        context.paintChild(child, offset + data.offset);
      }
    }
  }

  static Matrix4 _mirror(RenderBox child) =>
      Matrix4.translationValues(child.size.width, 0, 0)
        ..multiply(Matrix4.diagonal3Values(-1, 1, 1));

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    super.applyPaintTransform(child, transform);
    if (_data(child).mirrored) transform.multiply(_mirror(child));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _stacked.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: _data(child).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
