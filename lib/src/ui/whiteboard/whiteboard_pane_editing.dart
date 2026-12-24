part of 'whiteboard_pane.dart';

/// The editing gestures and keys of the whiteboard surface (#1610, #1611).
extension _WhiteboardEditing on _WhiteboardPaneState {
  bool get _touch => thumbDense(Theme.of(context));

  void _selectOnly(WhiteboardNode node, {bool toggle = false}) {
    _refresh(() {
      if (toggle) {
        if (!_selection.remove(node.id)) _selection.add(node.id);
      } else {
        _selection = {node.id};
      }
    });
  }

  void _startInlineEditor(WhiteboardNode node) {
    _refresh(() {
      _selection = {node.id};
      _editingId = node.id;
      _inlineRemember = true;
    });
  }

  void _inlineChanged(String id, String value) {
    final text = _session.text;
    if (text == null) return;
    try {
      _session.edit(
        setNodeFields(text, id, {'text': value}),
        remember: _inlineRemember,
      );
      _inlineRemember = false;
    } on WhiteboardEditException {
      // The card vanished mid-edit.
    }
  }

  void _undoEdit() {
    if (!_session.canUndo) return;
    final turnsNote = _turnUndoDepth == _session.undoDepth;
    _turnUndoDepth = turnsNote ? null : _turnUndoDepth;
    _session.undo();
    if (turnsNote && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('whiteboard-turn-undo-notice'),
          content: Text(AppStrings.whiteboardTurnUndoNotice),
        ),
      );
    }
  }

  void _redoEdit() {
    _turnUndoDepth = null;
    _session.redo();
  }

  void _endInlineEditing() {
    if (_editingId == null) return;
    _refresh(() => _editingId = null);
  }

  Future<void> _pasteAtView() async {
    if (!_isEditing) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final value = data?.text?.trim() ?? '';
    if (value.isEmpty || !mounted) return;
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null) return;
    final id = freshWhiteboardId(doc, 'text');
    final center = _view + const Offset(160, 120);
    try {
      _session.edit(
        addNode(
          text,
          WhiteboardNode(
            id: id,
            type: 'text',
            text: value,
            x: (center.dx / 32).floorToDouble() * 32,
            y: (center.dy / 32).floorToDouble() * 32,
            width: 240,
            height: 120,
          ),
        ),
      );
      _refresh(() => _selection = {id});
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  void _openFromList(WhiteboardNode node) {
    if (node.isText) {
      unawaited(_editTextDialog(node));
    } else {
      unawaited(_activateNode(node));
    }
  }

  Future<void> _onCardTap(WhiteboardNode node) async {
    if (!_isEditing) return;
    if (_editingId != null && _editingId != node.id) _endInlineEditing();
    if (_connectFrom != null) {
      await _finishConnect(node);
      return;
    }
    final toggle =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (_touch && !toggle && !_selection.contains(node.id)) {
      _selectOnly(node);
      return;
    }
    _selectOnly(node, toggle: toggle);
    if (!toggle) await _activateNode(node);
  }

  Future<void> _activateNode(WhiteboardNode node) async {
    if (node.isText) {
      await _editText(node);
    } else if (node.isLink) {
      final url = Uri.tryParse(node.url ?? '');
      if (url != null && url.hasScheme) await launchUrl(url);
    } else if (node.isFile) {
      final file = node.file ?? '';
      if (file.isEmpty) return;
      final anchor = node.subpath?.replaceFirst('#', '');
      widget.services.onOpenNote?.call(file, anchor);
    }
  }

  void _beginDrag(WhiteboardNode node) {
    if (!_isEditing) return;
    if (_touch && !_selection.contains(node.id)) return;
    if (!_selection.contains(node.id)) {
      _selection = {node.id};
    }
    final ids = <String>{..._selection};
    if (node.isGroup) {
      final doc = _session.document;
      if (doc != null) {
        for (final other in doc.nodes) {
          if (other.isGroup || other.id == node.id) continue;
          final cx = other.x + other.width / 2;
          final cy = other.y + other.height / 2;
          if (cx >= node.x &&
              cy >= node.y &&
              cx <= node.x + node.width &&
              cy <= node.y + node.height) {
            ids.add(other.id);
          }
        }
      }
    }
    _refresh(() {
      _dragIds = ids;
      _dragDelta = Offset.zero;
    });
  }

  void _updateDrag(Offset delta) {
    if (_dragIds.isEmpty) return;
    _refresh(() => _dragDelta += delta / _viewportZoom);
  }

  void _endDrag() {
    if (_dragIds.isEmpty) return;
    final doc = _session.document;
    final text = _session.text;
    if (doc != null && text != null && _dragDelta != Offset.zero) {
      final free = HardwareKeyboard.instance.isAltPressed;
      final positions = <String, Offset>{};
      for (final id in _dragIds) {
        final node = doc.node(id);
        if (node == null) continue;
        var x = node.x + _dragDelta.dx;
        var y = node.y + _dragDelta.dy;
        if (!free) {
          x = (x / 32).roundToDouble() * 32;
          y = (y / 32).roundToDouble() * 32;
        }
        positions[id] = Offset(x, y);
      }
      _session.edit(moveWhiteboardNodes(text, positions));
    }
    _refresh(() {
      _dragIds = {};
      _dragDelta = Offset.zero;
    });
  }

  void _beginResize(WhiteboardNode node, WhiteboardCorner corner) {
    _refresh(() {
      _selection = {node.id};
      _resizeId = node.id;
      _resizeCorner = corner;
      _resizeDelta = Offset.zero;
    });
  }

  void _updateResize(Offset delta) {
    if (_resizeId == null) return;
    _refresh(() => _resizeDelta += delta / _viewportZoom);
  }

  void _endResize() {
    final id = _resizeId;
    final corner = _resizeCorner;
    final text = _session.text;
    if (id != null &&
        corner != null &&
        text != null &&
        _resizeDelta != Offset.zero) {
      final free = HardwareKeyboard.instance.isAltPressed;
      var delta = _resizeDelta;
      if (!free) {
        final doc = _session.document;
        final node = doc?.node(id);
        if (node != null) {
          final nextX = (node.x + delta.dx).roundToDouble() / 32;
          final nextY = (node.y + delta.dy).roundToDouble() / 32;
          final nextW = (node.width + delta.dx).roundToDouble() / 32;
          final nextH = (node.height + delta.dy).roundToDouble() / 32;
          final x = nextX.roundToDouble() * 32;
          final y = nextY.roundToDouble() * 32;
          final w = nextW.roundToDouble() * 32;
          final h = nextH.roundToDouble() * 32;
          delta = switch (corner) {
            WhiteboardCorner.topLeft => Offset(x - node.x, y - node.y),
            WhiteboardCorner.topRight => Offset(w - node.width, y - node.y),
            WhiteboardCorner.bottomLeft => Offset(x - node.x, h - node.height),
            WhiteboardCorner.bottomRight => Offset(
              w - node.width,
              h - node.height,
            ),
          };
        }
      }
      _session.edit(resizeWhiteboardNode(text, id, corner, delta));
    }
    _refresh(() {
      _resizeId = null;
      _resizeCorner = null;
      _resizeDelta = Offset.zero;
    });
  }

  void _deleteSelected() {
    if (_selection.isEmpty) return;
    final text = _session.text;
    if (text == null) return;
    final next = deleteWhiteboardNodes(text, _selection);
    if (next != text) _session.edit(next);
    _refresh(() => _selection = {});
  }

  Future<void> _finishConnect(WhiteboardNode node) async {
    final from = _connectFrom;
    if (from == null) return;
    if (from == node.id) {
      _refresh(() => _connectFrom = null);
      return;
    }
    final text = _session.text;
    if (text != null) {
      final next = connectWhiteboardCards(text, from, node.id);
      if (next != text) _session.edit(next);
    }
    _refresh(() {
      _connectFrom = null;
      _selection = {from, node.id};
    });
  }

  void _toggleConnect() {
    if (_connectFrom != null) {
      _refresh(() => _connectFrom = null);
      return;
    }
    if (_selection.isEmpty) return;
    _refresh(() => _connectFrom = _selection.first);
  }

  void _connectFromList(WhiteboardNode node) {
    if (_connectFrom == null) {
      _refresh(() => _connectFrom = node.id);
    } else {
      unawaited(_finishConnect(node));
    }
  }

  Future<void> _addNoteCard() async {
    final doc = _session.document;
    final path = await showWhiteboardNotePicker(
      context,
      findNotes: widget.services.findNotes,
      present: {
        for (final node in doc?.nodes ?? const <WhiteboardNode>[])
          if (node.isFile && node.file != null) node.file!,
      },
    );
    if (path == null || !mounted) return;
    final text = _session.text;
    if (doc == null || text == null) return;
    final id = freshWhiteboardId(doc, 'note');
    final center = _view + const Offset(180, 120);
    try {
      final next = addNode(
        text,
        WhiteboardNode(
          id: id,
          type: 'file',
          file: path,
          x: center.dx.floorToDouble(),
          y: center.dy.floorToDouble(),
          width: 260,
          height: 140,
        ),
      );
      _session.edit(next);
      _refresh(() => _selection = {id});
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  Future<void> _addLinkCard() async {
    final url = await showDialog<String>(
      context: context,
      builder: (context) => const _WhiteboardLinkDialog(),
    );
    if (url == null || url.trim().isEmpty || !mounted) return;
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null) return;
    final id = freshWhiteboardId(doc, 'link');
    final center = _view + const Offset(180, 120);
    try {
      _session.edit(
        addNode(
          text,
          WhiteboardNode(
            id: id,
            type: 'link',
            url: url.trim(),
            x: (center.dx / 32).roundToDouble() * 32,
            y: (center.dy / 32).roundToDouble() * 32,
            width: 260,
            height: 100,
          ),
        ),
      );
      _refresh(() => _selection = {id});
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  void _addGroupCard() {
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null) return;
    final id = freshWhiteboardId(doc, 'group');
    final selected = [
      for (final node in doc.nodes)
        if (_selection.contains(node.id) && !node.isGroup) node,
    ];
    double x;
    double y;
    double width;
    double height;
    if (selected.isNotEmpty) {
      var left = double.infinity;
      var top = double.infinity;
      var right = -double.infinity;
      var bottom = -double.infinity;
      for (final node in selected) {
        left = math.min(left, node.x);
        top = math.min(top, node.y);
        right = math.max(right, node.x + node.width);
        bottom = math.max(bottom, node.y + node.height);
      }
      x = left - 32;
      y = top - 32;
      width = right - left + 64;
      height = bottom - top + 64;
    } else {
      x = (_view.dx + 80).floorToDouble();
      y = (_view.dy + 80).floorToDouble();
      width = 360;
      height = 240;
    }
    try {
      _session.edit(
        addNode(
          text,
          WhiteboardNode(
            id: id,
            type: 'group',
            label: '',
            x: (x / 32).floorToDouble() * 32,
            y: (y / 32).floorToDouble() * 32,
            width: (width / 32).ceilToDouble() * 32,
            height: (height / 32).ceilToDouble() * 32,
          ),
        ),
      );
      _refresh(() => _selection = {id});
    } on WhiteboardEditException {
      // Nothing added.
    }
  }

  Future<void> _lookForCard(WhiteboardNode node) async {
    final path = await showWhiteboardNotePicker(
      context,
      findNotes: widget.services.findNotes,
    );
    if (path == null || !mounted) return;
    final text = _session.text;
    if (text == null) return;
    try {
      _session.edit(setNodeFields(text, node.id, {'file': path}));
    } on WhiteboardEditException {
      // The card vanished.
    }
  }

  Widget _connectPrompt() => Positioned(
    left: 12,
    right: 12,
    bottom: 76,
    child: Center(
      child: Material(
        key: const Key('whiteboard-connect-prompt'),
        elevation: 3,
        shape: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(AppStrings.whiteboardConnectPrompt),
        ),
      ),
    ),
  );

  Future<void> _turnIntoNote() async {
    if (_selection.length != 1) return;
    final id = _selection.single;
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null) return;
    final node = doc.node(id);
    if (node == null || !node.isText) return;
    final create = widget.services.createMissingNote;
    final save = widget.services.saveNote;
    final write = widget.services.writeNote;
    if (create == null || (save == null && write == null)) return;
    final title = (node.text ?? '').split('\n').first.trim();
    final base = sanitizeName(title.isEmpty ? 'Card' : title, fallback: 'Card');
    final folder = widget.libraryPath.contains('/')
        ? widget.libraryPath.substring(0, widget.libraryPath.lastIndexOf('/'))
        : '';
    final path = await create(folder.isEmpty ? '$base.md' : '$folder/$base.md');
    if (!mounted) return;
    final abs = widget.root == null ? path : p.join(widget.root!, path);
    if (save != null) {
      await save(
        abs,
        node.text ?? '',
        editSession: NoteSavePipeline.freshEditSession(),
      );
    } else if (write != null) {
      await write(abs, node.text ?? '');
    }
    try {
      _session.edit(
        setNodeFields(_session.text!, id, {
          'file': path,
          'type': 'file',
          'text': null,
        }),
      );
      _turnUndoDepth = _session.undoDepth;
    } on WhiteboardEditException {
      // Leave the card as it is.
    }
  }

  void _toggleList() => _refresh(() => _listMode = !_listMode);

  void _moveSelection(double dx, double dy) {
    final doc = _session.document;
    final text = _session.text;
    if (doc == null || text == null || _selection.isEmpty) return;
    final positions = <String, Offset>{};
    for (final id in _selection) {
      final node = doc.node(id);
      if (node == null) continue;
      positions[id] = Offset(node.x + dx, node.y + dy);
    }
    _session.edit(moveWhiteboardNodes(text, positions));
  }

  void _cycleSelection({required bool forward}) {
    final doc = _session.document;
    if (doc == null) return;
    final cards =
        [
          for (final node in doc.nodes)
            if (!node.isGroup) node,
        ]..sort((a, b) {
          final byY = a.y.compareTo(b.y);
          return byY != 0 ? byY : a.x.compareTo(b.x);
        });
    if (cards.isEmpty) return;
    final current = _selection.isEmpty
        ? -1
        : cards.indexWhere((n) => n.id == _selection.last);
    final next = forward
        ? (current + 1) % cards.length
        : (current - 1 + cards.length) % cards.length;
    _refresh(() => _selection = {cards[next].id});
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final ctrl =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    if (ctrl && key == LogicalKeyboardKey.keyZ) {
      if (shift) {
        _redoEdit();
      } else {
        _undoEdit();
      }
      return KeyEventResult.handled;
    }
    if (ctrl && key == LogicalKeyboardKey.keyY) {
      _redoEdit();
      return KeyEventResult.handled;
    }
    if (ctrl && key == LogicalKeyboardKey.keyV && _editingId == null) {
      unawaited(_pasteAtView());
      return KeyEventResult.handled;
    }
    if (ctrl && key == LogicalKeyboardKey.keyA) {
      final doc = _session.document;
      if (doc != null) {
        _refresh(() {
          _selection = {
            for (final card in doc.nodes)
              if (!card.isGroup) card.id,
          };
        });
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.backspace) {
      _deleteSelected();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_editingId != null) {
        _endInlineEditing();
        return KeyEventResult.handled;
      }
      _refresh(() {
        _connectFrom = null;
        _selection = {};
      });
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      _cycleSelection(forward: !shift);
      return KeyEventResult.handled;
    }
    final step = shift ? 1.0 : 10.0;
    final delta = switch (key) {
      LogicalKeyboardKey.arrowLeft => Offset(-step, 0),
      LogicalKeyboardKey.arrowRight => Offset(step, 0),
      LogicalKeyboardKey.arrowUp => Offset(0, -step),
      LogicalKeyboardKey.arrowDown => Offset(0, step),
      _ => null,
    };
    if (delta != null && _selection.isNotEmpty) {
      _moveSelection(delta.dx, delta.dy);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// The displayed place and size of [node], with a drag or resize gesture
  /// in flight applied.
  ({double x, double y, double width, double height}) _previewGeometry(
    WhiteboardNode node,
  ) {
    var x = node.x;
    var y = node.y;
    var width = node.width;
    var height = node.height;
    if (_dragIds.contains(node.id)) {
      x += _dragDelta.dx;
      y += _dragDelta.dy;
    }
    if (_resizeId == node.id && _resizeCorner != null) {
      final dx = _resizeDelta.dx;
      final dy = _resizeDelta.dy;
      switch (_resizeCorner!) {
        case WhiteboardCorner.topLeft:
          final cx = dx < width - 40 ? dx : width - 40;
          final cy = dy < height - 40 ? dy : height - 40;
          x += cx;
          y += cy;
          width -= cx;
          height -= cy;
        case WhiteboardCorner.topRight:
          final cy = dy < height - 40 ? dy : height - 40;
          width += dx.clamp(40 - width, double.infinity);
          y += cy;
          height -= cy;
        case WhiteboardCorner.bottomLeft:
          final cx = dx < width - 40 ? dx : width - 40;
          x += cx;
          width -= cx;
          height += dy.clamp(40 - height, double.infinity);
        case WhiteboardCorner.bottomRight:
          width += dx.clamp(40 - width, double.infinity);
          height += dy.clamp(40 - height, double.infinity);
      }
    }
    return (x: x, y: y, width: width, height: height);
  }
}
