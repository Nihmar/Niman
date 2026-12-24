/// One reading of a whiteboard laid out for its surface (#1609): the order
/// the cards are painted and hit in, what each group holds, and the arrows'
/// shapes — worked out once per document, so that a pan asks nothing of the
/// cards it does not show.
library;

import 'dart:ui' show Offset, Rect;

import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';
import 'package:path/path.dart' as p;

/// The box [node] takes, in whiteboard units.
Rect whiteboardRectOf(WhiteboardNode node) =>
    Rect.fromLTWH(node.x, node.y, node.width, node.height);

/// What the card [node] is called: the first line of a text, a file's name, a
/// page's address, a group's label. Empty for one that has none.
String whiteboardCardName(WhiteboardNode node) => switch (node.type) {
  'text' =>
    (node.text ?? '')
            .split('\n')
            .map((line) => line.replaceFirst(_marks, '').trim())
            .where((line) => line.isNotEmpty)
            .firstOrNull ??
        '',
  'file' => p.posix.basenameWithoutExtension(node.file ?? ''),
  'link' => node.url ?? '',
  _ => node.label ?? '',
};

/// What starts a line of Markdown and is not read: a heading's hashes, a
/// quote's or a list's mark.
final RegExp _marks = RegExp(r'^\s*(?:#{1,6}|>|[-*+])\s+');

/// An arrow with both its cards there, and its line where they rest.
typedef WhiteboardArrow = ({
  WhiteboardEdge edge,
  WhiteboardNode from,
  WhiteboardNode to,
  WhiteboardArrowShape shape,
});

/// The cards, groups and arrows of [document], ready to be drawn and hit.
final class WhiteboardScene {
  /// Lays out [document].
  new(this.document) : _index = WhiteboardIndex(document.nodes) {
    for (final (at, node) in document.nodes.indexed) {
      nodes.putIfAbsent(node.id, () => node);
      _order[node] = at;
      (node.isGroup ? groups : cards).add(node);
    }
    // Under every card, the larger the lower: a group inside another one is
    // seen and hit over it, whatever order the file has them in.
    groups.sort((a, b) {
      final byArea = _area(b).compareTo(_area(a));
      return byArea != 0 ? byArea : _order[a]!.compareTo(_order[b]!);
    });
    for (final (at, group) in groups.indexed) {
      _groupOrder[group] = at;
    }
  }

  /// The document laid out.
  final WhiteboardDocument document;

  /// Its cards and groups by id; the first of a repeated one.
  final Map<String, WhiteboardNode> nodes = {};

  /// The groups, the lowest first.
  final List<WhiteboardNode> groups = [];

  /// The cards that are not groups, the lowest first: JSON Canvas paints them
  /// in the file's order, the last on top.
  final List<WhiteboardNode> cards = [];

  final WhiteboardIndex _index;
  final Map<WhiteboardNode, int> _order = Map.identity();
  final Map<WhiteboardNode, int> _groupOrder = Map.identity();

  /// The arrows that have both their cards, in the file's order. One to a card
  /// that is not there is kept in the file and not drawn.
  late final List<WhiteboardArrow> arrows = [
    for (final edge in document.edges)
      if ((nodes[edge.fromNode], nodes[edge.toNode]) case (
        final WhiteboardNode from,
        final WhiteboardNode to,
      ))
        (
          edge: edge,
          from: from,
          to: to,
          shape: WhiteboardArrowShape.between(
            edge,
            whiteboardRectOf(from),
            whiteboardRectOf(to),
          ),
        ),
  ];

  /// The box around every card and group, or null when there is none.
  late final Rect? bounds = boundsOf(document.nodes);

  /// The box around [of], or null when it is empty.
  static Rect? boundsOf(Iterable<WhiteboardNode> of) {
    Rect? all;
    for (final node in of) {
      final box = whiteboardRectOf(node);
      all = all?.expandToInclude(box) ?? box;
    }
    return all;
  }

  /// The place of [node] in the file: what tells two cards that repeat an id
  /// apart.
  int placeOf(WhiteboardNode node) => _order[node] ?? -1;

  /// The cards that meet [world], the lowest first.
  List<WhiteboardNode> cardsIn(Rect world) => [
    for (final node in _index.visible(world))
      if (!node.isGroup) node,
  ]..sort((a, b) => _order[a]!.compareTo(_order[b]!));

  /// The groups that meet [world], the lowest first.
  List<WhiteboardNode> groupsIn(Rect world) => [
    for (final node in _index.visible(world))
      if (node.isGroup) node,
  ]..sort((a, b) => _groupOrder[a]!.compareTo(_groupOrder[b]!));

  /// The card on top at [world], or null.
  WhiteboardNode? cardAt(Offset world) =>
      cardsIn(_around(world)).where((n) => _holds(n, world)).lastOrNull;

  /// The innermost group at [world], or null.
  WhiteboardNode? groupAt(Offset world) =>
      groupsIn(_around(world)).where((n) => _holds(n, world)).lastOrNull;

  /// What is on top at [world]: a card, else a group, else null.
  WhiteboardNode? nodeAt(Offset world) => cardAt(world) ?? groupAt(world);

  /// The arrow whose line passes within [reach] of [world], the nearest, or
  /// null.
  WhiteboardArrow? arrowAt(Offset world, double reach) {
    WhiteboardArrow? best;
    var nearest = reach;
    for (final arrow in arrows) {
      if (!arrow.shape.bounds.inflate(reach).contains(world)) continue;
      final distance = arrow.shape.distanceTo(world);
      if (distance <= nearest) {
        nearest = distance;
        best = arrow;
      }
    }
    return best;
  }

  /// The arrow with [id], or null when it or one of its cards is not there.
  WhiteboardArrow? arrow(String id) {
    for (final arrow in arrows) {
      if (arrow.edge.id == id) return arrow;
    }
    return null;
  }

  /// What [group] holds: the cards and the smaller groups whose middle lies in
  /// it, the ones inside those groups included.
  Set<String> contentsOf(WhiteboardNode group) {
    final held = <String>{};
    final waiting = [group];
    while (waiting.isNotEmpty) {
      final outer = waiting.removeLast();
      final box = whiteboardRectOf(outer);
      for (final node in _index.visible(box)) {
        if (node.id == group.id || held.contains(node.id)) continue;
        if (!box.contains(whiteboardRectOf(node).center)) continue;
        if (node.isGroup && _area(node) >= _area(outer)) continue;
        held.add(node.id);
        if (node.isGroup) waiting.add(node);
      }
    }
    return held;
  }

  /// The innermost group that holds [node], or null.
  WhiteboardNode? groupOf(WhiteboardNode node) {
    final middle = whiteboardRectOf(node).center;
    return groupsIn(_around(middle))
        .where(
          (group) =>
              group.id != node.id &&
              _holds(group, middle) &&
              (!node.isGroup || _area(group) > _area(node)),
        )
        .lastOrNull;
  }

  static double _area(WhiteboardNode node) => node.width * node.height;

  static bool _holds(WhiteboardNode node, Offset world) =>
      whiteboardRectOf(node).contains(world);

  static Rect _around(Offset world) =>
      Rect.fromCenter(center: world, width: 1, height: 1);
}
