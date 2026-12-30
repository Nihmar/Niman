/// A block of the read view, as the selection over it knows it.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/drawn_selection.dart';
import 'package:niman/src/markdown/render/prose_span.dart';
import 'package:niman/src/markdown/render/read_selection_edge.dart';
import 'package:niman/src/markdown/render/read_selection_parts.dart';
import 'package:niman/src/markdown/render/read_selection_scope.dart';
import 'package:niman/src/markdown/render/selectable_proxy.dart';

/// A block built, answering for its texts.
///
/// The scroll view tells a block again where the edges are whenever the page
/// has moved, or the block is built: by a point it remembers, which the
/// blocks measured since have moved away from. Told again, a block goes by
/// the scope's edges, which stand by a line.
final class SelectedBlock extends SelectableProxy {
  /// The block on the line [_line] answers with, its texts in [inner].
  new(super.inner, this._scope, this._line);

  final ReadSelectionScope _scope;
  final int Function() _line;

  /// The block's first line.
  int get line => _line();

  /// Whether any of its text is selected.
  bool get hasSelection => value.status == SelectionStatus.uncollapsed;

  /// What is selected of it, the text too when an [edge] is inside it.
  ReadSelectedPart? partOf({required bool edge}) {
    final range = hasSelection ? getSelection() : null;
    if (range == null) return null;
    final forwards = range.startOffset <= range.endOffset;
    final drawn = (inner as State).context.findRenderObject();
    final paragraphs = drawn == null
        ? const <DrawnProse>[]
        : DrawnProse.under(drawn);
    final (:start, :end) = readRangeOf(
      paragraphs,
      textsIn(inner),
      forwards ? range.startOffset : range.endOffset,
      forwards ? range.endOffset : range.startOffset,
    );
    return (
      start: start,
      end: end,
      text: edge ? readTextOf(paragraphs, drawnSelectionOf(inner)) : '',
    );
  }

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) {
    switch (event.type) {
      case SelectionEventType.startEdgeUpdate:
      case SelectionEventType.endEdgeUpdate:
        final isEnd = event.type == SelectionEventType.endEdgeUpdate;
        if (_scope.moving != isEnd) {
          final edge = isEnd ? _scope.end : _scope.start;
          if (edge != null) return _tellAgain(edge, isEnd: isEnd);
        }
        return _moved(event);
      case SelectionEventType.granularlyExtendSelection:
      case SelectionEventType.directionallyExtendSelection:
        return _moved(event);
      case SelectionEventType.clear:
      case SelectionEventType.selectAll:
      case SelectionEventType.selectWord:
      case SelectionEventType.selectParagraph:
        return super.dispatchSelectionEvent(event);
    }
  }

  SelectionResult _moved(SelectionEvent event) {
    final result = super.dispatchSelectionEvent(event);
    if (_scope.moving != null) _scope.landed(line, result);
    return result;
  }

  /// Puts [edge], which has not moved, where it is to this block: over it,
  /// under it, or in it where the block has it already.
  SelectionResult _tellAgain(ReadSelectionEdge edge, {required bool isEnd}) {
    final place = edge.placeOf(line);
    if (place == 0) return SelectionResult.end;
    final at = MatrixUtils.transformPoint(
      getTransformTo(null),
      place < 0 ? size.bottomRight(const Offset(1, 1)) : const Offset(-1, -1),
    );
    return super.dispatchSelectionEvent(
      isEnd
          ? SelectionEdgeUpdateEvent.forEnd(globalPosition: at)
          : SelectionEdgeUpdateEvent.forStart(globalPosition: at),
    );
  }
}

/// A block of the read view, its texts selected together and known to
/// [scope] by [line].
final class SelectableBlock extends StatefulWidget {
  /// Makes the texts of [child] a block of the selection.
  const new({
    required this.scope,
    required this.line,
    required this.child,
    super.key,
  });

  /// The selection.
  final ReadSelectionScope scope;

  /// The block's first line.
  final int line;

  /// The block.
  final Widget child;

  @override
  State<SelectableBlock> createState() => _SelectableBlockState();
}

final class _SelectableBlockState extends State<SelectableBlock> {
  final StaticSelectionContainerDelegate _texts =
      StaticSelectionContainerDelegate();
  _BlockRegistrar? _registrar;

  @override
  void dispose() {
    _texts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final area = SelectionContainer.maybeOf(context);
    if (area == null) return widget.child;
    var registrar = _registrar;
    if (registrar == null ||
        registrar.area != area ||
        registrar.scope != widget.scope) {
      registrar = _registrar = _BlockRegistrar(
        area,
        widget.scope,
        () => widget.line,
      );
    }
    return SelectionRegistrarScope(
      registrar: registrar,
      child: SelectionContainer(delegate: _texts, child: widget.child),
    );
  }
}

/// Registers a block's container with [area], as a [SelectedBlock].
final class _BlockRegistrar implements SelectionRegistrar {
  new(this.area, this.scope, this._line);

  final SelectionRegistrar area;
  final ReadSelectionScope scope;
  final int Function() _line;

  SelectedBlock? _block;

  @override
  void add(Selectable selectable) {
    final block = _block = SelectedBlock(selectable, scope, _line);
    scope.built.add(block);
    area.add(block);
    scope.host?.blocksChanged();
  }

  @override
  void remove(Selectable selectable) {
    final block = _block;
    if (block == null) return;
    _block = null;
    scope.built.remove(block);
    area.remove(block);
  }
}
