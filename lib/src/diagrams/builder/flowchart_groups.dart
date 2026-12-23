/// What is done to a flowchart draft's groups (#1584).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_removal.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// The edits of a chart's groups.
extension FlowchartGroups on FlowchartDraft {
  /// The ids an arrow may name: every step, and every group that holds one.
  /// Mermaid draws an empty group an arrow names as a box of its own.
  List<String> get arrowEnds {
    final filled = filledGroups(steps, groups);
    return [
      for (final step in steps) step.id,
      for (final group in groups)
        if (filled.contains(group.id)) group.id,
    ];
  }

  /// Whether an arrow may join [from] and [to]: not a group and what is in
  /// it, which another Mermaid refuses to draw.
  bool canJoin(String from, String to) => !_isIn(from, to) && !_isIn(to, from);

  /// Whether the step or group [id] is inside group [group].
  bool _isIn(String id, String group) {
    var at = step(id)?.group ?? this.group(id)?.parent;
    while (at != null && at != group) {
      at = this.group(at)?.parent;
    }
    return at == group;
  }

  /// How many steps group [id] holds, those of the groups inside included.
  int stepsIn(String id) {
    final inside = groupsIn(id);
    return steps.where((step) => inside.contains(step.group)).length;
  }

  /// Group [id] and every group inside it.
  Set<String> groupsIn(String id) {
    final inside = {id};
    var more = true;
    while (more) {
      more = false;
      for (final group in groups) {
        if (inside.contains(group.parent)) more = inside.add(group.id) || more;
      }
    }
    return inside;
  }

  /// This chart with a new, empty group at the end.
  FlowchartDraft addGroup({String title = '', String? parent}) => copyWith(
    groups: [
      ...groups,
      GroupDraft(id: freshId, title: title, parent: parent),
    ],
  );

  /// This chart with a new group round step [id], where the step was.
  FlowchartDraft groupStep(String id, {String title = ''}) {
    final next = addGroup(title: title, parent: step(id)?.group);
    return next.withStepIn(id, next.groups.last.id);
  }

  /// This chart with step [id] in the group [group], or in none. The arrows
  /// of a group it was the last step of go, as when it is deleted, and so
  /// do those between a group and what is now in it.
  FlowchartDraft withStepIn(String id, String? group) {
    StepDraft moved(StepDraft step) =>
        step.id == id && step.group != group ? step.inGroup(group) : step;
    return _emptied([for (final step in steps) moved(step)], groups);
  }

  /// This chart with group [id] inside the group [parent], or in none.
  /// [parent] must not be in group [id].
  FlowchartDraft withGroupIn(String id, String? parent) {
    GroupDraft moved(GroupDraft group) =>
        group.id == id && group.parent != parent
        ? group.inGroup(parent)
        : group;
    return _emptied(steps, [for (final group in groups) moved(group)]);
  }

  FlowchartDraft _emptied(List<StepDraft> steps, List<GroupDraft> groups) {
    final emptied = filledGroups(
      this.steps,
      this.groups,
    ).difference(filledGroups(steps, groups));
    final next = copyWith(steps: steps, groups: groups);
    bool goes(ArrowDraft arrow) =>
        emptied.contains(arrow.from) ||
        emptied.contains(arrow.to) ||
        (canJoin(arrow.from, arrow.to) && !next.canJoin(arrow.from, arrow.to));
    return withoutParts(
      next,
      arrows: {
        for (final (i, arrow) in arrows.indexed)
          if (goes(arrow)) i,
      },
    );
  }

  /// This chart with the title of group [id] changed.
  FlowchartDraft renameGroup(String id, String title) => copyWith(
    groups: [
      for (final group in groups)
        if (group.id == id) group.copyWith(title: title) else group,
    ],
  );

  /// This chart with what group [id] holds running [direction], or as the
  /// chart does.
  FlowchartDraft runGroup(String id, FlowchartDirection? direction) => copyWith(
    groups: [
      for (final group in groups)
        if (group.id == id) group.running(direction) else group,
    ],
  );

  /// This chart without group [id]: what it holds stays, in the group round
  /// it, and the arrows that touch the group itself go.
  FlowchartDraft removeGroup(String id) => withoutParts(this, groups: {id});
}
