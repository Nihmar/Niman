/// A whiteboard in a tab (#1609): a `.canvas` file on its surface or as a
/// List, with its bars, read and saved as the library's notes are.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show defaultAttachmentsFolder;
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_bars.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_focus.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_handle.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_keyboard.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_keys.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_view.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice_bar.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_overlays.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_side_panel.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_surface.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_surface_view.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_top_bar.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_unreadable.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_workings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;

/// One open whiteboard.
final class WhiteboardPane extends StatefulWidget {
  /// The whiteboard at absolute [path], library-relative [libraryPath].
  const new({
    required this.path,
    required this.libraryPath,
    required this.root,
    this.services = const NoteServices(),
    this.attachmentsFolder = defaultAttachmentsFolder,
    this.active = true,
    this.movedFrom,
    this.reloadToken = 0,
    this.initialMemento,
    this.initialAnchor,
    this.anchorRequests = 0,
    this.onMemento,
    this.onHistory,
    this.actions = const [],
    this.load,
    super.key,
  });

  /// Absolute path of the `.canvas` file.
  final String path;

  /// The file's library-relative path.
  final String libraryPath;

  /// The library's absolute root, or null outside one.
  final String? root;

  /// What the open library lends: saving, previews, opening notes.
  final NoteServices services;

  /// The library's folder for the files brought in.
  final String attachmentsFolder;

  /// Whether this pane is the one showing.
  final bool active;

  /// The path the file had before it was renamed or moved: the same
  /// whiteboard, looked at as it was.
  final String? movedFrom;

  /// Changes when the file may have changed on disk.
  final int reloadToken;

  /// Where the tab was left: its whiteboard place and zoom.
  final NoteMemento? initialMemento;

  /// The card to select and put in the middle, when a link leads to it
  /// (#1612).
  final String? initialAnchor;

  /// Counts the links followed: the same one twice goes to its card twice.
  final int anchorRequests;

  /// Receives the tab's place and zoom as they change.
  final void Function(NoteMemento memento)? onMemento;

  /// Opens the file's history, from a file that cannot be read.
  final VoidCallback? onHistory;

  /// The shell's buttons for the head of the pane.
  final List<Widget> actions;

  /// Reads the file; null reads [path] off the UI isolate. A test seam.
  final Future<WhiteboardRead> Function()? load;

  @override
  State<WhiteboardPane> createState() => WhiteboardPaneState();
}

/// The pane's state, which the shell reaches as a [WhiteboardHandle].
final class WhiteboardPaneState extends State<WhiteboardPane>
    implements WhiteboardHandle {
  /// Narrower than this there is a phone's room.
  static const double _narrow = 600;

  /// The least width for the library's files beside the surface.
  static const double _besideRoom = 720;

  late WhiteboardWorkings _open;
  late WhiteboardKeyboard _keyboard;

  final WhiteboardFocus _focus = WhiteboardFocus();
  GlobalKey<PopupMenuButtonState<VoidCallback>> _menuKey = GlobalKey();

  bool _list = false;

  /// Whether the library's files are beside the surface, and whether there is
  /// room for them.
  bool _panel = false;
  bool _roomBeside = false;

  /// Whether the view is where it should be: remembered, or fitted.
  bool _placed = false;
  String? _anchor;
  Timer? _remembering;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _anchor = widget.initialAnchor;
    _start(widget.initialMemento);
    // Android may end the process in the background: what is not saved yet
    // goes now, and the file is looked at again on the way back.
    _lifecycle = AppLifecycleListener(
      onHide: () => _open.session.saveInBackground(),
      onPause: () => _open.session.saveInBackground(),
      onResume: _reload,
    );
  }

  void _start(NoteMemento? memento) {
    _placed = memento?.canvasZoom != null;
    final open = _open = WhiteboardWorkings(
      path: widget.path,
      viewport: WhiteboardViewport(
        place: Offset(memento?.canvasX ?? 0, memento?.canvasY ?? 0),
        zoom: memento?.canvasZoom ?? 1,
      ),
      services: () => widget.services,
      root: () => widget.root,
      libraryPath: () => widget.libraryPath,
      attachmentsFolder: () => widget.attachmentsFolder,
      context: () => mounted ? context : null,
      write: _write,
      onNotice: _onNotice,
      openPanel: _openPanel,
    );
    _menuKey = GlobalKey();
    _keyboard = WhiteboardKeyboard(
      controller: open.controller,
      adding: open.adding,
      flows: open.flows,
      onFit: _fit,
      openMenu: () {
        final menu = _menuKey.currentState;
        menu?.showButtonMenu();
        return menu != null;
      },
      toBars: _focus.toBars,
      tools: () => _open.toolsKey.currentContext,
    );
    open.controller.addListener(_changed);
    open.controller.selection.addListener(_changed);
    open.viewport.addListener(_rememberSoon);
    unawaited(open.session.load(widget.load));
  }

  void _onNotice(WhiteboardNotice notice) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    // Each try says it again, and one at a time is enough.
    if (notice == .idTwice) messenger?.removeCurrentSnackBar();
    messenger?.showSnackBar(
      whiteboardNoticeBar(
        notice,
        path: widget.path,
        retry: _open.session.retry,
        choose: _open.flows.chooseTexts,
      ),
    );
  }

  void _stop(void Function(NoteMemento memento)? onMemento) {
    _remembering?.cancel();
    onMemento?.call(_memento());
    _open.close();
    // Not yet in the middle of a build: what draws it may still listen.
    final viewport = _open.viewport;
    WidgetsBinding.instance.addPostFrameCallback((_) => viewport.dispose());
  }

  @override
  void didUpdateWidget(WhiteboardPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget;
    _open.session.services = widget.services;
    final from = widget.movedFrom;
    if (old.path != widget.path && from != null && p.equals(from, old.path)) {
      _open.moved(widget.path);
    } else if (old.path != widget.path) {
      // The phone shows one file after another in the same pane.
      _stop(old.onMemento);
      _anchor = widget.initialAnchor;
      _list = false;
      _start(widget.initialMemento);
    } else if (old.reloadToken != widget.reloadToken) {
      _reload();
    }
    if (old.services.linkSource != widget.services.linkSource ||
        old.services.libraryRoot != widget.services.libraryRoot) {
      _open.lookAnew();
    }
    if (widget.initialAnchor != old.initialAnchor ||
        widget.anchorRequests != old.anchorRequests) {
      _anchor = widget.initialAnchor;
      // The List has no place to show it.
      if (_anchor != null) _list = false;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stop(widget.onMemento);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Looks at the file again.
  void _reload() => unawaited(_open.session.reload());

  NoteMemento _memento() =>
      (widget.initialMemento ?? const NoteMemento()).copyWith(
        canvasX: _open.viewport.place.dx,
        canvasY: _open.viewport.place.dy,
        canvasZoom: _open.viewport.zoom,
      );

  void _rememberSoon() {
    _remembering?.cancel();
    _remembering = Timer(const Duration(milliseconds: 250), () {
      if (mounted) widget.onMemento?.call(_memento());
    });
  }

  void _fit() => _open.viewport.fit(
    _open.controller.scene?.bounds,
    // The bar at the foot covers nothing.
    margin: const EdgeInsets.fromLTRB(48, 48, 48, 96),
  );

  /// Shows the library's files beside the surface, or puts them away: false
  /// where they do not fit.
  bool _openPanel() {
    if (_list || !_roomBeside || widget.services.findNotes == null) {
      return false;
    }
    _panel ? _closePanel() : setState(() => _panel = true);
    return true;
  }

  void _closePanel() {
    setState(() => _panel = false);
    _focus.surface.requestFocus();
  }

  // The shell's.

  @override
  bool get canAttach => widget.root != null && _open.controller.scene != null;

  @override
  Future<bool> attachFiles(List<String> paths) => _open.adding.attach(paths);

  @override
  void takeFocus() => _focus.surface.requestFocus();

  // The keyboard.

  /// The keys that work wherever the keyboard is in the pane, but in a text
  /// being written: there they are the text's.
  KeyEventResult _paneKey(FocusNode node, KeyEvent event) {
    final typing =
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<EditableText>() !=
        null;
    if (typing || _focus.surface.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    final command = whiteboardKeyCommand(
      event,
      control: keys.isControlPressed || keys.isMetaPressed,
      shift: keys.isShiftPressed,
      alt: keys.isAltPressed,
    );
    switch (command) {
      case WhiteboardKeyCommand.undo || WhiteboardKeyCommand.redo:
        return _keyboard.handle(event);
      case WhiteboardKeyCommand.leave || WhiteboardKeyCommand.bars:
        if (_open.controller.selection.connecting != null) {
          _open.controller.selection.stopConnecting();
        }
        if (_list) return KeyEventResult.ignored;
        _focus.surface.requestFocus();
        return KeyEventResult.handled;
      case _:
        return KeyEventResult.ignored;
    }
  }

  KeyEventResult _onSurfaceKey(FocusNode node, KeyEvent event) =>
      node.hasPrimaryFocus ? _keyboard.handle(event) : KeyEventResult.ignored;

  /// Opens a text card to be written in, where it is shown.
  void _write(String id) {
    if (!_list) return _open.controller.startWriting(id);
    final node = _open.controller.scene?.nodes[id];
    if (node != null) unawaited(_open.flows.editText(node));
  }

  void _doneWriting() {
    // Escape leaves the text for its card; a press elsewhere has already said
    // where the keyboard goes.
    final had = _focus.editor.hasFocus;
    _open.controller.selection.stopEditing();
    if (had) _focus.surface.requestFocus();
  }

  // The pane.

  @override
  Widget build(BuildContext context) {
    final features = widget.services.features?.value ?? const Features();
    if (!isWhiteboardFile(widget.libraryPath, features)) {
      return const SizedBox.shrink();
    }
    final scene = _open.controller.scene;
    final unread = _open.session.unread;
    final touch = thumbDense(Theme.of(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrow;
        _roomBeside = !touch && constraints.maxWidth >= _besideRoom;
        return Focus(
          focusNode: _focus.pane,
          onKeyEvent: _paneKey,
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Column(
              children: [
                if (unread != null || scene == null)
                  // The file's menu stays within reach.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: widget.actions,
                  )
                else
                  WhiteboardFocus.ordered(
                    5,
                    WhiteboardTopBar(
                      open: _open,
                      list: _list,
                      onList: _showList,
                      touch: touch,
                      narrow: narrow,
                      onFit: _fit,
                      actions: widget.actions,
                    ),
                  ),
                Expanded(
                  child: unread != null
                      ? WhiteboardUnreadableView(
                          unread: unread,
                          onHistory: widget.onHistory,
                        )
                      : scene == null
                      ? const Center(
                          key: Key('whiteboard-loading'),
                          child: CircularProgressIndicator(),
                        )
                      : _list
                      ? _asList(scene, touch: touch)
                      : _besidePanel(
                          WhiteboardSurfaceView(
                            open: _open,
                            scene: scene,
                            surface: (size) =>
                                _surface(scene, size, touch: touch),
                            focus: _focus,
                            onKey: _onSurfaceKey,
                            onFit: _fit,
                            menuKey: _menuKey,
                            active: widget.active,
                            touch: touch,
                            narrow: narrow,
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _besidePanel(Widget surface) => Row(
    children: [
      Expanded(child: surface),
      if (_panel && _roomBeside) ...[
        const VerticalDivider(width: 1),
        WhiteboardFocus.ordered(
          6,
          WhiteboardSidePanel(open: _open, onClose: _closePanel),
        ),
      ],
    ],
  );

  void _showList(bool list) {
    if (list == _list) return;
    final selection = _open.controller.selection
      ..stopEditing()
      ..stopConnecting();
    if (selection.choosing) selection.clear();
    setState(() => _list = list);
  }

  Widget _asList(WhiteboardScene scene, {required bool touch}) {
    final controller = _open.controller;
    final connecting = controller.selection.connecting;
    return Stack(
      key: const Key('whiteboard-list-mode'),
      fit: StackFit.expand,
      children: [
        Padding(
          // The last row clears the bar, the first what is at the head.
          padding: EdgeInsets.only(
            top: WhiteboardHead.saysOf(_open, scene) ? 56 : 0,
            bottom: 72,
          ),
          child: WhiteboardListView(
            doc: scene.document,
            onOpen: (node) => node.isText
                ? _open.flows.editText(node)
                : _open.flows.open(node),
            onEdit: _open.flows.editText,
            onDelete: (node) => controller.commands.delete(node.id),
            onConnect: (node) => connecting == null
                ? controller.selection.connect(node.id)
                : controller.finishConnecting(node.id),
            onMove: _open.flows.moveToGroup,
            onRenameGroup: _open.flows.nameGroup,
            onDeleteGroup: (group) => controller.commands.delete(group.id),
            onAdd: (group) => _open.adding.askWhatToAdd(
              from: touch ? null : _open.toolsKey.currentContext,
              into: group,
            ),
            sources: _open.sources,
            connectFrom: connecting?.from,
          ),
        ),
        if (connecting == null)
          WhiteboardHead(open: _open, scene: scene)
        else
          WhiteboardConnecting(open: _open, scene: scene),
        if (touch)
          WhiteboardAddButton(open: _open)
        else
          WhiteboardFoot(open: _open),
      ],
    );
  }

  Widget _surface(WhiteboardScene scene, Size size, {required bool touch}) {
    if (size.isEmpty) return const SizedBox.shrink();
    final viewport = _open.viewport;
    final resized = !viewport.size.isEmpty && viewport.size != size;
    viewport.layOut(size);
    // Nothing draws the view yet the first time it has a size.
    if (!_placed) {
      _placed = true;
      _fit();
    }
    final writing = _open.controller.selection.editing != null;
    if (_anchor != null || (resized && writing)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final anchor = _anchor;
        _anchor = null;
        // The keyboard of a phone came up over the text being written.
        anchor == null
            ? _open.controller.reveal()
            : _open.controller.goTo(anchor);
      });
    }
    return WhiteboardSurface(
      open: _open,
      scene: scene,
      root: widget.root,
      services: widget.services,
      touch: touch,
      focus: _focus,
      onEditorDone: _doneWriting,
    );
  }
}
