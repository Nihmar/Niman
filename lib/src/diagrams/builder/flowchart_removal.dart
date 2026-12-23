/// Taking parts out of a flowchart draft (#1584): what goes with them, and
/// where the lines kept after them stay.
library;

import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_order.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// [chart] without the [steps] and [groups] of those ids, and the [arrows]
/// and [looks] at those places.
///
/// What a group holds moves to the group round it. The arrows that touch a
/// step or a group taken out go with it, and so do those of a group left
/// with no step: Mermaid would draw it as a box of its own. A look
/// statement no longer names what went. A line kept after a statement that
/// goes stays where it was: after the one before.
FlowchartDraft withoutParts(
  FlowchartDraft chart, {
  Set<String> steps = const {},
  Set<int> arrows = const {},
  Set<String> groups = const {},
  Set<int> looks = const {},
}) {
  final parents = {for (final group in chart.groups) group.id: group.parent};
  String? staying(String? id) {
    var at = id;
    while (at != null && groups.contains(at)) {
      at = parents[at];
    }
    return at;
  }

  final gone = {
    ...steps,
    ...groups,
    ...filledGroups(chart.steps, chart.groups).difference(
      filledGroups([
        for (final step in chart.steps)
          if (!steps.contains(step.id)) step,
      ], chart.groups),
    ),
  };
  final lessArrows = {
    ...arrows,
    for (final (i, arrow) in chart.arrows.indexed)
      if (gone.contains(arrow.from) || gone.contains(arrow.to)) i,
  };
  final named = {...steps, ...groups};
  final lessLooks = {
    ...looks,
    for (final (i, look) in chart.looks.indexed)
      if (switch (look) {
        StyleDraft(:final id) => named.contains(id),
        ClassUseDraft(:final ids) => ids.every(named.contains),
        ClassDefDraft() => false,
      })
        i,
  };

  // Every kept line of a place that goes, after the last that stays.
  final moved = <FlowPlace, List<String>>{};
  late FlowPlace before;
  for (final place in flowchartOrder(chart)) {
    final (going, kept) = switch (place.kind) {
      FlowPlaceKind.header => (false, chart.kept),
      FlowPlaceKind.member => (true, const <String>[]),
      FlowPlaceKind.step => (
        steps.contains(chart.steps[place.index].id),
        chart.steps[place.index].kept,
      ),
      FlowPlaceKind.open => (
        groups.contains(chart.groups[place.index].id),
        chart.groups[place.index].kept,
      ),
      FlowPlaceKind.close => (
        groups.contains(chart.groups[place.index].id),
        chart.groups[place.index].keptAtEnd,
      ),
      FlowPlaceKind.arrow => (
        lessArrows.contains(place.index),
        chart.arrows[place.index].kept,
      ),
      FlowPlaceKind.look => (
        lessLooks.contains(place.index),
        chart.looks[place.index].kept,
      ),
    };
    if (!going) {
      before = place;
    } else if (kept.isNotEmpty) {
      (moved[before] ??= []).addAll(kept);
    }
  }
  List<String> also(FlowPlaceKind kind, int index, List<String> kept) {
    for (final MapEntry(key: place, value: lines) in moved.entries) {
      if (place.kind == kind && place.index == index) {
        return List.unmodifiable([...kept, ...lines]);
      }
    }
    return kept;
  }

  return chart.copyWith(
    kept: also(FlowPlaceKind.header, 0, chart.kept),
    steps: [
      for (final (i, step) in chart.steps.indexed)
        if (!steps.contains(step.id))
          _step(
            step,
            staying(step.group),
            also(FlowPlaceKind.step, i, step.kept),
          ),
    ],
    groups: [
      for (final (i, group) in chart.groups.indexed)
        if (!groups.contains(group.id))
          _group(
            group,
            staying(group.parent),
            also(FlowPlaceKind.open, i, group.kept),
            also(FlowPlaceKind.close, i, group.keptAtEnd),
          ),
    ],
    arrows: [
      for (final (i, arrow) in chart.arrows.indexed)
        if (!lessArrows.contains(i))
          switch (also(FlowPlaceKind.arrow, i, arrow.kept)) {
            final kept when identical(kept, arrow.kept) => arrow,
            final kept => arrow.copyWith(kept: kept),
          },
    ],
    looks: [
      for (final (i, look) in chart.looks.indexed)
        if (!lessLooks.contains(i))
          _look(look, named, also(FlowPlaceKind.look, i, look.kept)),
    ],
  );
}

/// The ids of the [groups] that hold one of [steps], themselves or in a
/// group inside.
Set<String> filledGroups(List<StepDraft> steps, List<GroupDraft> groups) {
  final parents = {for (final group in groups) group.id: group.parent};
  final filled = <String>{};
  for (final step in steps) {
    var id = step.group;
    while (id != null && filled.add(id)) {
      id = parents[id];
    }
  }
  return filled;
}

// What nothing changes stays the same object: the forms follow their rows
// by identity.

StepDraft _step(StepDraft step, String? group, List<String> kept) {
  final placed = step.group == group ? step : step.inGroup(group);
  return identical(kept, step.kept) ? placed : placed.copyWith(kept: kept);
}

GroupDraft _group(
  GroupDraft group,
  String? parent,
  List<String> kept,
  List<String> keptAtEnd,
) {
  final placed = group.parent == parent ? group : group.inGroup(parent);
  return identical(kept, group.kept) && identical(keptAtEnd, group.keptAtEnd)
      ? placed
      : placed.copyWith(kept: kept, keptAtEnd: keptAtEnd);
}

LookDraft _look(LookDraft look, Set<String> gone, List<String> kept) {
  if (look is ClassUseDraft && look.ids.any(gone.contains)) {
    return look.withIds([
      for (final id in look.ids)
        if (!gone.contains(id)) id,
    ], kept: kept);
  }
  return identical(kept, look.kept) ? look : look.withKept(kept);
}
