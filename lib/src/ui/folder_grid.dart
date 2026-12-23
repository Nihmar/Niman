/// The Files pane as a grid (#727): the folder shown, its children as
/// tiles, folders first and in the tree's own order.
///
/// A tile carries an icon, the name on up to two lines and the date of
/// the field the folder is sorted by. Everything a tile draws comes from
/// the index — no file is read or stat'ed, so a large folder costs the
/// same as a small one and Android pays no FUSE round trips for it: a
/// picture wears its outline icon, not a thumbnail.
///
/// A tap opens a note or enters a folder, a long press (right-click with
/// a pointer) opens the row's own menu, a drag moves what is dropped on a
/// tile or a breadcrumb crumb, and a rename in place lays the tree's own
/// field over the tile being renamed. The keyboard walks the tiles; Enter
/// opens, Backspace or Alt+Up goes up, F2 renames and Delete deletes the
/// focused tile. Several tiles are marked as in a file manager, with
/// `Shift`, `Ctrl` or `Cmd` held, by a click or by the keys that walk.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_queue.dart';
import 'package:niman/src/ui/empty_library_invitation.dart';
import 'package:niman/src/ui/folder_crumbs.dart';
import 'package:niman/src/ui/folder_grid_empty.dart';
import 'package:niman/src/ui/folder_grid_geometry.dart';
import 'package:niman/src/ui/folder_grid_marked.dart';
import 'package:niman/src/ui/folder_grid_marking.dart';
import 'package:niman/src/ui/folder_grid_rename.dart';
import 'package:niman/src/ui/folder_grid_tile.dart';
import 'package:niman/src/ui/ocr/ocr_tree_order.dart';
import 'package:niman/src/ui/row_marking.dart';
import 'package:niman/src/ui/tree.dart' show TreeRename;
import 'package:niman/src/ui/tree_drag.dart';
import 'package:niman/src/ui/tree_drag_scroll.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// What the grid reads: the folder it settled on — the asked one, or the
/// nearest ancestor that still exists — and its children.
final class _GridRows {
  const new({required this.folder, required this.rows});

  final String folder;
  final List<(Note, bool)> rows;

  /// The index of the tile at [path], or null when there is none.
  int? indexOf(String? path) {
    final at = path == null
        ? -1
        : rows.indexWhere((row) => row.$1.path == path);
    return at < 0 ? null : at;
  }
}

/// The folder grid: the Files pane's second view.
final class FolderGrid extends StatefulWidget {
  /// Creates the grid of [folder]'s children.
  const new({
    required this.controller,
    required this.folder,
    required this.sort,
    required this.selectedPath,
    required this.onOpen,
    required this.onGoTo,
    required this.onUp,
    this.active = true,
    this.onFolderResolved,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.onOpenInNewTab,
    this.onBackgroundSecondaryTapUp,
    this.onMove,
    this.onRename,
    this.onDelete,
    this.ocrQueue,
    this.renaming,
    this.marks,
    this.onMarkedMenu,
    this.onDeleteMarked,
    this.emptyRoot,
    super.key,
  });

  /// What an empty library shows at the root, once it is read, in place of
  /// the grid's line: the invitation of a phone's Files page. Null keeps
  /// the line.
  final Widget? Function()? emptyRoot;

  /// The menu of several marked tiles (#712, #1549): a right click or the
  /// menu key on one of them, with their paths and where it was asked. Null
  /// leaves every tile to its own menu.
  final void Function(List<String> paths, Rect anchor)? onMarkedMenu;

  /// Deletes the marked tiles, on `Delete` with the cursor on one of them.
  final ValueChanged<List<String>>? onDeleteMarked;

  /// The rows marked together (#1549), the tree's own: the grid shows them,
  /// marks by tap while the selection is on, and carries them in a drag.
  /// Null leaves every tile unmarkable.
  final TreeMarks? marks;

  /// The session providing the index and the change-event stream.
  final LibrarySession controller;

  /// The folder shown, library-relative; '' is the root.
  final String folder;

  /// The order the tiles come in (T-UI-03, #726).
  final TreeSort sort;

  /// Library-relative path of the note open in the pane, or null.
  final String? selectedPath;

  /// Called when a tile is activated with a tap or Enter: a folder to
  /// enter, or a note to open.
  final void Function(Note note) onOpen;

  /// Called when a breadcrumb crumb is chosen; the shell moves the grid.
  final ValueChanged<String> onGoTo;

  /// Called when the way up is taken; no-op at the root.
  final VoidCallback onUp;

  /// Whether the grid is the pane on screen. Hidden under the tree it
  /// keeps its folder and its scroll, but lets go of the keyboard.
  final bool active;

  /// Called when the folder asked for is gone and the grid settled on an
  /// ancestor instead (#727), so the shell can align its own state.
  final ValueChanged<String>? onFolderResolved;

  /// Called with a tile's note on long-press (the row menu), and the
  /// tile's place on screen for a pointer's menu to grow from.
  final void Function(Note note, Rect? anchor)? onLongPress;

  /// Called with a tile's note on right-click: the desktop's menu at the
  /// cursor.
  final void Function(Note note, TapDownDetails details)? onSecondaryTapDown;

  /// Called with a note's tile on a middle click: the note in a tab of
  /// its own.
  final void Function(Note note)? onOpenInNewTab;

  /// Called on a right click on the grid's empty space: the shown folder
  /// is "here" for the menu it opens.
  final Future<void> Function(String folder, TapUpDetails details)?
  onBackgroundSecondaryTapUp;

  /// Moves a dragged tile's note or folder (#567); null leaves the tiles
  /// where they are.
  final TreeMove? onMove;

  /// Starts renaming the tile at `path`: `F2` and the tile menu's
  /// Rename.
  final ValueChanged<String>? onRename;

  /// Deletes the tile at `path`: the Delete key.
  final ValueChanged<String>? onDelete;

  /// The text recognition jobs: a file being read wears a ring (#595);
  /// null shows none.
  final OcrQueue? ocrQueue;

  /// The tile whose name is being edited in place (#707), and what its
  /// field does; null while none is.
  final TreeRename? renaming;

  @override
  State<FolderGrid> createState() => _FolderGridState();
}

final class _FolderGridState extends State<FolderGrid> {
  /// The rows currently being shown, and the inputs they were built from:
  /// reused across the shell's rebuilds so a selection or a toggle does
  /// not re-query the folder.
  Future<_GridRows>? _rows;
  int? _rowsRevision;
  bool _rowsFollowContents = false;
  String? _rowsFolder;
  TreeSort _rowsSort = TreeSort.nameAsc;

  /// The row id of the folder [_rowsFolder] resolved to (0 = the root), once
  /// [_load] has read it: a revision that moved no row in it leaves the
  /// tiles as they are (#1132).
  int? _rowsDir;

  /// The rows of the last build, for the keyboard to walk.
  _GridRows? _current;

  /// The grid's scroll, the focus the keyboard walks with, the tile it is
  /// on, and whether that ring was arrived at by keyboard (a pointer puts
  /// the ring away).
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'folder-grid');
  int? _focusIndex;
  bool _keyboardFocus = false;

  /// Where the tiles of the last build are, for the keys and the menus.
  FolderGridGeometry _tiles = FolderGridGeometry(Size.zero);

  /// What the keys held make of a press or a step: ranges, and one tile more.
  late final FolderGridMarking _marking = FolderGridMarking(
    paths: () => [
      for (final (note, _) in _current?.rows ?? const <(Note, bool)>[])
        note.path,
    ],
    cursor: () => _focusIndex,
    marks: () => widget.marks,
    selectedPath: () => widget.selectedPath,
  );

  /// The tile a rename has been revealed for, so it is scrolled to once.
  String? _revealed;

  /// The grid's pane, which the tiles' places are measured from.
  final GlobalKey _paneKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
    widget.marks?.addListener(_onMarksChanged);
    widget.marks?.selectingListenable.addListener(_onSelecting);
    if (widget.active) _dropHidden();
  }

  @override
  void dispose() {
    widget.marks?.removeListener(_onMarksChanged);
    widget.marks?.selectingListenable.removeListener(_onSelecting);
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FolderGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.marks != oldWidget.marks) {
      oldWidget.marks?.removeListener(_onMarksChanged);
      oldWidget.marks?.selectingListenable.removeListener(_onSelecting);
      widget.marks?.addListener(_onMarksChanged);
      widget.marks?.selectingListenable.addListener(_onSelecting);
    }
    if (widget.controller != oldWidget.controller) {
      _rows = null;
    }
    if (widget.folder != oldWidget.folder) {
      _focusIndex = null;
      _revealed = null;
    } else if (widget.selectedPath != oldWidget.selectedPath &&
        !_focus.hasPrimaryFocus) {
      // Opened from elsewhere, the note that looks selected is where the keys
      // and the next range start, unless the tiles are being walked.
      _focusIndex = _current?.indexOf(widget.selectedPath) ?? _focusIndex;
    }
    if (!widget.active && oldWidget.active) _focus.unfocus();
    if (widget.active &&
        (!oldWidget.active || widget.folder != oldWidget.folder)) {
      _dropHidden();
    }
  }

  /// Lets go of the marks on what the folder now shown does not hold, once the
  /// frame is built: they are not to be acted on out of sight (#979).
  void _dropHidden() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.marks?.dropOutOf(widget.folder);
  });

  /// The selection started from a tile's menu: the cursor comes to the tile,
  /// for the keys to go on from it.
  void _onSelecting() {
    final marks = widget.marks;
    if (marks == null || !marks.selecting || marks.length != 1) return;
    final index = _current?.indexOf(marks.anchor);
    if (widget.active && index != null) _cursorTo(index);
  }

  /// The cursor on the tile at [index], which a pointer marked, and the
  /// keyboard with it from a hand that has one.
  void _cursorTo(int index) {
    setState(() {
      _focusIndex = index;
      _keyboardFocus = false;
    });
    if (_marking.takesKeys) _focus.requestFocus();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  /// A mark made or let go — here, in the tree or by a bar: the tiles redraw.
  void _onMarksChanged() {
    if (mounted) setState(() {});
  }

  /// The rows for [revision], recomputed only when the index revision,
  /// the folder or the sort changed — the tree's own cache key (#371).
  ///
  /// Hidden under the tree — [FolderGrid.active] false — the revision is
  /// not part of the key: the pane is kept for its scroll and its folder
  /// (#727), not to keep a folder nobody is looking at fresh, and with a
  /// field order (every save carries one) it would otherwise re-query on
  /// every write. Becoming active again asks for the rows once, with the
  /// revision of that moment.
  Future<_GridRows> _rowsFor(int revision, {required bool followsContents}) {
    final cached = _rows;
    if (cached != null &&
        _rowsSort == widget.sort &&
        _rowsFolder == widget.folder &&
        (!widget.active ||
            (_rowsRevision == revision &&
                _rowsFollowContents == followsContents))) {
      return cached;
    }
    final since = _rowsRevision;
    final dir = _rowsDir;
    if (cached != null &&
        since != null &&
        dir != null &&
        _rowsSort == widget.sort &&
        _rowsFolder == widget.folder &&
        _rowsFollowContents == followsContents) {
      final moved = widget.controller.foldersMovedSince(
        since,
        tree: !followsContents,
      );
      if (moved != null && !moved.contains(dir)) {
        _rowsRevision = revision;
        return cached;
      }
    }
    if (_rowsFolder != widget.folder) _rowsDir = null;
    _rowsRevision = revision;
    _rowsFollowContents = followsContents;
    _rowsSort = widget.sort;
    _rowsFolder = widget.folder;
    return _rows = _load();
  }

  /// The folder's children from the index, falling back to the nearest
  /// ancestor that still exists.
  ///
  /// The folder and the sort are read once, before the first await: a
  /// load the grid has already moved on from must neither query with the
  /// new inputs nor report its own folder as a fallback, which would pull
  /// the grid back to where it was (#727).
  Future<_GridRows> _load() async {
    final asked = widget.folder;
    final sort = widget.sort;
    var at = asked;
    Note? dir;
    while (at.isNotEmpty) {
      final found = await widget.controller.ops?.find(at);
      if (found != null && found.isDir) {
        dir = found;
        break;
      }
      at = parentOf(at);
    }
    final children = await widget.controller.tree.children(
      dir?.id ?? 0,
      sort: sort,
    );
    if (asked == _rowsFolder) _rowsDir = dir?.id ?? 0;
    final rows = _GridRows(
      folder: at,
      rows: nestOcrSidecars(children, (note) => note.name).toList(),
    );
    if (rows.folder != asked &&
        asked == widget.folder &&
        widget.onFolderResolved != null) {
      final resolved = widget.onFolderResolved!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) resolved(rows.folder);
      });
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    // A save writes size and time and nothing a name-ordered grid draws:
    // those tiles stand, and only the field orders follow every change
    // (#751).
    final followsContents = widget.sort.contentMovesRows;
    final controller = widget.controller;
    final revision = followsContents
        ? controller.revision
        : controller.treeRevision;
    return Column(
      children: [
        FolderCrumbs(
          folder: widget.folder,
          onOpen: widget.onGoTo,
          onUp: widget.onUp,
          onMove: widget.onMove ?? (_, _) {},
        ),
        // The walk's focus holds the pane whatever it shows: an empty
        // folder, or one still loading, keeps the keyboard and its way up.
        Expanded(
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: StreamBuilder<int>(
              key: ValueKey<bool>(followsContents),
              stream: followsContents
                  ? controller.events
                  : controller.treeEvents,
              initialData: revision,
              builder: (context, snapshot) => FutureBuilder<_GridRows>(
                future: _rowsFor(
                  snapshot.data ?? revision,
                  followsContents: followsContents,
                ),
                builder: (context, snap) {
                  final rows = snap.data;
                  if (rows == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  _current = rows;
                  if (rows.rows.isEmpty) {
                    final invite =
                        rows.folder.isEmpty &&
                            EmptyLibraryGate.settled(controller)
                        ? widget.emptyRoot?.call()
                        : null;
                    if (invite != null) return invite;
                    return FolderGridEmpty(folder: rows.folder);
                  }
                  return _grid(context, rows);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The grid itself, with the rename field over the tile it edits.
  Widget _grid(BuildContext context, _GridRows rows) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _tiles = FolderGridGeometry(constraints.biggest);
        final renaming = widget.renaming;
        final renamed = rows.indexOf(renaming?.path);
        if (renamed != null) _revealRenaming(renamed);
        return Stack(
          children: [
            _scrollable(context, rows),
            if (renaming != null && renamed != null)
              FolderGridRename(
                note: rows.rows[renamed].$1,
                renaming: renaming,
                tile: _tiles.tileAt(renamed),
                pane: _tiles.size,
                scroll: _scroll,
              ),
          ],
        );
      },
    );
  }

  Widget _scrollable(BuildContext context, _GridRows rows) {
    final background = widget.onBackgroundSecondaryTapUp;
    final grid = GridView.builder(
      key: const Key('folder-grid-scroll'),
      controller: _scroll,
      padding: const EdgeInsets.all(FolderGridGeometry.padding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _tiles.columns,
        mainAxisExtent: FolderGridGeometry.tileHeight,
        crossAxisSpacing: FolderGridGeometry.gap,
        mainAxisSpacing: FolderGridGeometry.gap,
      ),
      itemCount: rows.rows.length,
      itemBuilder: (context, index) {
        final (note, sidecar) = rows.rows[index];
        return _tile(note: note, sidecar: sidecar, index: index);
      },
    );
    // The empty space is the folder shown: a drop there is the folder a
    // child already sits in, so nothing moves — and it must claim the
    // drop, or it would reach nothing at all.
    final move = widget.onMove;
    // A tile dragged to the top or bottom edge scrolls the grid (#1071).
    final scrolling = move == null
        ? grid
        : TreeDragScroll(controller: _scroll, child: grid);
    return GestureDetector(
      key: const Key('folder-grid-background'),
      behavior: HitTestBehavior.translucent,
      // A mouse's click on nothing lets the marks go.
      onTapUp: (details) {
        if (RowMarking.isMouse(details.kind)) widget.marks?.clear();
      },
      onSecondaryTapUp: background == null
          ? null
          : (details) => unawaited(background(rows.folder, details)),
      child: Listener(
        key: _paneKey,
        onPointerDown: (event) {
          _marking.pointer = event.kind;
          if (_keyboardFocus) setState(() => _keyboardFocus = false);
        },
        child: move == null
            ? scrolling
            : DragTarget<List<String>>(
                onWillAcceptWithDetails: (details) =>
                    treeDropPaths(details.data, rows.folder).isNotEmpty,
                onAcceptWithDetails: (details) {
                  final movable = treeDropPaths(details.data, rows.folder);
                  if (movable.isNotEmpty) move(movable, rows.folder);
                },
                builder: (context, _, _) => scrolling,
              ),
      ),
    );
  }

  /// The tile at [index], wired to the grid: its cursor, its selection
  /// and what its gestures do.
  Widget _tile({
    required Note note,
    required bool sidecar,
    required int index,
  }) {
    final longPress = widget.onLongPress;
    final secondary = widget.onSecondaryTapDown;
    final middle = widget.onOpenInNewTab;
    final marks = widget.marks;
    final selecting = marks?.selecting ?? false;
    final open = !note.isDir && note.path == widget.selectedPath;
    return FolderGridTile(
      note: note,
      sidecar: sidecar,
      selected: marks?.fills(note.path, open: open) ?? open,
      mark: marks != null && marks.showsBoxes
          ? (
              marked: marks.contains(note.path),
              // A click on the box is a click in the pane: the cursor comes
              // to the tile, and `Delete` and the menu key act from it.
              onToggle: () {
                _markPressed(note, index);
                _focus.requestFocus();
              },
            )
          : null,
      dragPaths: marks?.dragPaths(note.path),
      // A tap marks in the selection; the folder is entered by its corner.
      onOpenFolder: selecting ? () => _open(note, index) : null,
      focused: _keyboardFocus && _focus.hasPrimaryFocus && _focusIndex == index,
      sort: widget.sort,
      ocrQueue: widget.ocrQueue,
      onTap: () {
        // The keys held mark, as a file manager's do, and so does the
        // selection: neither opens anything.
        if (selecting || _marking.keyed) return _markPressed(note, index);
        // A plain tap lets the marks go, as the tree's does, unless the boxes
        // are shown (#1549).
        if (marks != null) marks.showsBoxes ? marks.moved() : marks.clear();
        _open(note, index);
      },
      onLongPress: selecting
          ? (_) => marks!.mark(note.path)
          : longPress == null
          ? null
          : (anchor) => longPress(note, anchor),
      onSecondaryTapDown: secondary == null
          ? null
          : (details) => _marked.secondaryTap(note, details, secondary),
      onMiddleClick: middle == null ? null : () => middle(note),
      onMove: widget.onMove,
      renaming: widget.renaming?.path == note.path,
    );
  }

  /// A press on the tile at [index] that marks it, and brings the cursor.
  void _markPressed(Note note, int index) {
    _marking.pressed(note.path, index);
    _cursorTo(index);
  }

  /// What several marked tiles ask of a menu and of `Delete`.
  FolderGridMarked get _marked => FolderGridMarked(
    marks: widget.marks,
    onMarkedMenu: widget.onMarkedMenu,
    onDeleteMarked: widget.onDeleteMarked,
    onMenu: widget.onLongPress,
    onDelete: widget.onDelete,
  );

  /// The menu key and `Shift`+`F10` on the focused tile, anchored at the
  /// tile (#1072).
  KeyEventResult _openMenu(_GridRows rows) {
    final index = _focusIndex;
    final box = _paneKey.currentContext?.findRenderObject();
    if (index == null ||
        index < 0 ||
        index >= rows.rows.length ||
        box is! RenderBox ||
        !box.attached) {
      return KeyEventResult.ignored;
    }
    final scrolled = _scroll.hasClients ? _scroll.offset : 0.0;
    final tile = _tiles.tileAt(index).translate(0, -scrolled);
    final opened = _marked.menu(
      rows.rows[index].$1,
      box.localToGlobal(tile.topLeft) & tile.size,
    );
    return opened ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  /// Opens [note], the tile at [index]: a folder is entered, a note opens.
  void _open(Note note, int index) {
    setState(() {
      _focusIndex = index;
      _keyboardFocus = false;
    });
    // A folder takes the keyboard for the walk; a note opens for writing and
    // the shell gives the caret to it (#727), so taking the keys here would
    // leave the note unable to be typed into.
    if (note.isDir) _focus.requestFocus();
    widget.onOpen(note);
  }

  /// Brings the tile being renamed into view, so its field is on screen
  /// when it opens.
  void _revealRenaming(int index) {
    final path = widget.renaming?.path;
    if (path == null || path == _revealed) return;
    _revealed = path;
    _ensureVisible(index);
  }

  /// The keyboard: the arrows, Home/End and PgUp/PgDn walk the tiles,
  /// Enter opens, Backspace or Alt+Up goes up, F2 renames and Delete
  /// deletes the focused tile. `Shift`+a key that walks takes the tiles on
  /// the way, `Ctrl`+`A` every tile, and `Space` marks the focused one.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!widget.active) return KeyEventResult.ignored;
    // Ancestor of the rename field too: keys reach here from it, and a
    // Backspace in a name must not walk the grid up.
    if (!_focus.hasPrimaryFocus) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final keys = HardwareKeyboard.instance;
    // `Esc` lets the marks go, as it does in the tree.
    final marks = widget.marks;
    if (key == LogicalKeyboardKey.escape && marks != null && marks.isNotEmpty) {
      marks.clear();
      return KeyEventResult.handled;
    }
    // The menu key and `Shift`+`F10` open the focused tile's menu, as the
    // tree's do (#1072).
    final current = _current;
    if (current != null &&
        !keys.isControlPressed &&
        !keys.isAltPressed &&
        !keys.isMetaPressed &&
        (key == LogicalKeyboardKey.contextMenu ||
            (key == LogicalKeyboardKey.f10 && keys.isShiftPressed))) {
      return _openMenu(current);
    }
    // Alt+Up is the pane's own way up (#727) — the one modified key the
    // walk keeps.
    if (key == LogicalKeyboardKey.arrowUp && keys.isAltPressed) return _up();
    final rows = _current;
    final count = rows?.rows.length ?? 0;
    final shift = keys.isShiftPressed;
    if (marks != null &&
        count > 0 &&
        RowMarking.adding &&
        !shift &&
        !keys.isAltPressed &&
        key == LogicalKeyboardKey.keyA) {
      _marking.selectAll();
      return KeyEventResult.handled;
    }
    // A range begun with the keys starts where the pane already is.
    final at = _focusIndex ?? (shift ? rows?.indexOf(widget.selectedPath) : 0);
    final step = RowMarking.adding || keys.isAltPressed || count == 0
        ? null
        : _tiles.stepOf(key, at ?? 0, count)?.clamp(0, count - 1);
    if (step != null && (!shift || marks != null)) {
      shift ? _marking.extendTo(step) : marks?.moved();
      setState(() {
        _focusIndex = step;
        _keyboardFocus = true;
      });
      _ensureVisible(step);
      return KeyEventResult.handled;
    }
    // Every other modified key belongs to the app's accelerators (#23):
    // Alt+Left and Alt+Right walk the notes' history, Ctrl+Shift+PageUp
    // and PageDown the journal — the walk claims the plain key or none.
    if (keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed ||
        shift) {
      return KeyEventResult.ignored;
    }
    // The way up needs no tile: an empty folder is left as a full one is.
    if (key == LogicalKeyboardKey.backspace) return _up();
    if (rows == null || count == 0) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      return _activate(rows);
    }
    final path = _focusedPath(rows);
    if (key == LogicalKeyboardKey.delete) {
      return _marked.delete(path)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (path == null) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.f2) {
      widget.onRename?.call(path);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && marks != null) {
      marks.toggle(path);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Backspace or Alt+Up: up one folder, or nothing at the root.
  KeyEventResult _up() {
    if (widget.folder.isEmpty) return KeyEventResult.ignored;
    widget.onUp();
    return KeyEventResult.handled;
  }

  /// Enter on the focused tile: a folder to enter, a note to open.
  KeyEventResult _activate(_GridRows rows) {
    final index = _focusIndex;
    if (index == null || index < 0 || index >= rows.rows.length) {
      return KeyEventResult.ignored;
    }
    widget.onOpen(rows.rows[index].$1);
    return KeyEventResult.handled;
  }

  /// The path of the focused tile, or null while none is focused.
  String? _focusedPath(_GridRows rows) {
    final index = _focusIndex;
    if (index == null || index < 0 || index >= rows.rows.length) return null;
    return rows.rows[index].$1.path;
  }

  /// Scrolls the tile at [index] into view, a third down the pane when it
  /// has to move: the focused tile, or the one being renamed.
  void _ensureVisible(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final Rect(:top, :bottom) = _tiles.tileAt(index);
      final position = _scroll.position;
      if (top >= position.pixels &&
          bottom <= position.pixels + position.viewportDimension) {
        return;
      }
      _scroll.jumpTo(
        (top - position.viewportDimension / 3).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    });
  }
}
