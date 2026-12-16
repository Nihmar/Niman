/// Where one block of the chapter stands in the XHTML (#1534): the element
/// that is it, or the run of text and inline elements that is it, and the
/// part of it that holds its words.
library;

import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';

/// What the book has the block as.
enum SiteKind {
  /// A `p`, or a `div` that holds text of its own.
  paragraph,

  /// A heading.
  heading,

  /// A list item.
  item,

  /// A note.
  note,

  /// A table.
  table,

  /// Code.
  code,

  /// A thematic break.
  rule,

  /// Anything else the converter writes a block for.
  other,
}

/// A block of the XHTML.
final class Site {
  /// A site of [kind] whose removable source is `[start, end)`.
  new(
    this.kind, {
    required this.start,
    required this.end,
    this.element,
    this.container,
    this.inner,
    this.content = const <XNode>[],
    int? contentStart,
    int? contentEnd,
    this.flatten = false,
    this.line = false,
    this.lock,
    this.joined = const <Site>[],
  }) : contentStart = contentStart ?? start,
       contentEnd = contentEnd ?? end;

  /// What it is.
  final SiteKind kind;

  /// The element that is the block; null for a run of text in a container.
  final XEl? element;

  /// The element a run stands in.
  final XEl? container;

  /// The block inside the element that holds the words, when the element
  /// holds nothing else: an item's `<p>`.
  final XEl? inner;

  /// Where the block starts, with its element's start tag.
  final int start;

  /// Where it ends.
  final int end;

  /// The nodes that hold its words.
  final List<XNode> content;

  /// Where they start: the window the write-back rewrites.
  final int contentStart;

  /// Where they end.
  final int contentEnd;

  /// Whether the blocks directly in it run into one text, as an item's or a
  /// note's do.
  final bool flatten;

  /// Whether a line break in it is a space, as in a heading or a cell.
  final bool line;

  /// For the one block that blocks of the book came to: the sites of those
  /// blocks, in order.
  final List<Site> joined;

  /// Why it is not edited; null when it is.
  ChapterLock? lock;

  /// The `<nav>` the block is in, or null.
  XEl? get nav {
    for (var up = element ?? container; up != null; up = up.parent) {
      if (up.local == 'nav') return up;
    }
    return null;
  }

  /// Whether it is a run of text, not an element.
  bool get isRun => element == null;

  /// The element the words are in, for a block whose words are an element's
  /// children.
  XEl? get holder => isRun ? null : element;
}

/// The nodes of [children] that hold an item's or a note's words, when its
/// single child is a block that holds them: that block's children. Else
/// [children] themselves.
({XEl? inner, List<XNode> nodes}) descend(
  XEl element,
  List<XNode> children,
  String source,
) {
  var inner = element;
  var nodes = children;
  while (true) {
    final significant = [
      for (final node in nodes)
        if (!(node is XText &&
                source.substring(node.start, node.end).trim().isEmpty) &&
            node is! XOther)
          node,
    ];
    if (significant.length != 1) break;
    final only = significant.single;
    if (only is! XEl || !blockTags.contains(only.local) || only.selfClosed) {
      break;
    }
    if (const {
      'ul',
      'ol',
      'table',
      'pre',
      'blockquote',
      'dl',
    }.contains(only.local)) {
      break;
    }
    inner = only;
    nodes = only.children;
  }
  return (inner: inner == element ? null : inner, nodes: nodes);
}
