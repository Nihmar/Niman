/// The whiteboard surface (#1609): a `.canvas` file panned and zoomed, with
/// only the cards on screen built, at three distances.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/lru_cache.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/links/note_preview_text.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_chrome.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_painters.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_text_dialog.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/workspace/note_memento.dart';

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

  /// Reads the file; null reads [path] off the UI isolate. A test seam.
  final Future<WhiteboardRead> Function()? load;

  @override
  State<WhiteboardPane> createState() => _WhiteboardPaneState();
}

final class _WhiteboardPaneState extends State<WhiteboardPane> {
  static const double _minZoom = 0.15;
  static const double _maxZoom = 4;

  WhiteboardDocument? _document;
  WhiteboardIndex? _index;
  WhiteboardUnreadable? _unread;
  String? _text;

  Offset _view = Offset.zero;
  double _zoom = 1;
  bool _fitted = false;

  Offset _startView = Offset.zero;
  double _startZoom = 1;
  Offset _startFocal = Offset.zero;

  final Set<String> _fullReady = {};
  String? _selected;
  String? _pendingFocus;
  bool _layoutBudgetScheduled = false;
  final Map<String, WhiteboardNode> _nodesById = {};

  final LruCache<String, Future<NotePreviewText?>> _previews = LruCache(48);
  Timer? _rememberTimer;
  Timer? _saveTimer;
  Future<void>? _saving;
  bool _dirty = false;
  final int _session = 1;
  NoteMemento? _memento;
  final List<String> _undo = [];
  final List<String> _redo = [];
  _WhiteboardUnsaved? _unsaved;

  @override
  void initState() {
    super.initState();
    final memento = widget.initialMemento;
    _memento = memento;
    _view = Offset(memento?.canvasX ?? 0, memento?.canvasY ?? 0);
    _zoom = memento?.canvasZoom ?? 1;
    _fitted = memento?.canvasZoom != null;
    _unsaved = _WhiteboardUnsaved(this);
    _pendingFocus = widget.initialAnchor;
    widget.services.unsavedTracker?.register(_unsaved!);
    unawaited(_load());
  }

  Future<void> _load() async {
    final read = widget.load != null
        ? await widget.load!()
        : await readWhiteboard(widget.path);
    if (!mounted) return;
    switch (read) {
      case WhiteboardLoaded(:final document):
        _takeText(document.text);
        setState(() {});
      case WhiteboardUnreadable():
        setState(() {
          _unread = read;
          _text = read.text;
        });
    }
  }

  void _takeText(String text) {
    final document = WhiteboardDocument.parse(text);
    _document = document;
    _text = text;
    _index = WhiteboardIndex(document.nodes);
    _nodesById
      ..clear()
      ..addEntries(document.nodes.map((node) => MapEntry(node.id, node)));
    _fullReady.retainAll(document.nodes.map((node) => node.id));
  }

  bool get _isEditing =>
      widget.services.features?.value.isOn(LibraryFeature.whiteboards) ?? true;

  @override
  void didUpdateWidget(WhiteboardPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAnchor != null &&
        widget.initialAnchor != oldWidget.initialAnchor) {
      _pendingFocus = widget.initialAnchor;
    }
  }

  @override
  void dispose() {
    _rememberTimer?.cancel();
    _saveTimer?.cancel();
    if (_unsaved != null) {
      widget.services.unsavedTracker?.unregister(_unsaved!);
    }
    if (_dirty && _text != null) {
      final text = _text!;
      final tracker = widget.services.unsavedTracker;
      if (tracker != null) {
        unawaited(tracker.hold(widget.path, () => text, _saveNow));
      } else {
        unawaited(_saveNow());
      }
    }
    widget.onMemento?.call(_currentMemento());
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

  Future<void> _saveNow() async {
    final text = _text;
    if (text == null) return;
    _saveTimer?.cancel();
    final previous = _saving;
    final next = () async {
      if (previous != null) {
        try {
          await previous;
        } on Object {
          // A failed earlier save does not hold this one.
        }
      }
      final save = widget.services.saveNote;
      if (save != null) {
        await save(widget.path, text, editSession: _session);
      } else if (widget.services.writeNote != null) {
        await widget.services.writeNote!(widget.path, text);
      } else {
        await Isolate.run(() async {
          await File(widget.path).writeAsString(text);
        });
      }
      if (_text == text) _dirty = false;
      if (_unsaved != null) widget.services.unsavedTracker?.noteChanged();
    }();
    _saving = next;
    await next;
  }

  void _edit(String next, {bool remember = true}) {
    if (_text == next) return;
    if (remember) {
      _undo.add(_text!);
      if (_undo.length > 100) _undo.removeAt(0);
      _redo.clear();
    }
    _text = next;
    _takeText(next);
    _dirty = true;
    if (_unsaved != null) widget.services.unsavedTracker?.noteChanged();
    setState(() {});
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(_saveNow());
    });
  }

  Future<void> _undoEdit() async {
    if (_undo.isEmpty) return;
    final previous = _undo.removeLast();
    _redo.add(_text!);
    _edit(previous, remember: false);
  }

  void _fit(Size viewport) {
    final doc = _document;
    if (doc == null) return;
    final nodes = doc.nodes.where((node) => !node.isGroup).toList();
    if (nodes.isEmpty) {
      _view = Offset.zero;
      _zoom = 1;
      return;
    }
    var left = double.infinity;
    var top = double.infinity;
    var right = -double.infinity;
    var bottom = -double.infinity;
    for (final node in nodes) {
      left = math.min(left, node.x);
      top = math.min(top, node.y);
      right = math.max(right, node.x + node.width);
      bottom = math.max(bottom, node.y + node.height);
    }
    const padding = 48.0;
    final width = math.max(1, right - left + padding * 2);
    final height = math.max(1, bottom - top + padding * 2);
    _zoom = math
        .min(viewport.width / width, viewport.height / height)
        .clamp(_minZoom, 1.0);
    _view = Offset(left - padding, top - padding);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startView = _view;
    _startZoom = _zoom;
    _startFocal = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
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

  Future<void> _openNode(WhiteboardNode node) async {
    if (!_isEditing) return;
    if (node.isText) {
      await _editText(node);
      return;
    }
    if (node.isFile) {
      final file = node.file ?? '';
      if (file.isEmpty) return;
      final anchor = node.subpath?.replaceFirst('#', '');
      widget.services.onOpenNote?.call(file, anchor);
    }
  }

  Future<void> _editText(WhiteboardNode node) async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => WhiteboardTextCardDialog(text: node.text ?? ''),
    );
    if (value == null || !mounted) return;
    try {
      _edit(setNodeFields(_text!, node.id, {'text': value}));
    } on WhiteboardEditException {
      // The card went or is repeated: nothing to change.
    }
  }

  Future<void> _addTextCard() async {
    final doc = _document;
    final index = _index;
    if (doc == null || index == null) return;
    final taken = {
      for (final node in doc.nodes) node.id,
      for (final edge in doc.edges) edge.id,
    };
    var n = 1;
    while (taken.contains('text-$n')) {
      n++;
    }
    final id = 'text-$n';
    final center = _view + const Offset(200, 140);
    try {
      final next = addNode(
        _text!,
        WhiteboardNode(
          id: id,
          type: 'text',
          text: '',
          x: center.dx.floorToDouble(),
          y: center.dy.floorToDouble(),
          width: 220,
          height: 110,
        ),
      );
      _edit(next);
      final node = _document?.node(id);
      if (node != null && mounted) await _editText(node);
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final features = widget.services.features?.value ?? const Features();
    if (!isWhiteboardFile(widget.libraryPath, features)) {
      return const SizedBox.shrink();
    }
    if (_unread != null) {
      return WhiteboardUnreadableView(unread: _unread!);
    }
    final doc = _document;
    if (doc == null) {
      return const Center(
        key: Key('whiteboard-loading'),
        child: CircularProgressIndicator(),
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
            _selected = id;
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
        final groups = [
          for (final node in visible)
            if (node.isGroup) node,
        ];
        final cards = [
          for (final node in visible)
            if (!node.isGroup) node,
        ];
        final detail = _zoom < 0.35
            ? WhiteboardCardDetail.patch
            : _zoom < 0.75
            ? WhiteboardCardDetail.title
            : WhiteboardCardDetail.full;
        return KeyedSubtree(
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
                    onOpen: () => _openNode(group),
                    root: widget.root,
                    services: widget.services,
                    selected: _selected == group.id,
                  ),
                  selected: _selected == group.id,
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
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: _onScaleStart,
                    onScaleUpdate: _onScaleUpdate,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final card in cards)
                          _placed(
                            card,
                            detail,
                            WhiteboardCardView(
                              node: card,
                              detail: _cardDetail(card, detail),
                              onOpen: () => unawaited(_openNode(card)),
                              root: widget.root,
                              services: widget.services,
                              preview: card.isFile && _isNote(card.file ?? '')
                                  ? _previewOf(card.file!)
                                  : null,
                              selected: _selected == card.id,
                            ),
                            selected: _selected == card.id,
                          ),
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
              if (_isEditing)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Center(
                    child: WhiteboardToolbar(
                      canUndo: _undo.isNotEmpty,
                      onAddText: () => unawaited(_addTextCard()),
                      onUndo: () => unawaited(_undoEdit()),
                      onZoomOut: () => _zoomBy(1 / 1.25),
                      onZoomIn: () => _zoomBy(1.25),
                      onFit: () {
                        final box = context.findRenderObject() as RenderBox?;
                        if (box == null) return;
                        setState(() => _fit(box.size));
                        _rememberSoon();
                      },
                    ),
                  ),
                ),
            ],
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
    final left = (node.x - _view.dx) * _zoom;
    final top = (node.y - _view.dy) * _zoom;
    final scaledWidth = node.width * _zoom;
    final scaledHeight = node.height * _zoom;
    final width = scaledWidth < 1 ? 1.0 : scaledWidth;
    final height = scaledHeight < 1 ? 1.0 : scaledHeight;
    return Positioned(
      key: ValueKey('placed-${node.id}'),
      left: left,
      top: top,
      width: width,
      height: height,
      child: detail == WhiteboardCardDetail.patch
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
              child: SizedBox(
                width: node.width,
                height: node.height,
                child: child,
              ),
            ),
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

final class _WhiteboardUnsaved implements UnsavedNote {
  new(this._pane);

  final _WhiteboardPaneState _pane;

  @override
  String get path => _pane.widget.path;

  @override
  bool get unsaved => _pane._dirty;

  @override
  String get text => _pane._text ?? '';

  @override
  Future<void> save() => _pane._saveNow();
}

bool _isNote(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.md') || lower.endsWith('.markdown');
}
