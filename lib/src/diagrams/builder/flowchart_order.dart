/// The order a flowchart draft is written in (#1584): what the writer
/// follows, and what says which statement a kept line comes after.
library;

import 'dart:math';

import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/state_order.dart';

/// What stands at a place of the written chart.
enum FlowPlaceKind {
  /// The header.
  header,

  /// A look statement.
  look,

  /// A step, with its shape and its label.
  step,

  /// The bare id of a step written before, which puts it in the group
  /// around.
  member,

  /// The line that opens a group.
  open,

  /// The `end` of a group.
  close,

  /// An arrow.
  arrow,
}

/// A place of the written chart: the draft's part of that kind and index,
/// and how many groups are round it.
typedef FlowPlace = ({FlowPlaceKind kind, int index, int depth});

/// The places of [chart] as they are written: the header and the leading
/// looks, the steps in their groups, the arrows, and the other looks.
///
/// Mermaid draws steps in the order it first reads them, and a group is
/// one block of lines. So where the steps' order goes in and out of the
/// groups, the ones that would come too late are written first, outside,
/// and named bare inside their group.
List<FlowPlace> flowchartOrder(FlowchartDraft chart) {
  if (chart.isState) return stateOrder(chart).places;
  List<FlowPlace> looks({required bool leading}) => [
    for (final (i, look) in chart.looks.indexed)
      if (look.leading == leading)
        (kind: FlowPlaceKind.look, index: i, depth: 0),
  ];
  final tree = _tree(chart);
  final order = [
    for (final place in tree)
      if (place.kind == FlowPlaceKind.step) place.index,
  ];
  var last = -1;
  var first = 0;
  for (final index in order) {
    if (index < last) first = max(first, index + 1);
    last = max(last, index);
  }
  return [
    (kind: FlowPlaceKind.header, index: 0, depth: 0),
    ...looks(leading: true),
    for (var i = 0; i < first; i++)
      (kind: FlowPlaceKind.step, index: i, depth: 0),
    for (final place in tree)
      if (place.kind != FlowPlaceKind.step || place.index >= first)
        place
      else if (place.depth > 0)
        (kind: FlowPlaceKind.member, index: place.index, depth: place.depth),
    for (var i = 0; i < chart.arrows.length; i++)
      (kind: FlowPlaceKind.arrow, index: i, depth: 0),
    ...looks(leading: false),
  ];
}

/// The steps and groups of [chart], each group a block with what it holds:
/// the groups in one group in their own order, and a step before the first
/// of them whose steps all come after it.
List<FlowPlace> _tree(FlowchartDraft chart) {
  final steps = <String?, List<int>>{};
  for (final (i, step) in chart.steps.indexed) {
    (steps[step.group] ??= []).add(i);
  }
  final groups = <String?, List<int>>{};
  for (final (i, group) in chart.groups.indexed) {
    (groups[group.parent] ??= []).add(i);
  }
  final earliest = <String, int?>{};
  int? earliestOf(String id) {
    if (earliest.containsKey(id)) return earliest[id];
    var least = steps[id]?.first;
    for (final child in groups[id] ?? const <int>[]) {
      final own = earliestOf(chart.groups[child].id);
      if (own != null && (least == null || own < least)) least = own;
    }
    return earliest[id] = least;
  }

  final places = <FlowPlace>[];
  void write(String? id, int depth) {
    final own = steps[id] ?? const <int>[];
    var at = 0;
    void upTo(int? index) {
      while (at < own.length && (index == null || own[at] < index)) {
        places.add((kind: FlowPlaceKind.step, index: own[at++], depth: depth));
      }
    }

    for (final child in groups[id] ?? const <int>[]) {
      final group = chart.groups[child].id;
      if (earliestOf(group) case final first?) upTo(first);
      places.add((kind: FlowPlaceKind.open, index: child, depth: depth));
      write(group, depth + 1);
      places.add((kind: FlowPlaceKind.close, index: child, depth: depth));
    }
    upTo(null);
  }

  write(null, 0);
  return places;
}
