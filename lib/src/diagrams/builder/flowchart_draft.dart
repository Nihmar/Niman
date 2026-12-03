/// The flowchart the builder edits (#1415): steps, the arrows between them
/// and a direction.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_lists.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';

/// Which way a flowchart runs, with Mermaid's word for it.
enum FlowchartDirection {
  /// Top to bottom, `TD`.
  down('TD'),

  /// Left to right, `LR`.
  right('LR'),

  /// Bottom to top, `BT`.
  up('BT'),

  /// Right to left, `RL`.
  left('RL');

  new(this.keyword);

  /// The word after `flowchart`.
  final String keyword;
}

/// A flowchart: [steps] in the order they were made, [arrows] between
/// them.
///
/// Arrows name steps by id, so renaming a label changes no arrow; removing
/// a step removes its arrows.
@immutable
final class FlowchartDraft implements DiagramDraft {
  /// Creates a flowchart.
  const new({
    this.direction = FlowchartDirection.down,
    this.steps = const [],
    this.arrows = const [],
  });

  /// Which way the chart runs.
  final FlowchartDirection direction;

  /// The steps, in the order they are written.
  final List<StepDraft> steps;

  /// The arrows, in the order they are written.
  final List<ArrowDraft> arrows;

  @override
  bool get isComplete => true;

  /// The step with [id], or null.
  StepDraft? step(String id) {
    for (final step in steps) {
      if (step.id == id) return step;
    }
    return null;
  }

  /// This chart running [direction].
  FlowchartDraft withDirection(FlowchartDirection direction) =>
      FlowchartDraft(direction: direction, steps: steps, arrows: arrows);

  /// This chart with a new step at the end, given the next free id.
  FlowchartDraft addStep({String label = '', StepShape shape = StepShape.box}) {
    final id = nextDraftId(steps.map((step) => step.id));
    return _with(
      steps: [
        ...steps,
        StepDraft(id: id, label: label, shape: shape),
      ],
    );
  }

  /// This chart with a new step at the end and an arrow from step [from] to
  /// it: the `+` beside a step. [from] must be a step of the chart.
  FlowchartDraft addStepAfter(
    String from, {
    String label = '',
    StepShape shape = StepShape.box,
    String? arrowLabel,
  }) {
    final id = nextDraftId(steps.map((step) => step.id));
    return _with(
      steps: [
        ...steps,
        StepDraft(id: id, label: label, shape: shape),
      ],
      arrows: [
        ...arrows,
        ArrowDraft(from: from, to: id, label: arrowLabel),
      ],
    );
  }

  /// This chart with step [id] given [label] and [shape] where they are not
  /// null; its id and its arrows stay.
  FlowchartDraft updateStep(String id, {String? label, StepShape? shape}) =>
      _with(
        steps: [
          for (final step in steps)
            if (step.id == id)
              step.copyWith(label: label, shape: shape)
            else
              step,
        ],
      );

  /// This chart without step [id] and the arrows that touch it.
  FlowchartDraft removeStep(String id) => _with(
    steps: [
      for (final step in steps)
        if (step.id != id) step,
    ],
    arrows: [
      for (final arrow in arrows)
        if (arrow.from != id && arrow.to != id) arrow,
    ],
  );

  /// This chart with the step at [from] moved to index [to] of the list it
  /// ends up in.
  FlowchartDraft moveStep(int from, int to) =>
      _with(steps: moveInList(steps, from, to));

  /// This chart with [arrow] added at the end.
  FlowchartDraft addArrow(ArrowDraft arrow) =>
      _with(arrows: [...arrows, arrow]);

  /// This chart with the arrow at [index] replaced by [arrow].
  FlowchartDraft updateArrow(int index, ArrowDraft arrow) =>
      _with(arrows: [...arrows]..[index] = arrow);

  /// This chart without the arrow at [index].
  FlowchartDraft removeArrow(int index) =>
      _with(arrows: [...arrows]..removeAt(index));

  /// This chart with the arrow at [from] moved to index [to] of the list it
  /// ends up in.
  FlowchartDraft moveArrow(int from, int to) =>
      _with(arrows: moveInList(arrows, from, to));

  FlowchartDraft _with({List<StepDraft>? steps, List<ArrowDraft>? arrows}) =>
      FlowchartDraft(
        direction: direction,
        steps: List.unmodifiable(steps ?? this.steps),
        arrows: List.unmodifiable(arrows ?? this.arrows),
      );

  @override
  bool operator ==(Object other) =>
      other is FlowchartDraft &&
      other.direction == direction &&
      listEquals(other.steps, steps) &&
      listEquals(other.arrows, arrows);

  @override
  int get hashCode =>
      Object.hash(direction, Object.hashAll(steps), Object.hashAll(arrows));
}
