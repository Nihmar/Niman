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
    final filled = standingGroups(this);
    return [
      for (final step in steps)
        if (step.shape != StepShape.note) step.id,
      for (final group in groups)
        if (filled.contains(group.id)) group.id,
    ];
  }

  /// Whether an arrow may join [from] and [to]: not a group and what is in
  /// it, which another Mermaid refuses to draw.
  bool canJoin(String from, String to) =>
      !_isIn(from, to) && !_isIn(to, from) && (!isState || _canMove(from, to));

  /// Whether a state diagram has a transition from [from] to [to]: none
  /// leaves an end or reaches a start, and those of a group are written, and
  /// so joined, in it.
  bool _canMove(String from, String to) {
    final start = step(from);
    final end = step(to);
    bool within(String id, String? group) => group == null || _isIn(id, group);
    return end?.shape != StepShape.note &&
        start?.shape != StepShape.end &&
        end?.shape != StepShape.start &&
        (start?.shape != StepShape.start || within(to, start!.group)) &&
        (end?.shape != StepShape.end || within(from, end!.group));
  }

  /// The ids an arrow may leave.
  List<String> get arrowStarts => [
    for (final id in arrowEnds)
      if (step(id)?.shape != StepShape.end) id,
  ];

  /// The first state of [group]: what a new start leads to where no state is
  /// selected.
  String? _firstIn(String? group) {
    for (final step in steps) {
      if (step.group == group && isStep(step)) {
        return step.id;
      }
    }
    return null;
  }

  /// The state a new start would lead to, or a new end come from
  /// ([isEnd]) — [id], or the first there is —, or null where that group has
  /// one already, or nothing to join it to.
  String? terminalFor(String? id, {required bool isEnd}) {
    final at = id ?? _firstIn(null);
    final shape = isEnd ? StepShape.end : StepShape.start;
    final on = at == null ? null : step(at);
    if (at == null || (on == null && group(at) == null)) return null;
    if (on != null && !isStep(on)) return null;
    final scope = on == null ? group(at)!.parent : on.group;
    final taken = steps.any((s) => s.shape == shape && s.group == scope);
    return taken ? null : at;
  }

  /// This diagram with a start that leads to [id], or an end it leads to.
  FlowchartDraft addTerminal(String id, {required bool isEnd}) {
    final fresh = freshId;
    final scope = step(id) == null ? group(id)!.parent : step(id)!.group;
    return copyWith(
      steps: [
        ...steps,
        StepDraft(
          id: fresh,
          label: '',
          shape: isEnd ? StepShape.end : StepShape.start,
          group: scope,
        ),
      ],
      arrows: [
        ...arrows,
        if (isEnd)
          ArrowDraft(from: id, to: fresh)
        else
          ArrowDraft(from: fresh, to: id),
      ],
    );
  }

  /// This diagram with an empty note on the state or the group [id].
  FlowchartDraft addNote(String id) => copyWith(
    steps: [
      ...steps,
      StepDraft(
        id: freshId,
        label: '',
        shape: StepShape.note,
        group: step(id) == null ? group(id)!.parent : step(id)!.group,
        noteOn: id,
      ),
    ],
  );

  /// This diagram with the note [id] on the left of its state, or not.
  FlowchartDraft withNoteSide(String id, {required bool isLeft}) => copyWith(
    steps: [
      for (final step in steps)
        if (step.id == id) step.copyWith(isLeft: isLeft) else step,
    ],
  );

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
    return steps
        .where((step) => inside.contains(step.group) && isStep(step))
        .length;
  }

  /// Whether [step] is one of its own: a start, an end and a note are not
  /// counted as states.
  bool isStep(StepDraft step) => switch (step.shape) {
    StepShape.start || StepShape.end || StepShape.note => false,
    _ => true,
  };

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
    final group = freshId;
    return addGroup(
      title: title,
      parent: step(id)?.group,
    ).withStepIn(id, group);
  }

  /// This chart with step [id] in the group [group], or in none. The arrows
  /// of a group it was the last step of go, as when it is deleted, and so
  /// do those between a group and what is now in it.
  FlowchartDraft withStepIn(String id, String? group) {
    StepDraft moved(StepDraft step) =>
        step.group != group && (step.id == id || _goesWith(step, id))
        ? step.inGroup(group)
        : step;
    return _emptied([for (final step in steps) moved(step)], groups);
  }

  /// This chart with group [id] inside the group [parent], or in none.
  /// [parent] must not be in group [id].
  FlowchartDraft withGroupIn(String id, String? parent) {
    GroupDraft moved(GroupDraft group) =>
        group.id == id && group.parent != parent
        ? group.inGroup(parent)
        : group;
    return _emptied(
      [
        for (final step in steps)
          if (_goesWith(step, id)) step.inGroup(parent) else step,
      ],
      [for (final group in groups) moved(group)],
    );
  }

  /// Whether [note] is one on [id], beside it.
  bool _goesWith(StepDraft note, String id) =>
      note.noteOn == id &&
      note.group == (step(id) == null ? group(id)?.parent : step(id)!.group);

  FlowchartDraft _emptied(List<StepDraft> steps, List<GroupDraft> groups) {
    final next = copyWith(steps: steps, groups: groups);
    final emptied = standingGroups(this).difference(standingGroups(next));
    bool goes(ArrowDraft arrow) =>
        emptied.contains(arrow.from) ||
        emptied.contains(arrow.to) ||
        (canJoin(arrow.from, arrow.to) && !next.canJoin(arrow.from, arrow.to));
    return withoutParts(
      next,
      arrows: {
        for (final (i, arrow) in next.arrows.indexed)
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
