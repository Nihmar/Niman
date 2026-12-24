/// The rows of a whiteboard shown as a List (#1611): a section for each
/// group, its cards in reading order, and the arrows of each written out.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// Which way an arrow goes, seen from one of its ends.
enum WhiteboardArrowWay {
  /// It leads to the other end.
  to,

  /// It comes from the other end.
  from,

  /// It has a head at both ends.
  both,

  /// It has none.
  line,
}

/// The arrows of a card that go one [way] with one [label], and the cards and
/// groups at their other ends.
@immutable
final class WhiteboardListArrows {
  /// The arrows to or from [others].
  const new({required this.way, required this.label, required this.others});

  /// Which way they go.
  final WhiteboardArrowWay way;

  /// What is written on them; empty for nothing.
  final String label;

  /// What is at their other ends.
  final List<WhiteboardNode> others;
}

/// A row of the List.
@immutable
sealed class WhiteboardListRow {
  const new({required this.arrows});

  /// The arrows of what the row shows, the ones that leave it first.
  final List<WhiteboardListArrows> arrows;
}

/// The heading of a group, or of the cards in none.
final class WhiteboardListSection extends WhiteboardListRow {
  /// The heading of [group], null for the cards in none.
  const new({
    required this.group,
    required this.around,
    required this.count,
    required super.arrows,
  });

  /// The group; null for the cards in none.
  final WhiteboardNode? group;

  /// The groups it is in, the outermost first.
  final List<WhiteboardNode> around;

  /// How many cards are under it: those in this group, not in one inside it.
  final int count;
}

/// A card.
final class WhiteboardListCard extends WhiteboardListRow {
  /// The row of the card [node], in [group].
  const new({required this.node, required this.group, required super.arrows});

  /// The card.
  final WhiteboardNode node;

  /// The innermost group it is in, or null.
  final WhiteboardNode? group;
}

/// The rows of [doc], every card once.
///
/// The groups come in reading order, each followed by those inside it, the
/// empty ones too: a card can be moved there. What is in no group comes last,
/// without a heading where there is no group to tell it from.
List<WhiteboardListRow> whiteboardListRows(WhiteboardDocument doc) {
  final outline = WhiteboardOutline.of(doc.nodes);
  final arrows = _arrowsOf(doc);
  final rows = <WhiteboardListRow>[];

  void cards(List<WhiteboardNode> nodes, WhiteboardNode? group) {
    for (final node in whiteboardReadingOrder(nodes)) {
      rows.add(
        WhiteboardListCard(
          node: node,
          group: group,
          arrows: arrows[node.id] ?? const [],
        ),
      );
    }
  }

  List<WhiteboardNode> only(
    Iterable<WhiteboardNode> nodes, {
    bool groups = false,
  }) => [
    for (final node in nodes)
      if (node.isGroup == groups) node,
  ];

  final waiting = [
    ...whiteboardReadingOrder(only(outline.outside, groups: true)).reversed,
  ];
  final grouped = waiting.isNotEmpty;
  while (waiting.isNotEmpty) {
    final group = waiting.removeLast();
    final inside = outline.childrenOf(group.id);
    final held = only(inside);
    rows.add(
      WhiteboardListSection(
        group: group,
        around: outline.groupsAround(group.id),
        count: held.length,
        arrows: arrows[group.id] ?? const [],
      ),
    );
    cards(held, group);
    waiting.addAll(whiteboardReadingOrder(only(inside, groups: true)).reversed);
  }
  final rest = only(outline.outside);
  if (grouped && rest.isNotEmpty) {
    rows.add(
      WhiteboardListSection(
        group: null,
        around: const [],
        count: rest.length,
        arrows: const [],
      ),
    );
  }
  cards(rest, null);
  return rows;
}

/// The arrows of each card and group, by its id: one pass over them all.
Map<String, List<WhiteboardListArrows>> _arrowsOf(WhiteboardDocument doc) {
  final nodes = {for (final node in doc.nodes) node.id: node};
  final found =
      <String, Map<(WhiteboardArrowWay, String), Set<WhiteboardNode>>>{};
  void add(
    WhiteboardNode at,
    WhiteboardNode other,
    WhiteboardArrowWay way,
    String label,
  ) {
    ((found[at.id] ??= {})[(way, label)] ??= {}).add(other);
  }

  for (final edge in doc.edges) {
    final from = nodes[edge.fromNode];
    final to = nodes[edge.toNode];
    // An arrow to nothing is not drawn either.
    if (from == null || to == null) continue;
    final label = edge.label?.trim() ?? '';
    // The format's defaults: a head where it ends, none where it starts.
    final ends = edge.toEnd != 'none';
    final starts = edge.fromEnd == 'arrow';
    final way = switch ((starts, ends)) {
      (true, true) => WhiteboardArrowWay.both,
      (false, true) => WhiteboardArrowWay.to,
      (true, false) => WhiteboardArrowWay.from,
      (false, false) => WhiteboardArrowWay.line,
    };
    add(from, to, way, label);
    if (from.id == to.id) continue;
    add(to, from, switch (way) {
      WhiteboardArrowWay.to => WhiteboardArrowWay.from,
      WhiteboardArrowWay.from => WhiteboardArrowWay.to,
      _ => way,
    }, label);
  }
  return {
    for (final MapEntry(key: id, value: arrows) in found.entries)
      id: [
        for (final way in WhiteboardArrowWay.values)
          for (final MapEntry(:key, :value) in arrows.entries)
            if (key.$1 == way)
              WhiteboardListArrows(
                way: way,
                label: key.$2,
                others: value.toList(),
              ),
      ],
  };
}
