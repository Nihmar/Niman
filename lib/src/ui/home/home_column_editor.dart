/// The phone's Home being edited (#535): the real tiles, each moved by
/// pressing it a moment and dragging, sized by its corner, hidden by its ✕,
/// and stepped from its menu by whoever cannot drag. The hidden tiles and
/// the ones to add wait under them.
///
/// While a tile is dragged the others make room, and an outline stands where
/// it will land at the size it will have. Nothing is written before the
/// drop, nor by a drop that changes nothing. The sizes are the phone's own:
/// the desktop's grid never moves for them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/edge_scroll.dart';
import 'package:niman/src/ui/home/home_add_panel.dart';
import 'package:niman/src/ui/home/home_column_drag.dart';
import 'package:niman/src/ui/home/home_column_layout.dart';
import 'package:niman/src/ui/home/home_column_render.dart';
import 'package:niman/src/ui/home/home_drop_ghost.dart';
import 'package:niman/src/ui/home/home_edit_tile.dart';
import 'package:niman/src/ui/home/home_editing.dart';
import 'package:niman/src/ui/home/home_phone_steps.dart';
import 'package:niman/src/ui/home/home_resize_handle.dart';
import 'package:niman/src/ui/home/home_tile_menu.dart';
import 'package:niman/src/ui/home/home_tile_settings.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The phone's column in edit mode, inside the Home's scroll view.
final class HomeColumnEditor extends StatefulWidget {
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

  /// Draws one tile; `fit` asks it to take its content's height.
  final Widget Function(HomeTile tile, {bool fit}) tile;

  @override
  State<HomeColumnEditor> createState() => _HomeColumnEditorState();
}

final class _HomeColumnEditorState extends State<HomeColumnEditor> {
  final GlobalKey _column = GlobalKey();

  /// The page's scroll position, as the edge scroller asks for it.
  final ScrollController _page = ScrollController();
  ScrollPosition? _position;

  HomeColumnDrag? _drag;

  /// Where the finger is, on screen.
  Offset _pointer = Offset.zero;

  late final EdgeScroller _scroller = EdgeScroller(
    controller: () => _page,
    velocity: _velocity,
    onScrolled: _retarget,
  );

  HomeEditing get _editing => widget.editing;

  RenderHomeColumn get _box =>
      _column.currentContext!.findRenderObject()! as RenderHomeColumn;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.of(context).position;
    if (position == _position) return;
    if (_position case final old?) _page.detach(old);
    _page.attach(_position = position);
  }

  @override
  void dispose() {
    _scroller.stop();
    if (_position case final position?) _page.detach(position);
    _page.dispose();
    super.dispose();
  }

  double _velocity() {
    if (_drag == null || !mounted) return 0;
    final view = Scrollable.of(context).context.findRenderObject();
    if (view is! RenderBox) return 0;
    return edgeScrollVelocity(
      y: view.globalToLocal(_pointer).dy,
      height: view.size.height,
    );
  }

  int _indexOf(HomeLayout layout, String id) =>
      layout.column.indexWhere((t) => t.id == id);

  bool _start(String id, Offset at, {required bool resize}) {
    final layout = _editing.layout;
    final index = _indexOf(layout, id);
    if (index < 0 || _drag != null) return false;
    if (!resize && !pointerDense(Theme.of(context))) {
      unawaited(HapticFeedback.mediumImpact());
    }
    _pointer = at;
    setState(
      () =>
          _drag = HomeColumnDrag.start(layout, index, _box, at, resize: resize),
    );
    return true;
  }

  void _update(DragUpdateDetails details) {
    _pointer = details.globalPosition;
    _retarget();
    _scroller.update();
  }

  /// Follows the finger: after it moved, or the page did under it.
  void _retarget() {
    final drag = _drag;
    if (drag == null || !mounted) return;
    setState(() => _drag = drag.to(_pointer, _editing.layout, _box));
  }

  void _end({required bool drop}) {
    _scroller.stop();
    final drag = _drag;
    if (drag == null) return;
    // Asked again of the Home shown now, which a sync may have moved on.
    final layout = _editing.layout;
    final target = drag.to(_pointer, layout, _box).target;
    setState(() => _drag = null);
    if (drop && target != layout) unawaited(_editing.change(target));
  }

  /// One step of the menu, on the tile [id] as it is now: a sync may have
  /// changed it, or taken it away, while the menu was open.
  void _step(String id, HomeTileMove move) {
    final layout = _editing.layout;
    final index = _indexOf(layout, id);
    if (index < 0) return;
    final tile = layout.column[index];
    if (!(_moves(tile, index, layout.column.length)[move] ?? false)) return;
    final next = switch (move) {
      HomeTileMove.up => layout.moved(tile.id, index - 1),
      HomeTileMove.down => layout.moved(tile.id, index + 1),
      _ => layout.put(
        tile.sizedOnPhone(
          homePhoneSizeAfter(
            tile,
            move,
            content: tile.kind!.phoneFits
                ? _box.contentHeight(
                    index,
                    _box.widthOf(tile.phoneSize.columns),
                  )
                : 0,
          ),
        ),
      ),
    };
    if (next != layout) unawaited(_editing.change(next));
  }

  /// The steps of the [index]th of [count] tiles' menus.
  static HomeTileMoves _moves(HomeTile tile, int index, int count) => {
    for (final move in const [
      HomeTileMove.wider,
      HomeTileMove.narrower,
      HomeTileMove.taller,
      HomeTileMove.shorter,
    ])
      move: tile.canSizeOnPhone(move),
    HomeTileMove.up: index > 0,
    HomeTileMove.down: index < count - 1,
  };

  @override
  Widget build(BuildContext context) {
    final drag = _drag;
    final tiles = (drag?.target ?? _editing.layout).column;
    final lifted = drag == null ? -1 : tiles.indexWhere((t) => t.id == drag.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeColumnLayout(
          key: _column,
          slots: [for (final t in tiles) homeColumnSlot(t)],
          tiles: [
            for (final (i, t) in tiles.indexed)
              _tile(t, _moves(t, i, tiles.length), lifted: i == lifted),
          ],
          handles: [
            for (final t in tiles)
              HomeResizeHandle(
                key: Key('home-resize-${t.id}'),
                size: thumbTarget,
                hold: false,
                onStart: (at) => _start(t.id, at, resize: true),
                onUpdate: _update,
                onEnd: _end,
              ),
          ],
          lifted: lifted < 0
              ? null
              : (index: lifted, rect: drag!.rect, leftHandle: drag.leftHandle),
          ghost: lifted < 0 ? null : const HomeDropGhost(),
          minHeight: drag?.height ?? 0,
        ),
        const SizedBox(height: 12),
        HomeAddPanel(
          editing: _editing,
          features: widget.controller.librarySettings.features,
        ),
      ],
    );
  }

  Widget _tile(HomeTile tile, HomeTileMoves moves, {required bool lifted}) {
    void hide() => unawaited(_editing.change(_editing.layout.hide(tile.id)));
    void settings() => unawaited(
      openTileSettings(context, _editing, tile, controller: widget.controller),
    );
    return HomeEditTile(
      key: Key('home-edit-${tile.id}'),
      tile: tile,
      content: widget.tile(tile, fit: tile.kind!.phoneFits),
      lifted: lifted,
      moves: moves,
      toolsUnderTitle: tile.phoneSize.columns < HomeTile.phoneColumnCount,
      onStart: (at) => _start(tile.id, at, resize: false),
      onUpdate: _update,
      onEnd: _end,
      onMove: (move) => _step(tile.id, move),
      onHide: hide,
      onSettings: hasTileSettings(tile) ? settings : null,
      onMenuAt: (at) => unawaited(
        showHomeTileMenu(
          context,
          tile,
          at,
          moves: moves,
          onMove: (move) => _step(tile.id, move),
          onHide: hide,
          onSettings: settings,
        ),
      ),
    );
  }
}
