/// How two versions of a whiteboard differ (#1608, #1610): cards and arrows
/// added, removed and changed, not lines of JSON.
library;

import 'dart:convert';

import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// What became of a card or an arrow between two versions.
enum WhiteboardChangeKind {
  /// It is only in the newer version.
  added,

  /// It is only in the older version.
  removed,

  /// It is in both, with different fields.
  changed,
}

/// A card that was added, removed or changed between two versions.
final class WhiteboardCardChange {
  /// The card as [kind] says.
  const new({
    required this.id,
    required this.kind,
    required this.node,
    this.before,
    this.fields = const [],
  });

  /// The card's id.
  final String id;

  /// What became of it.
  final WhiteboardChangeKind kind;

  /// The card in the version it belongs to (the newer one unless removed).
  final WhiteboardNode node;

  /// The card in the older version, when [kind] is changed or removed.
  final WhiteboardNode? before;

  /// The names of the fields that changed, in field order.
  final List<String> fields;
}

/// An arrow that was added, removed or changed between two versions.
final class WhiteboardEdgeChange {
  /// The arrow as [kind] says.
  const new({
    required this.id,
    required this.kind,
    required this.edge,
    this.before,
    this.fields = const [],
  });

  /// The arrow's id.
  final String id;

  /// What became of it.
  final WhiteboardChangeKind kind;

  /// The arrow in the version it belongs to (the newer one unless removed).
  final WhiteboardEdge edge;

  /// The arrow in the older version, when [kind] is changed or removed.
  final WhiteboardEdge? before;

  /// The names of the fields that changed, in field order.
  final List<String> fields;
}

/// The differences between two whiteboard versions.
final class WhiteboardComparison {
  /// The comparison of [cards] and [edges], between the cards [names].
  const new({required this.cards, required this.edges, this.names = const {}});

  /// Compares [older] with [newer], both read already.
  factory of(WhiteboardDocument older, WhiteboardDocument newer) {
    final oldNodes = _byPlace(older.nodes, (node) => node.id);
    final newNodes = _byPlace(newer.nodes, (node) => node.id);
    final cards = <WhiteboardCardChange>[];
    for (final MapEntry(key: at, value: node) in newNodes.entries) {
      final before = oldNodes[at];
      if (before == null) {
        cards.add(
          WhiteboardCardChange(
            id: node.id,
            kind: WhiteboardChangeKind.added,
            node: node,
          ),
        );
      } else {
        final fields = _changedNodeFields(before, node);
        if (fields.isNotEmpty) {
          cards.add(
            WhiteboardCardChange(
              id: node.id,
              kind: WhiteboardChangeKind.changed,
              node: node,
              before: before,
              fields: fields,
            ),
          );
        }
      }
    }
    for (final MapEntry(key: at, value: node) in oldNodes.entries) {
      if (newNodes.containsKey(at)) continue;
      cards.add(
        WhiteboardCardChange(
          id: node.id,
          kind: WhiteboardChangeKind.removed,
          node: node,
          before: node,
        ),
      );
    }

    final oldEdges = _byPlace(older.edges, (edge) => edge.id);
    final newEdges = _byPlace(newer.edges, (edge) => edge.id);
    final edges = <WhiteboardEdgeChange>[];
    for (final MapEntry(key: at, value: edge) in newEdges.entries) {
      final before = oldEdges[at];
      if (before == null) {
        edges.add(
          WhiteboardEdgeChange(
            id: edge.id,
            kind: WhiteboardChangeKind.added,
            edge: edge,
          ),
        );
      } else {
        final fields = _changedEdgeFields(before, edge);
        if (fields.isNotEmpty) {
          edges.add(
            WhiteboardEdgeChange(
              id: edge.id,
              kind: WhiteboardChangeKind.changed,
              edge: edge,
              before: before,
              fields: fields,
            ),
          );
        }
      }
    }
    for (final MapEntry(key: at, value: edge) in oldEdges.entries) {
      if (newEdges.containsKey(at)) continue;
      edges.add(
        WhiteboardEdgeChange(
          id: edge.id,
          kind: WhiteboardChangeKind.removed,
          edge: edge,
          before: edge,
        ),
      );
    }
    return WhiteboardComparison(
      cards: cards,
      edges: edges,
      names: {
        for (final document in [older, newer])
          for (final node in document.nodes) node.id: document.node(node.id)!,
      },
    );
  }

  /// Compares [oldText] with [newText]; when either does not parse, the
  /// comparison is not available.
  static WhiteboardComparison? compare(String oldText, String newText) {
    final WhiteboardDocument older;
    final WhiteboardDocument newer;
    try {
      older = WhiteboardDocument.parse(oldText);
      newer = WhiteboardDocument.parse(newText);
    } on WhiteboardParseException {
      return null;
    }
    return WhiteboardComparison.of(older, newer);
  }

  /// The cards that were added, removed or changed.
  final List<WhiteboardCardChange> cards;

  /// The arrows that were added, removed or changed.
  final List<WhiteboardEdgeChange> edges;

  /// Every card of the two versions by its id, the newer one's first: what an
  /// arrow is told by.
  final Map<String, WhiteboardNode> names;

  /// Whether the two versions are the same cards and arrows.
  bool get identical => cards.isEmpty && edges.isEmpty;
}

/// [items] by their id and by which of those with that id they are: a file may
/// repeat one, and its first card is compared with the other file's first.
Map<(String, int), T> _byPlace<T>(
  Iterable<T> items,
  String Function(T item) idOf,
) {
  final seen = <String, int>{};
  return {
    for (final item in items)
      (idOf(item), seen.update(idOf(item), (n) => n + 1, ifAbsent: () => 0)):
          item,
  };
}

List<String> _changedNodeFields(WhiteboardNode before, WhiteboardNode after) {
  final fields = <String>[];
  void check(String name, Object? a, Object? b) {
    if (a != b) fields.add(name);
  }

  check('type', before.type, after.type);
  check('x', before.x, after.x);
  check('y', before.y, after.y);
  check('width', before.width, after.width);
  check('height', before.height, after.height);
  check('color', before.color, after.color);
  check('text', before.text, after.text);
  check('file', before.file, after.file);
  check('subpath', before.subpath, after.subpath);
  check('url', before.url, after.url);
  check('label', before.label, after.label);
  check('background', before.background, after.background);
  check('backgroundStyle', before.backgroundStyle, after.backgroundStyle);
  _checkExtra(before.extra, after.extra, fields);
  return fields;
}

List<String> _changedEdgeFields(WhiteboardEdge before, WhiteboardEdge after) {
  final fields = <String>[];
  void check(String name, Object? a, Object? b) {
    if (a != b) fields.add(name);
  }

  check('fromNode', before.fromNode, after.fromNode);
  check('toNode', before.toNode, after.toNode);
  check('fromSide', before.fromSide, after.fromSide);
  check('fromEnd', before.fromEnd, after.fromEnd);
  check('toSide', before.toSide, after.toSide);
  check('toEnd', before.toEnd, after.toEnd);
  check('color', before.color, after.color);
  check('label', before.label, after.label);
  _checkExtra(before.extra, after.extra, fields);
  return fields;
}

void _checkExtra(
  Map<String, Object?> before,
  Map<String, Object?> after,
  List<String> fields,
) {
  final keys = {...before.keys, ...after.keys}.toList()..sort();
  for (final key in keys) {
    if (!_sameJson(before[key], after[key])) fields.add(key);
  }
}

bool _sameJson(Object? a, Object? b) {
  if (identical(a, b)) return true;
  try {
    return jsonEncode(a) == jsonEncode(b);
  } on Object {
    return a == b;
  }
}
