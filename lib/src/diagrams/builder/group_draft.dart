/// A group of the flowchart the builder edits (#1584): Mermaid's
/// `subgraph`.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/flowchart_direction.dart';

/// One group: a titled box round the steps that name it, inside another
/// group or in none.
@immutable
final class GroupDraft {
  /// Creates a group.
  const new({
    required this.id,
    required this.title,
    this.direction,
    this.parent,
    this.kept = const [],
    this.keptAtEnd = const [],
  });

  /// The id steps, arrows and other groups name; never one of a step.
  final String id;

  /// The text over it. Empty is drawn as the id.
  final String title;

  /// Which way what it holds runs, or null for the chart's own.
  final FlowchartDirection? direction;

  /// The id of the group it is in, or null.
  final String? parent;

  /// The lines kept as written after the one that opens it.
  final List<String> kept;

  /// The lines kept as written after the `end` that closes it.
  final List<String> keptAtEnd;

  /// The text it is drawn with: the title, or the id when it is empty.
  String get shownTitle => title.isEmpty ? id : title;

  /// This group with what is given changed; the id, the direction and the
  /// parent stay.
  GroupDraft copyWith({
    String? title,
    List<String>? kept,
    List<String>? keptAtEnd,
  }) => GroupDraft(
    id: id,
    title: title ?? this.title,
    direction: direction,
    parent: parent,
    kept: kept ?? this.kept,
    keptAtEnd: keptAtEnd ?? this.keptAtEnd,
  );

  /// This group running [direction], or as the chart does.
  GroupDraft running(FlowchartDirection? direction) => GroupDraft(
    id: id,
    title: title,
    direction: direction,
    parent: parent,
    kept: kept,
    keptAtEnd: keptAtEnd,
  );

  /// This group inside the group [id], or in none.
  GroupDraft inGroup(String? id) => GroupDraft(
    id: this.id,
    title: title,
    direction: direction,
    parent: id,
    kept: kept,
    keptAtEnd: keptAtEnd,
  );

  @override
  bool operator ==(Object other) =>
      other is GroupDraft &&
      other.id == id &&
      other.shownTitle == shownTitle &&
      other.direction == direction &&
      other.parent == parent &&
      listEquals(other.kept, kept) &&
      listEquals(other.keptAtEnd, keptAtEnd);

  @override
  int get hashCode => Object.hash(
    id,
    shownTitle,
    direction,
    parent,
    Object.hashAll(kept),
    Object.hashAll(keptAtEnd),
  );

  @override
  String toString() => 'GroupDraft($id, $title, in $parent)';
}
