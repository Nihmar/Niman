/// Where a child of a lazy sliver is while it is kept alive out of sight.
library;

import 'package:flutter/rendering.dart';

/// Gives the children kept alive out of sight the place they would be drawn
/// at.
///
/// The framework gives them none — a zero transform — and every point of the
/// window then falls on their first letter. A selection asks its blocks where
/// they are, to order them and to tell which way its edge went: a passage
/// whose start had scrolled out of sight ended there, wherever the pointer
/// was.
mixin KeptAlivePlace on RenderSliverMultiBoxAdaptor {
  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final data = child.parentData! as SliverMultiBoxAdaptorParentData;
    if (data.keptAlive && childScrollOffset(child) != null) {
      applyPaintTransformForBoxChild(child, transform);
    } else {
      super.applyPaintTransform(child, transform);
    }
  }
}
