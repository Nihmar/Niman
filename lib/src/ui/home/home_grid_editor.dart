/// The desktop Home being edited (#535): a tile is dragged by its body,
/// resized by its corner, hidden by its ✕ and moved or sized a cell at a
/// time from its menu, for whoever works without a pointer. The tiles to
/// add, and the hidden ones, wait beside the grid.
///
/// Every drop is written at once, settled first: the tile just placed
/// keeps its place and the ones it lands on move down.
///
/// Where a pointer aims (#712) a tile's settings open in an inspector in
/// the add panel's place, written as they change, and a right click on a
/// tile gives its menu: settings, the moves, Hide.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/home/home_add_panel.dart';
import 'package:niman/src/ui/home/home_drop_ghost.dart';
import 'package:niman/src/ui/home/home_edit_tile.dart';
import 'package:niman/src/ui/home/home_editing.dart';
import 'package:niman/src/ui/home/home_grid.dart';
import 'package:niman/src/ui/home/home_resize_handle.dart';
import 'package:niman/src/ui/home/home_tile_inspector.dart';
import 'package:niman/src/ui/home/home_tile_menu.dart';
import 'package:niman/src/ui/home/home_tile_settings.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The grid in edit mode, with the add panel at its side.
final class HomeGridEditor extends StatefulWidget {
  /// Edits [editing]'s layout in [controller]'s library; [tile] draws a
  /// tile's content.
  const new({
    required this.editing,
    required this.controller,
    required this.tile,
    super.key,
  });

  /// The Home being edited.
  final HomeEditing editing;

  /// The open library, for the tiles' settings.
  final LibrarySession controller;

  /// Draws one tile.
  final Widget Function(HomeTile tile, {bool fit}) tile;

  /// The add panel's width.
  static const double panelWidth = 248;

  @override
  State<HomeGridEditor> createState() => _HomeGridEditorState();
}

final class _HomeGridEditorState extends State<HomeGridEditor> {
  /// The corner handle's target.
  static const double _handle = 32;

  /// The tile under the pointer, and whether its corner is what moves.
  String? _dragging;
  bool _resizing = false;
  Offset _delta = Offset.zero;

  /// The grid's width at the last layout, for the drop.
  double _width = 0;

  /// The tile whose settings the inspector shows (#712), or null.
  String? _inspected;

  /// Opens [tile]'s settings: in the inspector where a pointer aims, in
  /// the dialog elsewhere.
  void _settings(HomeTile tile) {
    if (pointerDense(Theme.of(context))) {
      setState(() => _inspected = tile.id);
      return;
    }
    unawaited(
      openTileSettings(context, _editing, tile, controller: widget.controller),
    );
  }

  /// The steps of [tile]'s menus, the ones that would leave the grid off.
  static HomeTileMoves _moves(HomeTile tile) => {
    for (final move in HomeTileMove.values)
      move: move.apply(tile.cell) != tile.cell,
  };

  HomeEditing get _editing => widget.editing;

  bool _start(String id, {required bool resize}) {
    if (_dragging != null) return false;
    setState(() {
      _dragging = id;
      _resizing = resize;
      _delta = Offset.zero;
    });
    return true;
  }

  void _update(DragUpdateDetails details) =>
      setState(() => _delta += details.delta);

  void _end({required bool drop}) {
    final id = _dragging;
    // The tile as drawn and dragged, not as stored: two a merge left on
    // the same cells, or one with no cell, are drawn settled (#681).
    final tile = id == null || !drop ? null : _editing.layout.settled()[id];
    final target = tile == null ? null : _targetFor(tile);
    setState(() {
      _dragging = null;
      _delta = Offset.zero;
    });
    if (tile == null || target == null || target == tile.cell) return;
    unawaited(_place(tile, target));
  }

  Future<void> _place(HomeTile tile, HomeCell cell) => _editing.change(
    _editing.layout.put(tile.copyWith(cell: cell)).settled(first: tile.id),
  );

  /// One step of the menu, on the tile [id] as it is now: a sync may have
  /// changed it, or taken it away, while the menu was open.
  void _step(String id, HomeTileMove move) {
    final tile = _editing.layout.settled()[id];
    if (tile == null || tile.hidden) return;
    if (!(_moves(tile)[move] ?? false)) return;
    unawaited(_place(tile, move.apply(tile.cell)));
  }

  /// Where the dragged tile would land, as the pointer has moved it.
  HomeCell _targetFor(HomeTile tile) {
    const columns = HomeTile.columns;
    const gap = HomeGridMetrics.gap;
    const row = HomeGridMetrics.rowHeight;
    final column = HomeGridMetrics.cellWidth(_width);
    final base = HomeGridMetrics.rectOf(tile.cell, _width);
    final (:x, :y, :w, :h) = tile.cell;
    if (_resizing) {
      return (
        x: x,
        y: y,
        w: ((base.width + _delta.dx + gap) / (column + gap)).round().clamp(
          1,
          columns - x,
        ),
        h: ((base.height + _delta.dy + gap) / (row + gap)).round().clamp(
          1,
          columns,
        ),
      );
    }
    return (
      x: ((base.left + _delta.dx) / (column + gap)).round().clamp(
        0,
        columns - w,
      ),
      y: max(0, ((base.top + _delta.dy) / (row + gap)).round()),
      w: w,
      h: h,
    );
  }

  /// Where [tile] is drawn: its cell, or under the pointer while dragged.
  Rect _rectOf(HomeTile tile) {
    final base = HomeGridMetrics.rectOf(tile.cell, _width);
    if (tile.id != _dragging) return base;
    if (!_resizing) return base.shift(_delta);
    return Rect.fromLTWH(
      base.left,
      base.top,
      max(HomeGridMetrics.cellWidth(_width), base.width + _delta.dx),
      max(HomeGridMetrics.rowHeight, base.height + _delta.dy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layout = _editing.layout.settled();
    final tiles = layout.column;
    final dragged = _dragging == null ? null : layout[_dragging!];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _width = box.maxWidth;
              final target = dragged == null ? null : _targetFor(dragged);
              // One row more than the tiles hold: room to drop below them.
              final rows =
                  max(layout.bottom, target == null ? 0 : target.y + target.h) +
                  1;
              return SizedBox(
                height: HomeGridMetrics.heightOf(rows),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (target != null)
                      Positioned.fromRect(
                        rect: HomeGridMetrics.rectOf(target, _width),
                        child: const HomeDropGhost(),
                      ),
                    for (final t in [
                      for (final t in tiles)
                        if (t.id != _dragging) t,
                      ?dragged,
                    ])
                      Positioned.fromRect(
                        key: ValueKey(t.id),
                        rect: _rectOf(t),
                        child: _editTile(t, layout),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: HomeGridEditor.panelWidth,
          child: switch (_inspected == null ? null : layout[_inspected!]) {
            final tile? when !tile.hidden => HomeTileInspector(
              tile: tile,
              editing: _editing,
              controller: widget.controller,
              onClose: () => setState(() => _inspected = null),
            ),
            _ => HomeAddPanel(
              editing: _editing,
              features: widget.controller.librarySettings.features,
            ),
          },
        ),
      ],
    );
  }

  Widget _editTile(HomeTile tile, HomeLayout layout) {
    void hide() =>
        unawaited(_editing.change(_editing.layout.hide(tile.id).settled()));
    void move(HomeTileMove move) => _step(tile.id, move);
    return Stack(
      fit: StackFit.expand,
      children: [
        HomeEditTile(
          key: Key('home-edit-${tile.id}'),
          tile: tile,
          content: widget.tile(tile),
          lifted: tile.id == _dragging,
          moves: _moves(tile),
          onStart: (_) => _start(tile.id, resize: false),
          onUpdate: _update,
          onEnd: _end,
          onMove: move,
          onHide: hide,
          onSettings: hasTileSettings(tile) ? () => _settings(tile) : null,
          onMenuAt: (at) => unawaited(
            showHomeTileMenu(
              context,
              tile,
              at,
              moves: _moves(tile),
              onMove: move,
              onHide: hide,
              onSettings: () => _settings(tile),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: HomeResizeHandle(
            key: Key('home-resize-${tile.id}'),
            size: _handle,
            hold: true,
            onStart: (_) => _start(tile.id, resize: true),
            onUpdate: _update,
            onEnd: _end,
          ),
        ),
      ],
    );
  }
}
