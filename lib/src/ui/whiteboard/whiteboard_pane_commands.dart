part of 'whiteboard_pane.dart';

extension _WhiteboardEditingZoom on _WhiteboardPaneState {
  double get _viewportZoom => _zoom;
}

extension _WhiteboardEditingChrome on _WhiteboardPaneState {
  WhiteboardNode? _cardAt(Offset local) {
    if (!_isEditing) return null;
    final world = _view + local / _zoom;
    final doc = _session.document;
    if (doc == null) return null;
    WhiteboardNode? group;
    // The last node is the one on top.
    for (final node in doc.nodes.reversed) {
      if (world.dx < node.x ||
          world.dy < node.y ||
          world.dx > node.x + node.width ||
          world.dy > node.y + node.height) {
        continue;
      }
      if (node.isGroup) {
        group ??= node;
      } else {
        return node;
      }
    }
    return group;
  }

  String? _connectSideAt(Offset local) {
    if (!_isEditing || _selection.length != 1) return null;
    if (_editingId != null) return null;
    final doc = _session.document;
    if (doc == null) return null;
    final node = doc.node(_selection.single);
    if (node == null) return null;
    final geo = _previewGeometry(node);
    final left = (geo.x - _view.dx) * _zoom;
    final top = (geo.y - _view.dy) * _zoom;
    final right = left + geo.width * _zoom;
    final bottom = top + geo.height * _zoom;
    if (right - left < 24 || bottom - top < 24) return null;
    final reach = _touch ? 22.0 : 14.0;
    final points = <String, Offset>{
      'top': Offset((left + right) / 2, top),
      'right': Offset(right, (top + bottom) / 2),
      'bottom': Offset((left + right) / 2, bottom),
      'left': Offset(left, (top + bottom) / 2),
    };
    for (final entry in points.entries) {
      if ((local - entry.value).distance <= reach) return entry.key;
    }
    return null;
  }

  ({WhiteboardNode node, WhiteboardCorner corner})? _handleAt(Offset local) {
    if (!_isEditing || _selection.length != 1) return null;
    final doc = _session.document;
    if (doc == null) return null;
    final node = doc.node(_selection.single);
    if (node == null) return null;
    final geo = _previewGeometry(node);
    final left = (geo.x - _view.dx) * _zoom;
    final top = (geo.y - _view.dy) * _zoom;
    final right = left + geo.width * _zoom;
    final bottom = top + geo.height * _zoom;
    if (right - left < 24 || bottom - top < 24) return null;
    final reach = _touch ? 22.0 : 14.0;
    final corners = <WhiteboardCorner, Offset>{
      WhiteboardCorner.topLeft: Offset(left, top),
      WhiteboardCorner.topRight: Offset(right, top),
      WhiteboardCorner.bottomLeft: Offset(left, bottom),
      WhiteboardCorner.bottomRight: Offset(right, bottom),
    };
    for (final entry in corners.entries) {
      if ((local - entry.value).distance <= reach) {
        return (node: node, corner: entry.key);
      }
    }
    return null;
  }

  void _onSurfacePointerDown(PointerDownEvent event) {
    _pointerCount++;
    if (_pointerCount > 1) {
      _cancelDrag();
      return;
    }
    if (!_isEditing) return;
    if (_connectSideAt(event.localPosition) != null) {
      final node = _session.document?.node(_selection.single);
      if (node != null) {
        _refresh(() => _connectFrom = node.id);
        _connectPointer = event.pointer;
        return;
      }
    }
    final handle = _handleAt(event.localPosition);
    if (handle != null) {
      _beginResize(handle.node, handle.corner);
      _resizePointer = event.pointer;
      return;
    }
    final card = _cardAt(event.localPosition);
    if (card != null) {
      if (_editingId == card.id) return;
      if (!_touch || _selection.contains(card.id)) {
        _dragCandidate = card;
        _dragPointer = event.pointer;
        _dragStart = event.localPosition;
      }
      _pendingBackgroundTap = false;
      return;
    }
    // Empty ground: two quick taps add a text card when neither moves.
    _pendingBackgroundTap = false;
    if (_editingId != null) return;
    final lastTime = _lastBackgroundDown;
    final lastPoint = _lastBackgroundPoint;
    _lastBackgroundDown = event.timeStamp;
    _lastBackgroundPoint = event.localPosition;
    _dragPointer = event.pointer;
    _dragStart = event.localPosition;
    if (lastTime != null &&
        event.timeStamp - lastTime <= const Duration(milliseconds: 350) &&
        (event.localPosition - lastPoint).distance <= 24) {
      _pendingBackgroundTap = true;
    }
  }

  void _onSurfacePointerMove(PointerMoveEvent event) {
    if (_connectPointer == event.pointer) return;
    if (_resizePointer == event.pointer) {
      _updateResize(event.delta);
      return;
    }
    if (_dragPointer != event.pointer) return;
    final candidate = _dragCandidate;
    if (candidate == null) {
      if ((event.localPosition - _dragStart).distance > 6) {
        _pendingBackgroundTap = false;
      }
      return;
    }
    if (_dragIds.isEmpty) {
      if ((event.localPosition - _dragStart).distance < 6) return;
      _beginDrag(candidate);
    }
    if (_dragIds.isNotEmpty) _updateDrag(event.delta);
  }

  void _onSurfacePointerUp(PointerUpEvent event) {
    _pointerCount = _pointerCount > 0 ? _pointerCount - 1 : 0;
    _finishPointer(event.pointer, event.localPosition);
  }

  void _onSurfacePointerCancel(PointerCancelEvent event) {
    _pointerCount = _pointerCount > 0 ? _pointerCount - 1 : 0;
    _finishPointer(event.pointer, event.localPosition);
  }

  void _finishPointer(int pointer, Offset local) {
    if (_connectPointer == pointer) {
      _connectPointer = null;
      final source = _connectFrom;
      final target = _cardAt(local);
      if (source != null && target != null && target.id != source) {
        unawaited(_finishConnect(target));
      } else {
        _refresh(() => _connectFrom = null);
      }
    }
    if (_resizePointer == pointer) {
      _resizePointer = null;
      _endResize();
    }
    if (_dragPointer == pointer) {
      final candidate = _dragCandidate;
      _dragPointer = null;
      _dragCandidate = null;
      if (candidate == null) {
        final doubleTap = _pendingBackgroundTap;
        _pendingBackgroundTap = false;
        if (doubleTap && (local - _dragStart).distance <= 24) {
          _suppressClear = true;
          final world = _view + local / _zoom;
          final center = world - const Offset(110, 55);
          unawaited(_addTextCard(at: center));
        }
      } else if (_dragIds.isNotEmpty) {
        _endDrag();
      }
    }
  }

  void _cancelDrag() {
    _dragPointer = null;
    _dragCandidate = null;
    _resizePointer = null;
    _connectPointer = null;
    _pendingBackgroundTap = false;
    if (_dragIds.isNotEmpty || _resizeId != null) {
      _refresh(() {
        _dragIds = {};
        _dragDelta = Offset.zero;
        _resizeId = null;
        _resizeCorner = null;
        _resizeDelta = Offset.zero;
      });
    }
  }

  void _clearSelection() {
    if (_suppressClear) {
      _suppressClear = false;
      return;
    }
    if (_selection.isEmpty && _connectFrom == null && _editingId == null) {
      return;
    }
    _refresh(() {
      _selection = {};
      _connectFrom = null;
      _editingId = null;
    });
  }

  Future<void> _editTextDialog(WhiteboardNode node) async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => WhiteboardTextCardDialog(text: node.text ?? ''),
    );
    if (value == null || !mounted) return;
    try {
      _session.edit(setNodeFields(_session.text!, node.id, {'text': value}));
    } on WhiteboardEditException {
      // The card went or is repeated: nothing to change.
    }
  }

  Future<void> _addTextCard({Offset? at}) async {
    final doc = _session.document;
    final index = _index;
    if (doc == null || index == null) return;
    final id = freshWhiteboardId(doc, 'text');
    final center = at ?? _view + const Offset(200, 140);
    try {
      final next = addNode(
        _session.text!,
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
      _session.edit(next);
      final node = _session.document?.node(id);
      if (node != null && mounted) await _editText(node);
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  void _deleteNode(WhiteboardNode node) {
    final text = _session.text;
    if (text == null) return;
    _session.edit(deleteWhiteboardNodes(text, {node.id}));
    _refresh(() => _selection.remove(node.id));
  }

  void _acceptDropped(List<String> paths) {
    if (!_isEditing) return;
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null) return;
    final files = [
      for (final path in paths)
        if (path.trim().isNotEmpty) path.trim(),
    ];
    if (files.isEmpty) return;
    var next = text;
    var n = 0;
    for (final path in files) {
      final id = freshWhiteboardId(WhiteboardDocument.parse(next), 'file');
      final center = _view + Offset(160 + (n % 2) * 48, 120 + n * 164);
      try {
        next = addNode(
          next,
          WhiteboardNode(
            id: id,
            type: 'file',
            file: path,
            x: ((center.dx - 130) / 32).floorToDouble() * 32,
            y: ((center.dy - 70) / 32).floorToDouble() * 32,
            width: 260,
            height: 140,
          ),
        );
        n++;
      } on WhiteboardEditException {
        // Nothing added for that path.
      }
    }
    if (next != text) _session.edit(next);
  }

  void _setSelectedColor(String? color) {
    final text = _session.text;
    final doc = _session.document;
    if (text == null || doc == null || _selection.isEmpty) return;
    var next = text;
    for (final id in _selection) {
      if (doc.node(id) == null) continue;
      try {
        next = setNodeFields(next, id, {'color': color});
      } on WhiteboardEditException {
        // The card vanished.
      }
    }
    if (next != text) _session.edit(next);
  }

  void _orderSelected({required bool front}) {
    if (_selection.length != 1) return;
    final text = _session.text;
    if (text == null) return;
    final next = orderWhiteboardNode(text, _selection.single, front: front);
    if (next != text) _session.edit(next);
  }

  Future<void> _moveToGroupPrompt(WhiteboardNode node) async {
    final doc = _session.document;
    if (doc == null) return;
    final groups = [
      for (final candidate in doc.nodes)
        if (candidate.isGroup) candidate,
    ];
    final picked = await showDialog<String?>(
      context: context,
      builder: (context) => SimpleDialog(
        key: const Key('whiteboard-move-dialog'),
        title: Text(AppStrings.actionMove),
        children: [
          for (final group in groups)
            SimpleDialogOption(
              key: Key('whiteboard-move-group-${group.id}'),
              onPressed: () => Navigator.pop(context, group.id),
              child: Text(group.label ?? group.id),
            ),
          SimpleDialogOption(
            key: const Key('whiteboard-move-outside'),
            onPressed: () => Navigator.pop(context, ''),
            child: Text(AppStrings.shelfAll),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    final docNow = _session.document;
    final text = _session.text;
    if (docNow == null || text == null) return;
    final card = docNow.node(node.id);
    if (card == null) return;
    Offset target;
    if (picked.isEmpty) {
      target = Offset(card.x, card.y);
      final parent = _groupOf(docNow, card);
      if (parent != null) {
        target = Offset(parent.x + parent.width + 48, parent.y + 48);
      }
    } else {
      final group = docNow.node(picked);
      if (group == null) return;
      target = Offset(
        group.x + (group.width - card.width) / 2,
        group.y + (group.height - card.height) / 2,
      );
      target = Offset(
        (target.dx / 32).roundToDouble() * 32,
        (target.dy / 32).roundToDouble() * 32,
      );
    }
    _session.edit(moveWhiteboardNodes(text, {card.id: target}));
  }

  WhiteboardNode? _groupOf(WhiteboardDocument doc, WhiteboardNode node) {
    final cx = node.x + node.width / 2;
    final cy = node.y + node.height / 2;
    WhiteboardNode? best;
    var area = double.infinity;
    for (final candidate in doc.nodes) {
      if (!candidate.isGroup || candidate.id == node.id) continue;
      if (cx < candidate.x ||
          cy < candidate.y ||
          cx > candidate.x + candidate.width ||
          cy > candidate.y + candidate.height) {
        continue;
      }
      final size = candidate.width * candidate.height;
      if (size < area) {
        area = size;
        best = candidate;
      }
    }
    return best;
  }

  Widget _buildToolbar() {
    final doc = _session.document;
    final single = _selection.length == 1 && doc != null
        ? doc.node(_selection.single)
        : null;
    final selectedCard = _selection.isNotEmpty;
    return WhiteboardToolbar(
      canUndo: _session.canUndo,
      canRedo: _session.canRedo,
      onAddText: () => unawaited(_addTextCard()),
      onAddNote: () => unawaited(_addNoteCard()),
      onAddLink: () => unawaited(_addLinkCard()),
      onAddGroup: _addGroupCard,
      onEdit: single != null && single.isText
          ? () => unawaited(_editText(single))
          : null,
      onColor: selectedCard ? _setSelectedColor : null,
      onUndo: _undoEdit,
      onRedo: _redoEdit,
      onDelete: selectedCard ? _deleteSelected : null,
      onConnect: selectedCard ? _toggleConnect : null,
      connecting: _connectFrom != null,
      listMode: _listMode,
      onToggleList: _toggleList,
      onBringFront: single != null ? () => _orderSelected(front: true) : null,
      onSendBack: single != null ? () => _orderSelected(front: false) : null,
      onTurnIntoNote: single != null && single.isText && _isEditing
          ? () => unawaited(_turnIntoNote())
          : null,
      onZoomOut: () => _zoomBy(1 / 1.25),
      onZoomIn: () => _zoomBy(1.25),
      onFit: () {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        _refresh(() => _fit(box.size));
        _rememberSoon();
      },
    );
  }

  List<Widget> _resizeHandles(ThemeData theme) {
    if (!_isEditing || _selection.length != 1) return const [];
    final doc = _session.document;
    if (doc == null) return const [];
    final node = doc.node(_selection.single);
    if (node == null) return const [];
    final geo = _previewGeometry(node);
    final left = (geo.x - _view.dx) * _zoom;
    final top = (geo.y - _view.dy) * _zoom;
    final width = geo.width * _zoom;
    final height = geo.height * _zoom;
    if (width < 24 || height < 24) return const [];
    final side = _touch ? 28.0 : 18.0;
    final half = side / 2;
    final corners = <WhiteboardCorner, Offset>{
      WhiteboardCorner.topLeft: Offset(left, top),
      WhiteboardCorner.topRight: Offset(left + width, top),
      WhiteboardCorner.bottomLeft: Offset(left, top + height),
      WhiteboardCorner.bottomRight: Offset(left + width, top + height),
    };
    final sides = <String, Offset>{
      'top': Offset(left + width / 2, top),
      'right': Offset(left + width, top + height / 2),
      'bottom': Offset(left + width / 2, top + height),
      'left': Offset(left, top + height / 2),
    };
    return [
      for (final entry in sides.entries)
        Positioned(
          key: ValueKey('whiteboard-connect-handle-${entry.key}'),
          left: entry.value.dx - half,
          top: entry.value.dy - half,
          width: side,
          height: side,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: Container(
                width: _touch ? 14 : 9,
                height: _touch ? 14 : 9,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      for (final entry in corners.entries)
        Positioned(
          key: ValueKey('whiteboard-handle-${entry.key.name}'),
          left: entry.value.dx - half,
          top: entry.value.dy - half,
          width: side,
          height: side,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: Container(
                width: _touch ? 14 : 10,
                height: _touch ? 14 : 10,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
    ];
  }
}

final class _WhiteboardLinkDialog extends StatefulWidget {
  const new();

  @override
  State<_WhiteboardLinkDialog> createState() => _WhiteboardLinkDialogState();
}

final class _WhiteboardLinkDialogState extends State<_WhiteboardLinkDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('whiteboard-link-dialog'),
      title: Text(AppStrings.menuAddLink),
      content: TextField(
        key: const Key('whiteboard-link-url'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(hintText: 'https://'),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('whiteboard-link-add'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(AppStrings.actionOk),
        ),
      ],
    );
  }
}
