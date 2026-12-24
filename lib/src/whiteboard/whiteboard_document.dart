/// A JSON Canvas 1.0 file read for a whiteboard (#1608).
///
/// The document keeps the decoded nodes and edges; the text itself stays the
/// source of truth and an edit rewrites only the spans it touches. A file
/// that is not JSON Canvas is refused with the reason and its place, so it
/// opens as text and nothing writes over it.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/whiteboard/json_spans.dart';
import 'package:niman/src/whiteboard/whiteboard_edge.dart';
import 'package:niman/src/whiteboard/whiteboard_items.dart';
import 'package:niman/src/whiteboard/whiteboard_node.dart';

export 'package:niman/src/whiteboard/whiteboard_edge.dart';
export 'package:niman/src/whiteboard/whiteboard_items.dart'
    show WhiteboardParseException;
export 'package:niman/src/whiteboard/whiteboard_node.dart';
export 'package:niman/src/whiteboard/whiteboard_read.dart';

/// A whiteboard read from a `.canvas` file.
final class WhiteboardDocument {
  /// The document read from [text].
  new _(
    this.text,
    this.root,
    this.nodes,
    this.edges,
    this.rootExtra,
    this.duplicateIds,
  );

  /// Reads [text] as JSON Canvas 1.0.
  ///
  /// Throws [WhiteboardParseException] when the text is not JSON, is not an
  /// object, or a node or edge is missing a required field or has one of
  /// the wrong type.
  ///
  /// The document read last answers for its own text again: an edit takes a
  /// text and gives a text, and whoever asked for it reads both, so without
  /// this one gesture reads the same whiteboard three times.
  factory parse(String text) {
    final last = _last?.target;
    if (last != null && identical(last.text, text)) return last;
    final document = WhiteboardDocument._parse(text);
    _last = WeakReference(document);
    return document;
  }

  factory _parse(String text) {
    reads++;
    final JsonSpanned root;
    try {
      root = parseJsonSpans(text);
    } on JsonSpanException catch (error) {
      throw whiteboardFailure(text, error.message, error.offset);
    }
    if (root is! JsonSpannedObject) {
      throw whiteboardFailure(
        text,
        'the document must be a JSON object',
        root.start,
      );
    }
    final nodes = <WhiteboardNode>[];
    final edges = <WhiteboardEdge>[];
    final rawNodes = root.member('nodes');
    if (rawNodes != null) {
      final array = whiteboardArrayOf(rawNodes.value, text, 'nodes');
      for (var i = 0; i < array.items.length; i++) {
        nodes.add(whiteboardNodeOf(array.items[i], text, 'nodes[$i]'));
      }
    }
    final rawEdges = root.member('edges');
    if (rawEdges != null) {
      final array = whiteboardArrayOf(rawEdges.value, text, 'edges');
      for (var i = 0; i < array.items.length; i++) {
        edges.add(whiteboardEdgeOf(array.items[i], text, 'edges[$i]'));
      }
    }
    final rootExtra = <String, Object?>{};
    for (final member in root.members) {
      if (member.key == 'nodes' || member.key == 'edges') continue;
      rootExtra[member.key] = jsonValueOf(member.value);
    }
    final seen = <String>{};
    final duplicates = <String>{};
    for (final id in [
      for (final node in nodes) node.id,
      for (final edge in edges) edge.id,
    ]) {
      if (!seen.add(id)) duplicates.add(id);
    }
    return WhiteboardDocument._(
      text,
      root,
      List.unmodifiable(nodes),
      List.unmodifiable(edges),
      Map.unmodifiable(rootExtra),
      Set.unmodifiable(duplicates),
    );
  }

  /// How many texts were read, the one answered again left out: a gesture reads
  /// as many whatever the cards it touches.
  @visibleForTesting
  static int reads = 0;

  static WeakReference<WhiteboardDocument>? _last;

  /// The file's text, byte order mark included.
  final String text;

  /// The file's object, with the place of every member in [text]: what an
  /// edit goes by.
  final JsonSpannedObject root;

  /// The nodes, in file order.
  final List<WhiteboardNode> nodes;

  /// The arrows, in file order.
  final List<WhiteboardEdge> edges;

  /// Top-level fields other than `nodes` and `edges`.
  final Map<String, Object?> rootExtra;

  /// Ids that appear more than once among nodes and edges.
  final Set<String> duplicateIds;

  // The first of a repeated id.
  late final Map<String, int> _nodeAt = {
    for (var i = nodes.length - 1; i >= 0; i--) nodes[i].id: i,
  };
  late final Map<String, int> _edgeAt = {
    for (var i = edges.length - 1; i >= 0; i--) edges[i].id: i,
  };

  /// A node with [id], or null.
  WhiteboardNode? node(String id) => switch (_nodeAt[id]) {
    final at? => nodes[at],
    null => null,
  };

  /// An edge with [id], or null.
  WhiteboardEdge? edge(String id) => switch (_edgeAt[id]) {
    final at? => edges[at],
    null => null,
  };

  /// Where the node [id] is in [nodes], or null.
  int? nodeIndex(String id) => _nodeAt[id];

  /// Where the edge [id] is in [edges], or null.
  int? edgeIndex(String id) => _edgeAt[id];

  /// Whether a node or edge repeats an id.
  bool get hasRepeatedIds => duplicateIds.isNotEmpty;
}
