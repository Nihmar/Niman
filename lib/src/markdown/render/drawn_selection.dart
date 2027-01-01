/// What is selected of a block as it is drawn, read from its texts.
///
/// The words of its children a container writes one after the other, the end
/// of a paragraph stuck to the start of the next: here a paragraph under
/// another starts a line, and one beside another — the cells of a row, an
/// item and its number — comes after a tab, as `copiedTextOf` writes a block
/// that is not drawn.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/selectable_proxy.dart';

/// What [selectable] contains; null for a text, which contains nothing.
List<Selectable>? selectablesIn(Selectable selectable) => switch (selectable) {
  SelectableProxy(:final inner) => selectablesIn(inner),
  State<SelectionContainer>(
    widget: SelectionContainer(
      delegate: MultiSelectableSelectionContainerDelegate(:final selectables),
    ),
  ) =>
    selectables,
  _ => null,
};

/// The texts of [block], the container of a block's texts, in order: of each,
/// the pieces a selection is told by, which a picture or a formula in the
/// text parts.
Iterable<List<Selectable>> textsIn(Selectable block) sync* {
  final inner = selectablesIn(block);
  if (inner == null) return;
  if (inner.any((child) => selectablesIn(child) == null)) {
    yield inner;
  } else {
    for (final child in inner) {
      yield* textsIn(child);
    }
  }
}

/// The text selected in [block], the container of a block's texts.
String drawnSelectionOf(Selectable block) {
  final out = StringBuffer();
  Rect? before;
  final page = (block as State).context.findRenderObject();
  for (final (:text, :box) in _paragraphs([block], page)) {
    if (before != null) out.write(_beside(before, box) ? '\t' : '\n');
    out.write(text);
    before = box;
  }
  return out.toString();
}

/// Whether [next] stands in the row of [box], to its side.
bool _beside(Rect box, Rect next) =>
    next.top < box.bottom &&
    box.top < next.bottom &&
    (next.left >= box.right || next.right <= box.left);

/// The paragraphs with a part selected in [selectables]: that part, and the
/// paragraph's box in [page]. A paragraph is the container that holds text
/// of its own, whole with what stands in its lines.
Iterable<({String text, Rect box})> _paragraphs(
  List<Selectable> selectables,
  RenderObject? page,
) sync* {
  for (final selectable in selectables) {
    final inner = selectablesIn(selectable);
    if (inner != null && inner.every((child) => selectablesIn(child) != null)) {
      yield* _paragraphs(inner, page);
      continue;
    }
    final text = selectable.getSelectedContent()?.plainText ?? '';
    if (text.isEmpty) continue;
    yield (
      text: text,
      box: MatrixUtils.transformRect(
        selectable.getTransformTo(page),
        selectable.boundingBoxes.reduce((a, b) => a.expandToInclude(b)),
      ),
    );
  }
}
