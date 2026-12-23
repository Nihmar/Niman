/// The read view's selection as the selection area above it sees it: where it
/// is on screen, for a right click to know that it is on it, its words, for
/// copying them, and what *Select all* takes.
///
/// Flutter keeps the selection under a right click that lands in its
/// `selectionRects`, and drops it under any other. A container of
/// selectables collects those of its children from the one the selection
/// starts in up to the one it ends in: dragged from the end, over more than
/// one block, it starts below where it ends, and the container has none. So
/// they are read here from the texts themselves, whose own are right however
/// the selection was made.
///
/// The scroll view's container is spoken for by [_SelectedArea], not put in
/// another container: one more would take the text in a frame later, and a
/// press before that would find a page with none.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/drawn_selection.dart';
import 'package:niman/src/markdown/render/read_selection_scope.dart';
import 'package:niman/src/markdown/render/selectable_proxy.dart';

/// Tells the selection area above it where the selection in [child] is, and
/// what it says.
final class ReadSelectedArea extends StatefulWidget {
  /// Reports the selection of [scope], shown in [child].
  const new({required this.scope, required this.child, super.key});

  /// The selection.
  final ReadSelectionScope scope;

  /// The blocks.
  final Widget child;

  @override
  State<ReadSelectedArea> createState() => _ReadSelectedAreaState();
}

final class _ReadSelectedAreaState extends State<ReadSelectedArea> {
  _SelectedAreaRegistrar? _registrar;

  @override
  void initState() {
    super.initState();
    widget.scope.letGo = _letGo;
  }

  @override
  void didUpdateWidget(ReadSelectedArea old) {
    super.didUpdateWidget(old);
    if (old.scope == widget.scope) return;
    if (old.scope.letGo == _letGo) old.scope.letGo = null;
    widget.scope.letGo = _letGo;
  }

  @override
  void dispose() {
    if (widget.scope.letGo == _letGo) widget.scope.letGo = null;
    super.dispose();
  }

  /// The region itself lets go: it remembers where the edges were, and would
  /// put them there again once another text is on the page.
  void _letGo() => _afterFrame(() {
    if (!mounted) return;
    context.findAncestorStateOfType<SelectableRegionState>()
      ?..hideToolbar()
      ..clearSelection();
  });

  @override
  Widget build(BuildContext context) {
    final area = SelectionContainer.maybeOf(context);
    if (area == null) return widget.child;
    var registrar = _registrar;
    if (registrar == null ||
        registrar.area != area ||
        registrar.scope != widget.scope) {
      registrar = _registrar = _SelectedAreaRegistrar(area, widget.scope);
    }
    return SelectionRegistrarScope(registrar: registrar, child: widget.child);
  }
}

/// Runs [then] once the containers have taken in the texts of this frame:
/// they do after it, or in a microtask when it is after it already.
void _afterFrame(VoidCallback then) {
  final scheduler = SchedulerBinding.instance;
  if (scheduler.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
    scheduleMicrotask(then);
  } else {
    scheduler.addPostFrameCallback((_) => scheduleMicrotask(then));
  }
}

/// Registers the scroll view's container with [area], spoken for by a
/// [_SelectedArea].
final class _SelectedAreaRegistrar implements SelectionRegistrar {
  new(this.area, this.scope);

  final SelectionRegistrar area;
  final ReadSelectionScope scope;

  final Map<Selectable, _SelectedArea> _spokenFor = {};

  @override
  void add(Selectable selectable) {
    final spoken = _spokenFor[selectable] = _SelectedArea(selectable, scope);
    scope.host = spoken;
    area.add(spoken);
  }

  @override
  void remove(Selectable selectable) {
    final spoken = _spokenFor.remove(selectable);
    if (spoken == null) return;
    if (scope.host == spoken) scope.host = null;
    area.remove(spoken);
  }
}

/// The scroll view's container, but for the boxes and the words of its
/// selection, and for what selecting all of it is.
final class _SelectedArea extends SelectableProxy implements ReadSelectionHost {
  new(super.inner, this._scope);

  final ReadSelectionScope _scope;

  SelectionGeometry? _of;
  SelectionGeometry? _value;

  @override
  SelectionGeometry get value {
    final geometry = inner.value;
    final known = _value;
    if (known != null && identical(_of, geometry)) return known;
    _of = geometry;
    return _value = _withBoxes(geometry);
  }

  @override
  bool get hasSelection => inner.value.status == SelectionStatus.uncollapsed;

  SelectionGeometry _withBoxes(SelectionGeometry geometry) {
    if (geometry.status != SelectionStatus.uncollapsed) return geometry;
    final rects = _textRects([inner]).toList();
    return geometry.copyWith(selectionRects: [...rects, ?_between(rects)]);
  }

  @override
  SelectedContent? getSelectedContent() => _scope.content;

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) {
    _scope.changed();
    switch (event.type) {
      case SelectionEventType.startEdgeUpdate:
        return _moving(event, end: false);
      case SelectionEventType.endEdgeUpdate:
        return _moving(event, end: true);
      case SelectionEventType.granularlyExtendSelection:
        final extend = event as GranularlyExtendSelectionEvent;
        return _moving(event, end: extend.isEnd);
      case SelectionEventType.directionallyExtendSelection:
        final extend = event as DirectionallyExtendSelectionEvent;
        return _moving(event, end: extend.isEnd);
      case SelectionEventType.selectWord:
      case SelectionEventType.selectParagraph:
        final result = super.dispatchSelectionEvent(event);
        _scope.readEdges();
        return result;
      case SelectionEventType.clear:
        _scope.clear(visible: _visible);
        return super.dispatchSelectionEvent(event);
      case SelectionEventType.selectAll:
        _scope.selectAll();
        return _tellAgain();
    }
  }

  SelectionResult _moving(SelectionEvent event, {required bool end}) {
    _scope.moving = end;
    try {
      return super.dispatchSelectionEvent(event);
    } finally {
      _scope
        ..moving = null
        ..settle();
    }
  }

  /// Has every block built show what the scope's edges say of it, and the
  /// container know which ones they are in.
  ///
  /// The blocks go by the edges, not by the point, which is one the scroll
  /// view has no reason to scroll for.
  SelectionResult _tellAgain() {
    final at = MatrixUtils.transformPoint(
      getTransformTo(null),
      size.center(Offset.zero),
    );
    super.dispatchSelectionEvent(
      SelectionEdgeUpdateEvent.forStart(globalPosition: at),
    );
    return super.dispatchSelectionEvent(
      SelectionEdgeUpdateEvent.forEnd(globalPosition: at),
    );
  }

  /// Whether any of what is selected is in sight, a caret too.
  bool get _visible {
    final page = Offset.zero & size;
    final geometry = value;
    final caret = geometry.startSelectionPoint?.localPosition;
    return geometry.status == SelectionStatus.collapsed
        ? caret != null && page.inflate(1).contains(caret)
        : _textRects([inner]).any(page.overlaps);
  }

  bool _scheduled = false;

  @override
  void blocksChanged() {
    if (_scheduled || _scope.start == null) return;
    _scheduled = true;
    _afterFrame(() {
      _scheduled = false;
      if (_scope.host == this && !_scope.shown) _tellAgain();
    });
  }

  /// The boxes of the text selected in [selectables], in the container's
  /// coordinates.
  Iterable<Rect> _textRects(List<Selectable> selectables) sync* {
    for (final selectable in selectables) {
      if (selectablesIn(selectable) case final inner?) {
        yield* _textRects(inner);
        continue;
      }
      final rects = selectable.value.selectionRects;
      if (rects.isEmpty) continue;
      final transform = _transformOf(selectable);
      for (final rect in rects) {
        final box = MatrixUtils.transformRect(transform, rect);
        if (box.isFinite && !box.isEmpty) yield box;
      }
    }
  }

  /// From the first line of [rects] to the last: the room between two lines
  /// or two blocks selected, and beside a short one, is the selection's too.
  /// Null when there is none.
  Rect? _between(List<Rect> rects) {
    if (rects.isEmpty) return null;
    final first = rects.reduce((a, b) => b.top < a.top ? b : a);
    final last = rects.reduce((a, b) => b.bottom > a.bottom ? b : a);
    if (last.top <= first.bottom) return null;
    return Rect.fromLTRB(
      rects.map((rect) => rect.left).reduce(math.min),
      first.bottom,
      rects.map((rect) => rect.right).reduce(math.max),
      last.top,
    );
  }

  /// From the coordinates of [selectable], in the container, to its own.
  Matrix4 _transformOf(Selectable selectable) =>
      selectable.getTransformTo((inner as State).context.findRenderObject());
}
