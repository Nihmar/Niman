/// A selectable that stands in for another, to be told what it is told.
library;

import 'package:flutter/rendering.dart';

/// Says and does what [inner] does, but for what a subclass has of its own.
abstract base class SelectableProxy implements Selectable {
  /// Stands in for [inner].
  new(this.inner);

  /// What it stands in for, which disposes of itself.
  final Selectable inner;

  @override
  SelectionGeometry get value => inner.value;

  @override
  SelectedContent? getSelectedContent() => inner.getSelectedContent();

  @override
  SelectedContentRange? getSelection() => inner.getSelection();

  @override
  int get contentLength => inner.contentLength;

  @override
  SelectionResult dispatchSelectionEvent(SelectionEvent event) =>
      inner.dispatchSelectionEvent(event);

  @override
  void addListener(VoidCallback listener) => inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => inner.removeListener(listener);

  @override
  Matrix4 getTransformTo(RenderObject? ancestor) =>
      inner.getTransformTo(ancestor);

  @override
  Size get size => inner.size;

  @override
  List<Rect> get boundingBoxes => inner.boundingBoxes;

  @override
  void pushHandleLayers(LayerLink? startHandle, LayerLink? endHandle) =>
      inner.pushHandleLayers(startHandle, endHandle);

  @override
  void dispose() {}
}
