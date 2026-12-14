/// The element of the book a quote, a list, an item or a note of the
/// chapter's Markdown is (#1534).
library;

import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_md.dart';

/// The element [box] is, or null when the trace did not reach it.
XEl? boxElement(MdBox box) {
  final known = box.element;
  if (known is XEl) return known;
  XEl? found;
  switch (box.kind) {
    case MdBoxKind.item || MdBoxKind.note:
      found = box.head?.site?.element;
    case MdBoxKind.list:
      for (final item in box.children) {
        if (item is MdBox) {
          found = boxElement(item)?.parent;
          if (found != null) break;
        }
      }
    case MdBoxKind.quote:
      found = _quote(box);
  }
  box.element = found;
  return found;
}

XEl? _quote(MdBox quote) {
  MdLeaf? leaf;
  void first(MdNode node) {
    if (leaf != null) return;
    switch (node) {
      case MdLeaf():
        if (node.site != null) leaf = node;
      case MdBox():
        node.children.forEach(first);
    }
  }

  quote.children.forEach(first);
  final bound = leaf;
  if (bound == null) return null;
  var depth = 0;
  for (var up = bound.parent; up != null; up = up.parent) {
    if (up.kind == MdBoxKind.quote) depth++;
    if (up == quote) break;
  }
  final site = bound.site!;
  var element = site.element?.parent ?? site.container;
  if (site.isRun) element = site.container;
  for (var up = element; up != null; up = up.parent) {
    if (up.local == 'blockquote' && --depth == 0) return up;
  }
  return null;
}
