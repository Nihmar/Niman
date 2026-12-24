/// The whiteboard surface (#1609): a `.canvas` file panned and zoomed, with
/// only the cards on screen built, at three distances.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/lru_cache.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/ui/note_save_pipeline.dart' show NoteSavePipeline;
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_chrome.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_fit.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_inline_editor.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_view.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_note_picker.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice_bar.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_painters.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_session.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_dialog.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

part 'whiteboard_pane_editing.dart';
part 'whiteboard_pane_commands.dart';

/// A whiteboard file's surface, reading and saving it as the library's notes
/// do.
final class WhiteboardPane extends StatefulWidget {
  /// The whiteboard at absolute [path], library-relative [libraryPath].
  const new({
    required this.path,
    required this.libraryPath,
    required this.root,
    this.services = const NoteServices(),
    this.active = true,
    this.initialMemento,
    this.initialAnchor,
    this.onMemento,
    this.load,
    this.reloadToken = 0,
    this.movedFrom,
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

  /// Whether this pane is the one showing.
  final bool active;

  /// Where the tab was left: its whiteboard place and zoom.
  final NoteMemento? initialMemento;

  /// The card to select and centre when opened from a link (#1612).
  final String? initialAnchor;

  /// Receives the tab's place and zoom as they change.
  final void Function(NoteMemento memento)? onMemento;

  /// Counts up when the file may have changed on disk: the pane looks at it
  /// again.
  final int reloadToken;

  /// The absolute path this whiteboard had, when its file was just moved: the
  /// tab keeps it as it is, with its undo.
  final String? movedFrom;

  /// Reads the file; null reads [path] off the UI isolate. A test seam.
  final Future<WhiteboardRead> Function()? load;

  @override
  State<WhiteboardPane> createState() => _WhiteboardPaneState();
}

final class _WhiteboardPaneState extends State<WhiteboardPane> {
  static const double _minZoom = 0.15;
  static const double _maxZoom = 4;

  late WhiteboardSession _session;
  late final AppLifecycleListener _lifecycle;
  WhiteboardIndex? _index;

  Offset _view = Offset.zero;
  double _zoom = 1;
  bool _fitted = false;

  Offset _startView = Offset.zero;
  double _startZoom = 1;
  Offset _startFocal = Offset.zero;

  final Set<String> _fullReady = {};
  Set<String> _selection = {};
  String? _pendingFocus;
  Set<String> _dragIds = {};
  Offset _dragDelta = Offset.zero;
  String? _resizeId;
  WhiteboardCorner? _resizeCorner;
  Offset _resizeDelta = Offset.zero;
  String? _connectFrom;
  String? _editingId;
  bool _inlineRemember = true;
  Duration? _lastBackgroundDown;
  Offset _lastBackgroundPoint = Offset.zero;
  bool _suppressClear = false;
  bool _pendingBackgroundTap = false;
  WhiteboardNode? _dragCandidate;
  int? _dragPointer;
  Offset _dragStart = Offset.zero;
  int? _resizePointer;
  int? _connectPointer;
  int _pointerCount = 0;
  int? _turnUndoDepth;
  bool _listMode = false;
  final FocusNode _focusNode = FocusNode();
  bool _layoutBudgetScheduled = false;
  final Map<String, WhiteboardNode> _nodesById = {};

  final LruCache<String, Future<NotePreviewText?>> _previews = LruCache(48);
  Timer? _rememberTimer;
  NoteMemento? _memento;

  @override
  void initState() {
    super.initState();
    _openSession();
    // Android may end the process in the background: what is not saved yet
    // goes now, and the file is looked at again on the way back.
    _lifecycle = AppLifecycleListener(
      onHide: () => _session.saveInBackground(),
      onPause: () => _session.saveInBackground(),
      onResume: () => unawaited(_session.reload()),
    );
  }

  void _openSession() {
    final memento = widget.initialMemento;
    _memento = memento;
    _view = Offset(memento?.canvasX ?? 0, memento?.canvasY ?? 0);
    _zoom = memento?.canvasZoom ?? 1;
    _fitted = memento?.canvasZoom != null;
    _pendingFocus = widget.initialAnchor;
    _session = WhiteboardSession(
      path: widget.path,
      services: widget.services,
      onNotice: _onNotice,
    )..addListener(_onSession);
    unawaited(_session.load(widget.load));
  }

  void _onNotice(WhiteboardNotice notice) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      whiteboardNoticeBar(notice, path: widget.path, retry: _session.retry),
    );
  }

  void _onSession() {
    if (!mounted) return;
    // The steps went with a change of the file: none is the note's any more.
    if (!_session.canUndo && !_session.canRedo) _turnUndoDepth = null;
    final doc = _session.document;
    if (doc != null) {
      _index = WhiteboardIndex(doc.nodes);
      _nodesById
        ..clear()
        ..addEntries(doc.nodes.map((node) => MapEntry(node.id, node)));
      _fullReady.retainAll(doc.nodes.map((node) => node.id));
      if (_editingId != null && doc.node(_editingId!) == null) {
        _editingId = null;
      }
    }
    setState(() {});
  }

  /// Nothing of the whiteboard before is left on this one.
  void _showAnother() {
    _index = null;
    _nodesById.clear();
    _previews.clear();
    _fullReady.clear();
    _selection = {};
    _connectFrom = null;
    _editingId = null;
    _turnUndoDepth = null;
    _cancelDrag();
    _openSession();
  }

  bool get _isEditing =>
      widget.services.features?.value.isOn(LibraryFeature.whiteboards) ?? true;

  @override
  void didUpdateWidget(WhiteboardPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    _session.services = widget.services;
    if (widget.path != oldWidget.path) {
      final from = widget.movedFrom;
      if (from != null && p.equals(from, oldWidget.path)) {
        _session.moved(widget.path);
      } else {
        // The phone shows every file in one place: another whiteboard.
        _rememberTimer?.cancel();
        oldWidget.onMemento?.call(_currentMemento());
        _session
          ..removeListener(_onSession)
          ..close();
        _showAnother();
      }
    } else if (widget.reloadToken != oldWidget.reloadToken) {
      unawaited(_session.reload());
    }
    if (widget.initialAnchor != null &&
        widget.initialAnchor != oldWidget.initialAnchor) {
      _pendingFocus = widget.initialAnchor;
    }
  }

  @override
  void dispose() {
    _rememberTimer?.cancel();
    _lifecycle.dispose();
    _session.removeListener(_onSession);
    widget.onMemento?.call(_currentMemento());
    _focusNode.dispose();
    _session.close();
    super.dispose();
  }

  NoteMemento _currentMemento() => (_memento ?? const NoteMemento()).copyWith(
    canvasX: _view.dx,
    canvasY: _view.dy,
    canvasZoom: _zoom,
  );

  void _rememberSoon() {
    _rememberTimer?.cancel();
    _rememberTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      widget.onMemento?.call(_currentMemento());
    });
  }

  void _refresh(VoidCallback fn) => setState(fn);

  void _fit(Size viewport) {
    final doc = _session.document;
    if (doc == null) return;
    final fit = fitWhiteboard(doc.nodes, viewport, minZoom: _minZoom);
    _view = fit.$1;
    _zoom = fit.$2;
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startView = _view;
    _startZoom = _zoom;
    _startFocal = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_dragCandidate != null ||
        _resizeId != null ||
        _dragIds.isNotEmpty ||
        _connectPointer != null) {
      return;
    }
    final zoom = (_startZoom * details.scale).clamp(_minZoom, _maxZoom);
    final world = _startView + _startFocal / _startZoom;
    final view = world - details.localFocalPoint / zoom;
    setState(() {
      _zoom = zoom;
      _view = view;
    });
    _rememberSoon();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final pressed =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (pressed) {
      final world = _view + event.localPosition / _zoom;
      final factor = math.exp(-event.scrollDelta.dy * 0.0015);
      final zoom = (_zoom * factor).clamp(_minZoom, _maxZoom);
      setState(() {
        _zoom = zoom;
        _view = world - event.localPosition / zoom;
      });
    } else {
      setState(() {
        _view += event.scrollDelta / _zoom;
      });
    }
    _rememberSoon();
  }

  Future<NotePreviewText?> _previewOf(String path) {
    final kept = _previews[path];
    if (kept != null) return kept;
    final source = widget.services.linkSource;
    if (source == null) return Future.value();
    final future = source.previewText(path);
    _previews[path] = future;
    return future;
  }

  Future<void> _editText(WhiteboardNode node) async {
    if (!node.isText) return;
    _fullReady.add(node.id);
    _startInlineEditor(node);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final features = widget.services.features?.value ?? const Features();
    if (!isWhiteboardFile(widget.libraryPath, features)) {
      return const SizedBox.shrink();
    }
    if (_session.unread case final unread?) {
      return WhiteboardUnreadableView(unread: unread);
    }
    final doc = _session.document;
    if (doc == null) {
      return const Center(
        key: Key('whiteboard-loading'),
        child: CircularProgressIndicator(),
      );
    }
    if (_listMode) {
      return Stack(
        key: const Key('whiteboard-list-mode'),
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: WhiteboardListView(
              doc: doc,
              onOpen: _openFromList,
              onEdit: (node) => unawaited(_editTextDialog(node)),
              onDelete: _deleteNode,
              onConnect: _connectFromList,
              onMove: (node) => unawaited(_moveToGroupPrompt(node)),
              connectFrom: _connectFrom,
            ),
          ),
          if (_connectFrom != null) _connectPrompt(),
          if (_isEditing)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Center(child: _buildToolbar()),
            ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (!_fitted && size.width > 0 && size.height > 0) {
          _fitted = true;
          _fit(size);
        }
        if (_pendingFocus case final id?) {
          final node = _nodesById[id];
          if (node != null) {
            _selection = {id};
            _view = Offset(
              node.x + node.width / 2 - size.width / _zoom / 2,
              node.y + node.height / 2 - size.height / _zoom / 2,
            );
            _rememberSoon();
          }
          _pendingFocus = null;
        }
        final visibleWorld = Rect.fromLTWH(
          _view.dx,
          _view.dy,
          size.width / _zoom,
          size.height / _zoom,
        ).inflate(64 / _zoom);
        final visible = _index?.visible(visibleWorld) ?? const [];
        _scheduleFullLayout(visible);
        final order = {
          for (var i = 0; i < doc.nodes.length; i++) doc.nodes[i].id: i,
        };
        final groups = [
          for (final node in visible)
            if (node.isGroup) node,
        ];
        final cards = [
          for (final node in visible)
            if (!node.isGroup) node,
        ]..sort((a, b) => (order[a.id] ?? 0).compareTo(order[b.id] ?? 0));
        final detail = _zoom < 0.35
            ? WhiteboardCardDetail.patch
            : _zoom < 0.75
            ? WhiteboardCardDetail.title
            : WhiteboardCardDetail.full;
        return DragTarget<List<String>>(
          onWillAcceptWithDetails: (details) => details.data.isNotEmpty,
          onAcceptWithDetails: (details) => _acceptDropped(details.data),
          builder: (context, _, _) => Focus(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _onKey,
            child: Listener(
              onPointerDown: (_) => _focusNode.requestFocus(),
              child: KeyedSubtree(
                key: const Key('whiteboard-pane'),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        key: const Key('whiteboard-background'),
                        painter: WhiteboardBackgroundPainter(
                          view: _view,
                          zoom: _zoom,
                          grid: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.45,
                          ),
                          surface: theme.colorScheme.surface,
                        ),
                      ),
                    ),
                    for (final group in _orderedGroups(groups))
                      _placed(
                        group,
                        detail,
                        WhiteboardCardView(
                          node: group,
                          detail: group.height * _zoom < 60
                              ? WhiteboardCardDetail.patch
                              : detail == WhiteboardCardDetail.patch
                              ? WhiteboardCardDetail.patch
                              : WhiteboardCardDetail.title,
                          onOpen: () => unawaited(_onCardTap(group)),
                          root: widget.root,
                          services: widget.services,
                          selected: _selection.contains(group.id),
                        ),
                        selected: _selection.contains(group.id),
                      ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          key: const Key('whiteboard-arrows'),
                          painter: WhiteboardArrowsPainter(
                            edges: doc.edges,
                            nodes: {
                              ..._nodesById,
                              for (final node in doc.nodes) node.id: node,
                            },
                            view: _view,
                            zoom: _zoom,
                            defaultColor: theme.colorScheme.onSurfaceVariant,
                            labelColor: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Listener(
                        onPointerSignal: _onPointerSignal,
                        onPointerDown: _onSurfacePointerDown,
                        onPointerMove: _onSurfacePointerMove,
                        onPointerUp: _onSurfacePointerUp,
                        onPointerCancel: _onSurfacePointerCancel,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _clearSelection,
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (final card in cards)
                                _placed(
                                  card,
                                  detail,
                                  card.id == _editingId && card.isText
                                      ? WhiteboardInlineEditor(
                                          nodeId: card.id,
                                          initialText: card.text ?? '',
                                          onChanged: (value) =>
                                              _inlineChanged(card.id, value),
                                          onDone: _endInlineEditing,
                                        )
                                      : WhiteboardCardView(
                                          node: card,
                                          detail: _cardDetail(card, detail),
                                          onOpen: () =>
                                              unawaited(_onCardTap(card)),
                                          root: widget.root,
                                          services: widget.services,
                                          preview:
                                              card.isFile &&
                                                  _isNote(card.file ?? '')
                                              ? _previewOf(card.file!)
                                              : null,
                                          selected: _selection.contains(
                                            card.id,
                                          ),
                                          onLookFor: () =>
                                              unawaited(_lookForCard(card)),
                                        ),
                                  selected: _selection.contains(card.id),
                                ),
                              ..._resizeHandles(theme),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (doc.nodes.isEmpty)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Center(
                            child: Text(
                              AppStrings.whiteboardEmpty,
                              key: const Key('whiteboard-empty'),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_connectFrom != null) _connectPrompt(),
                    if (_isEditing)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Center(child: _buildToolbar()),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<WhiteboardNode> _orderedGroups(List<WhiteboardNode> groups) =>
      [...groups]
        ..sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));

  WhiteboardCardDetail _cardDetail(
    WhiteboardNode card,
    WhiteboardCardDetail detail,
  ) {
    if (detail != WhiteboardCardDetail.full) return detail;
    if (_fullReady.contains(card.id)) return detail;
    return WhiteboardCardDetail.title;
  }

  void _scheduleFullLayout(List<WhiteboardNode> visible) {
    if (_zoom < 0.75 || _layoutBudgetScheduled) return;
    final waiting = [
      for (final node in visible)
        if (!node.isGroup && !_fullReady.contains(node.id)) node,
    ];
    if (waiting.isEmpty) return;
    _layoutBudgetScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _layoutBudgetScheduled = false;
      if (!mounted) return;
      final add = waiting.take(4).map((node) => node.id).toList();
      if (add.isEmpty) return;
      setState(() => _fullReady.addAll(add));
    });
  }

  Widget _placed(
    WhiteboardNode node,
    WhiteboardCardDetail detail,
    Widget child, {
    bool selected = false,
  }) {
    final geo = _previewGeometry(node);
    final left = (geo.x - _view.dx) * _zoom;
    final top = (geo.y - _view.dy) * _zoom;
    final scaledWidth = geo.width * _zoom;
    final scaledHeight = geo.height * _zoom;
    final width = scaledWidth < 1 ? 1.0 : scaledWidth;
    final height = scaledHeight < 1 ? 1.0 : scaledHeight;
    final Widget body = detail == WhiteboardCardDetail.patch
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: child is WhiteboardCardView && child.node.isGroup
                ? child
                : const SizedBox.expand(),
          )
        : FittedBox(
            fit: BoxFit.fill,
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(width: geo.width, height: geo.height, child: child),
          );
    return Positioned(
      key: ValueKey('placed-${node.id}'),
      left: left,
      top: top,
      width: width,
      height: height,
      child: body,
    );
  }

  void _zoomBy(double factor) {
    final box = context.findRenderObject() as RenderBox?;
    final center = box == null
        ? const Offset(200, 200)
        : box.size.center(Offset.zero);
    final world = _view + center / _zoom;
    final zoom = (_zoom * factor).clamp(_minZoom, _maxZoom);
    setState(() {
      _zoom = zoom;
      _view = world - center / zoom;
    });
    _rememberSoon();
  }
}

bool _isNote(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.md') || lower.endsWith('.markdown');
}
