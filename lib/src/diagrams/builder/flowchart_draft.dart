/// The flowchart the builder edits (#1415): steps, the arrows between them,
/// the groups round them, their looks and a direction.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_lists.dart';
import 'package:niman/src/diagrams/builder/flowchart_direction.dart';
import 'package:niman/src/diagrams/builder/flowchart_removal.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/builder/state_order.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

export 'package:niman/src/diagrams/builder/flowchart_direction.dart';

/// A flowchart: [steps] in the order they were made, [arrows] between
/// them, [groups] round them.
///
/// Arrows name steps by id, so renaming a label changes no arrow; removing
/// a step removes its arrows. What the groups and the looks are edited with
/// is in `flowchart_groups.dart` and `flowchart_colours.dart`.
@immutable
final class FlowchartDraft implements DiagramDraft {
  /// Creates a flowchart.
  const new({
    this.isState = false,
    this.direction = FlowchartDirection.down,
    this.steps = const [],
    this.arrows = const [],
    this.groups = const [],
    this.looks = const [],
    this.preamble = const [],
    this.kept = const [],
  });

  /// Whether it is a state diagram (#1585): its steps are states, its groups
  /// the states that hold others, and its lists are in the order they are
  /// written in ([stateOrder]).
  final bool isState;

  /// Which way the chart runs.
  final FlowchartDirection direction;

  /// The steps, in the order they are drawn in.
  final List<StepDraft> steps;

  /// The arrows, in the order they are written.
  final List<ArrowDraft> arrows;

  /// The groups, one before those written after it, inside it or not.
  final List<GroupDraft> groups;

  /// The look statements, in the order they are written.
  final List<LookDraft> looks;

  /// The lines kept as written before the header.
  final List<String> preamble;

  /// The lines kept as written after the header.
  final List<String> kept;

  @override
  bool get isComplete => true;

  /// The step with [id], or null.
  StepDraft? step(String id) {
    for (final step in steps) {
      if (step.id == id) return step;
    }
    return null;
  }

  /// The group with [id], or null.
  GroupDraft? group(String id) {
    for (final group in groups) {
      if (group.id == id) return group;
    }
    return null;
  }

  /// The text the step or group [id] is drawn with, or null for neither.
  String? shownNameOf(String id) => switch (step(id)) {
    StepDraft(shape: StepShape.start || StepShape.end) => '[*]',
    final step => step?.shownLabel ?? group(id)?.shownTitle,
  };

  /// Every line kept as it was written.
  Iterable<String> get keptLines => [
    ...preamble,
    ...kept,
    for (final step in steps) ...step.kept,
    for (final group in groups) ...[...group.kept, ...group.keptAtEnd],
    for (final arrow in arrows) ...arrow.kept,
    for (final look in looks) ...look.kept,
  ];

  /// An id nothing in the chart names yet, a kept line included.
  String get freshId => nextDraftId({
    for (final step in steps) step.id,
    for (final group in groups) group.id,
    for (final look in looks)
      ...switch (look) {
        ClassUseDraft(:final ids) => ids,
        StyleDraft(:final id) => [id],
        ClassDefDraft() => const <String>[],
      },
    for (final line in keptLines) ...wordsOf(line),
  });

  /// This chart running [direction].
  FlowchartDraft withDirection(FlowchartDirection direction) =>
      copyWith(direction: direction);

  /// This chart with a new step at the end, given the next free id, in the
  /// group [group] or in none.
  FlowchartDraft addStep({
    String label = '',
    StepShape? shape,
    String? group,
  }) => copyWith(
    steps: [
      ...steps,
      StepDraft(
        id: freshId,
        label: label,
        shape: shape ?? (isState ? StepShape.rounded : StepShape.box),
        group: group,
      ),
    ],
  );

  /// This chart with a new step at the end, where the step or the filled
  /// group [from] is, and an arrow from it: the `+` beside a step.
  FlowchartDraft addStepAfter(
    String from, {
    String label = '',
    StepShape? shape,
    String? arrowLabel,
  }) {
    final id = freshId;
    final next = addStep(
      label: label,
      shape: shape,
      group: step(from)?.group ?? group(from)?.parent,
    );
    return next.addArrow(ArrowDraft(from: from, to: id, label: arrowLabel));
  }

  /// This chart with step [id] given [label] and [shape] where they are not
  /// null; its id and its arrows stay.
  FlowchartDraft updateStep(String id, {String? label, StepShape? shape}) =>
      copyWith(
        steps: [
          for (final step in steps)
            if (step.id == id)
              step.copyWith(
                // Only some shapes of a state have a text.
                label: isState && shape != null && shape != StepShape.rounded
                    ? ''
                    : label,
                shape: shape,
              )
            else
              step,
        ],
      );

  /// This chart without step [id], the arrows that touch it, and those that
  /// touch a group it was the last step of.
  FlowchartDraft removeStep(String id) => withoutParts(this, steps: {id});

  /// This chart with the step at [from] moved to index [to] of the list it
  /// ends up in.
  FlowchartDraft moveStep(int from, int to) =>
      copyWith(steps: moveInList(steps, from, to));

  /// This chart with [arrow] added at the end.
  FlowchartDraft addArrow(ArrowDraft arrow) =>
      copyWith(arrows: [...arrows, arrow]);

  /// Where [arrow], one just added or changed, is in [arrows]: a state
  /// diagram writes it where it can, not last.
  int placeOf(ArrowDraft arrow) =>
      arrows.indexWhere((other) => identical(other, arrow));

  /// This chart with the arrow at [index] replaced by [arrow].
  FlowchartDraft updateArrow(int index, ArrowDraft arrow) =>
      copyWith(arrows: [...arrows]..[index] = arrow);

  /// This chart without the arrow at [index].
  FlowchartDraft removeArrow(int index) => withoutParts(this, arrows: {index});

  /// This chart with the arrow at [from] moved to index [to] of the list it
  /// ends up in.
  FlowchartDraft moveArrow(int from, int to) =>
      copyWith(arrows: moveInList(arrows, from, to));

  /// This chart with what is given changed.
  FlowchartDraft copyWith({
    FlowchartDirection? direction,
    List<StepDraft>? steps,
    List<ArrowDraft>? arrows,
    List<GroupDraft>? groups,
    List<LookDraft>? looks,
    List<String>? preamble,
    List<String>? kept,
  }) {
    final next = FlowchartDraft(
      isState: isState,
      direction: direction ?? this.direction,
      steps: List.unmodifiable(steps ?? this.steps),
      arrows: List.unmodifiable(arrows ?? this.arrows),
      groups: List.unmodifiable(groups ?? this.groups),
      looks: List.unmodifiable(looks ?? this.looks),
      preamble: List.unmodifiable(preamble ?? this.preamble),
      kept: List.unmodifiable(kept ?? this.kept),
    );
    if (!isState) return next;
    final order = stateOrder(next);
    return FlowchartDraft(
      isState: true,
      direction: next.direction,
      steps: List.unmodifiable(order.steps),
      arrows: List.unmodifiable(order.arrows),
      groups: List.unmodifiable(order.groups),
      preamble: next.preamble,
      kept: next.kept,
    );
  }

  /// Whether [step] has a text to type: a state and a note do, a bar does
  /// not.
  bool hasText(StepDraft step) =>
      !isState ||
      step.shape == StepShape.rounded ||
      step.shape == StepShape.note;

  @override
  bool operator ==(Object other) =>
      other is FlowchartDraft &&
      other.isState == isState &&
      other.direction == direction &&
      listEquals(other.steps, steps) &&
      listEquals(other.arrows, arrows) &&
      listEquals(other.groups, groups) &&
      listEquals(other.looks, looks) &&
      listEquals(other.preamble, preamble) &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(
    isState,
    direction,
    Object.hashAll(steps),
    Object.hashAll(arrows),
    Object.hashAll(groups),
    Object.hashAll(looks),
    Object.hashAll(preamble),
    Object.hashAll(kept),
  );
}
