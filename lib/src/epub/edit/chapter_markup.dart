/// A chapter's XHTML as a tree that remembers where each node stands in the
/// source (#1534): what the write-back reads to find the bytes of a
/// paragraph, and leaves alone every byte it does not edit.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';

/// One node, over `[start, end)` of the chapter's text.
sealed class XNode {
  new(this.start, this.end);

  /// Where the node starts.
  final int start;

  /// Where it ends.
  int end;

  /// The element it stands in, null at the top.
  XEl? parent;
}

/// Text, its character references as written.
final class XText extends XNode {
  /// Text over `[start, end)`.
  new(super.start, super.end);
}

/// A CDATA section, `<![CDATA[…]]>`: text whose characters are its own.
final class XCdata extends XNode {
  /// A section over `[start, end)`.
  new(super.start, super.end);
}

/// A comment, a processing instruction or the doctype.
final class XOther extends XNode {
  /// A node over `[start, end)`.
  new(super.start, super.end);
}

/// An attribute: its name, and where its value stands, inside the quotes.
final class XAttr {
  /// An attribute [name] whose value is `[valueStart, valueEnd)` of [source].
  new(
    this.source,
    this.name,
    this.start,
    this.end,
    this.valueStart,
    this.valueEnd,
  );

  /// The chapter's text.
  final String source;

  /// The name as written.
  final String name;

  /// Where the whole attribute stands, its name to its closing quote.
  final int start;

  /// See [start].
  final int end;

  /// Where its value stands.
  final int valueStart;

  /// See [valueStart].
  final int valueEnd;

  /// The value, its references read.
  String get value => decodeEntities(source.substring(valueStart, valueEnd));
}

/// An element.
final class XEl extends XNode {
  /// An element named [name] whose start tag ends at [openEnd].
  new(
    this.name,
    super.start,
    super.end, {
    required this.attributes,
    required this.openEnd,
    required this.closeStart,
  }) : local = name.toLowerCase();

  /// The name as written.
  final String name;

  /// The name in lower case, as the converter reads it.
  final String local;

  /// Its attributes, in order.
  final List<XAttr> attributes;

  /// Where its start tag ends.
  final int openEnd;

  /// Where its end tag starts; its [end] when it is written `<x/>`.
  int closeStart;

  /// What is inside it, in order.
  final List<XNode> children = <XNode>[];

  /// Whether it is written `<x/>`.
  bool get selfClosed => closeStart == end;

  /// The value of attribute [name], or null.
  String? attr(String name) {
    for (final attribute in attributes) {
      if (attribute.name == name) return attribute.value;
    }
    return null;
  }

  /// The attribute [name], or null.
  XAttr? attribute(String name) {
    for (final attribute in attributes) {
      if (attribute.name == name) return attribute;
    }
    return null;
  }

  /// Its `id`, empty when it has none.
  String get id => attr('id') ?? '';

  /// Its classes.
  List<String> get classes =>
      (attr('class') ?? '').split(_blank).where((c) => c.isNotEmpty).toList();

  /// Every element under it, in document order.
  Iterable<XEl> get descendants sync* {
    for (final child in children) {
      if (child is XEl) {
        yield child;
        yield* child.descendants;
      }
    }
  }

  /// Whether it stands under [other].
  bool isUnder(XEl other) {
    for (var up = parent; up != null; up = up.parent) {
      if (up == other) return true;
    }
    return false;
  }

  static final RegExp _blank = RegExp(r'\s+');
}

/// A chapter's tree.
final class XDoc {
  /// The tree of [source], whose top-level nodes are [nodes].
  new(this.source, this.nodes, this.body);

  /// The chapter's text.
  final String source;

  /// The nodes at the top.
  final List<XNode> nodes;

  /// The `body` element, or null when the chapter has none.
  final XEl? body;

  /// Every element, in document order.
  Iterable<XEl> get elements sync* {
    for (final node in nodes) {
      if (node is XEl) {
        yield node;
        yield* node.descendants;
      }
    }
  }
}
