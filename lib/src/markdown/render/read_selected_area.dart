/// Where the read view's selection is on screen, for a right click to know
/// that it is on it, and its words, for copying them.
///
/// Flutter keeps the selection under a right click that lands in its
/// `selectionRects`, and drops it under any other. A container of
/// selectables collects those of its children from the one the selection
/// starts in up to the one it ends in: dragged from the end, over more than
/// one block, it starts below where it ends, and the container has none. So
/// they are read here from the texts themselves, whose own are right however
/// the selection was made.
///
/// The words of its children a container writes one after the other, the end
/// of a paragraph stuck to the start of the next: here a paragraph under
/// another starts a line, and one beside another — the cells of a row, an
/// item and its number — comes after a tab.
///
/// The scroll view's container is spoken for by [_SelectedArea], not put in
/// another container: one more would take the text in a frame later, and a
/// press before that would find a page with none.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Tells the selection area above it where the selection in [child] is, and
/// what it says.
final class ReadSelectedArea extends StatefulWidget {
  /// Reports the selection in [child].
  const new({required this.child, super.key});

  /// The blocks.
  final Widget child;

  @override
  State<ReadSelectedArea> createState() => _ReadSelectedAreaState();
}

final class _ReadSelectedAreaState extends State<ReadSelectedArea> {
  _SelectedAreaRegistrar? _registrar;

  @override
  Widget build(BuildContext context) {
    final area = SelectionContainer.maybeOf(context);
    if (area == null) return widget.child;
    var registrar = _registrar;
    if (registrar == null || registrar.area != area) {
      registrar = _registrar = _SelectedAreaRegistrar(area);
    }
    return SelectionRegistrarScope(registrar: registrar, child: widget.child);
  }
}

/// Registers the containers that come to it with [area], each spoken for by
/// a [_SelectedArea].
final class _SelectedAreaRegistrar implements SelectionRegistrar {
  new(this.area);

  final SelectionRegistrar area;

  final Map<Selectable, _SelectedArea> _spokenFor = {};

  @override
  void add(Selectable selectable) {
    if (selectable is! State<SelectionContainer>) return area.add(selectable);
    area.add(_spokenFor[selectable] = _SelectedArea(selectable));
  }

  @override
  void remove(Selectable selectable) =>
      area.remove(_spokenFor.remove(selectable) ?? selectable);
}

/// [_container], but for the boxes and the words of its selection.
final class _SelectedArea implements Selectable {
  new(this._container);

  final Selectable _container;

  SelectionGeometry? _of;
  SelectionGeometry? _value;

  @override
  SelectionGeometry get value {
    final geometry = _container.value;
    final known = _value;
    if (known != null && identical(_of, geometry)) return known;
    _of = geometry;
    return _value = _withBoxes(geometry);
  }

  SelectionGeometry _withBoxes(SelectionGeometry geometry) {
    if (geometry.status != SelectionStatus.uncollapsed) return geometry;
    final rects = _textRects([_container]).toList();
    return geometry.copyWith(selectionRects: [...rects, ?_between(rects)]);
  }

  @override
  SelectedContent? getSelectedContent() {
    final out = StringBuffer();
    Rect? before;
    for (final (:text, :box) in _paragraphs([_container])) {
      if (before != null) out.write(_beside(before, box) ? '\t' : '\n');
      out.write(text);
      before = box;
    }
    return before == null ? null : SelectedContent(plainText: out.toString());
  }

  /// Whether [next] stands in the row of [box], to its side.
  bool _beside(Rect box, Rect next) =>
      next.top < box.bottom &&
      box.top < next.bottom &&
      (next.left >= box.right || next.right <= box.left);

  /// The paragraphs with a part selected in [selectables]: that part, and
  /// the paragraph's box. A paragraph is the container that holds text of
  /// its own, whole with what stands in its lines.
  Iterable<({String text, Rect box})> _paragraphs(
    List<Selectable> selectables,
  ) sync* {
    for (final selectable in selectables) {
      final inner = _innerOf(selectable);
      if (inner != null && inner.every((child) => _innerOf(child) != null)) {
        yield* _paragraphs(inner);
        continue;
      }
      final text = selectable.getSelectedContent()?.plainText ?? '';
      if (text.isEmpty) continue;
      yield (
        text: text,
        box: MatrixUtils.transformRect(
          _transformOf(selectable),
          selectable.boundingBoxes.reduce((a, b) => a.expandToInclude(b)),
        ),
      );
    }
  }

  /// What [selectable] contains; null for a text, which contains nothing.
  List<Selectable>? _innerOf(Selectable selectable) => switch (selectable) {
    State<SelectionContainer>(
      widget: SelectionContainer(
        delegate: MultiSelectableSelectionContainerDelegate(:final selectables),
      ),
    ) =>
      selectables,
    _ => null,
  };

  /// The boxes of the text selected in [selectables], in the container's
  /// coordinates.
  Iterable<Rect> _textRects(List<Selectable> selectables) sync* {
    for (final selectable in selectables) {
      if (_innerOf(selectable) case final inner?) {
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
  Matrix4 _transformOf(Selectable selectable) => selectable.getTransformTo(
    (_container as State).context.findRenderObject(),
  );

  @override
  void addListener(VoidCallback listener) => _container.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _container.removeListener(listener);

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) =>
      _container.dispatchSelectionEvent(event);

  @override
  SelectedContentRange? getSelection() => _container.getSelection();

  @override
  int get contentLength => _container.contentLength;

  @override
  Matrix4 getTransformTo(RenderObject? ancestor) =>
      _container.getTransformTo(ancestor);

  @override
  Size get size => _container.size;

  @override
  List<Rect> get boundingBoxes => _container.boundingBoxes;

  @override
  void pushHandleLayers(LayerLink? startHandle, LayerLink? endHandle) =>
      _container.pushHandleLayers(startHandle, endHandle);

  /// The container's own state disposes of it.
  @override
  void dispose() {}
}
