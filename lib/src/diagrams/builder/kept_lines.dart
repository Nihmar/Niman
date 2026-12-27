/// The lines a draft keeps as they were written, as the forms list them
/// (#1584): each with what it follows, and the draft without it.
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';

/// One kept line: its `text`, what it is written `after` — null at the
/// diagram's start — and how to take it out.
typedef KeptLine = ({
  String text,
  String? after,
  DiagramDraft Function() without,
});

/// The lines kept at the start of [chart], after its steps and after its
/// looks.
List<KeptLine> keptByStep(FlowchartDraft chart) => [
  ..._lines(chart.preamble, null, (left) => chart.copyWith(preamble: left)),
  ..._lines(chart.kept, null, (left) => chart.copyWith(kept: left)),
  for (final (i, step) in chart.steps.indexed)
    ..._lines(
      step.kept,
      step.shownLabel,
      (left) => chart.copyWith(
        steps: [...chart.steps]..[i] = step.copyWith(kept: left),
      ),
    ),
  for (final (i, look) in chart.looks.indexed)
    ..._lines(
      look.kept,
      look.text,
      (left) =>
          chart.copyWith(looks: [...chart.looks]..[i] = look.withKept(left)),
    ),
];

/// The lines kept after the arrows of [chart].
List<KeptLine> keptByArrow(FlowchartDraft chart) => [
  for (final (i, arrow) in chart.arrows.indexed)
    ..._lines(
      arrow.kept,
      '${chart.shownNameOf(arrow.from) ?? arrow.from} → '
      '${chart.shownNameOf(arrow.to) ?? arrow.to}',
      (left) => chart.copyWith(
        arrows: [...chart.arrows]..[i] = arrow.copyWith(kept: left),
      ),
    ),
];

/// The lines kept after what opens and closes the groups of [chart].
List<KeptLine> keptByGroup(FlowchartDraft chart) => [
  for (final (i, group) in chart.groups.indexed) ...[
    ..._lines(
      group.kept,
      group.shownTitle,
      (left) => chart.copyWith(
        groups: [...chart.groups]..[i] = group.copyWith(kept: left),
      ),
    ),
    ..._lines(
      group.keptAtEnd,
      group.shownTitle,
      (left) => chart.copyWith(
        groups: [...chart.groups]..[i] = group.copyWith(keptAtEnd: left),
      ),
    ),
  ],
];

/// The lines kept at the start of [map] and after its topics.
List<KeptLine> keptByTopic(MindMapDraft map) => [
  ..._lines(map.preamble, null, (left) => map.withKept(preamble: left)),
  ..._lines(map.kept, null, (left) => map.withKept(kept: left)),
  for (final (i, topic) in map.topics.indexed)
    ..._lines(
      topic.kept,
      topic.label,
      (left) => map.withTopic(i, topic.copyWith(kept: left)),
    ),
];

/// The lines kept at the start of [draft]; the others are rows themselves.
List<KeptLine> keptBeforeRows(SectionedDraft draft) => [
  ..._lines(draft.preamble, null, draft.withPreamble),
];

/// The lines kept at the start of [sequence], after its participants and
/// round its boxes; those among its rows are rows themselves.
List<KeptLine> keptByParticipant(SequenceDraft sequence) => [
  ..._lines(
    sequence.preamble,
    null,
    (left) => sequence.copyWith(preamble: left),
  ),
  ..._lines(sequence.kept, null, (left) => sequence.copyWith(kept: left)),
  for (final (i, p) in sequence.participants.indexed)
    ..._lines(
      p.kept,
      p.shownLabel,
      (left) => sequence.copyWith(
        participants: [...sequence.participants]..[i] = p.copyWith(kept: left),
      ),
    ),
  for (final (i, box) in sequence.boxes.indexed) ...[
    ..._lines(
      box.kept,
      box.title,
      (left) => sequence.copyWith(
        boxes: [...sequence.boxes]..[i] = box.copyWith(kept: left),
      ),
    ),
    ..._lines(
      box.keptAtEnd,
      box.title,
      (left) => sequence.copyWith(
        boxes: [...sequence.boxes]..[i] = box.copyWith(keptAtEnd: left),
      ),
    ),
  ],
];

Iterable<KeptLine> _lines(
  List<String> lines,
  String? after,
  DiagramDraft Function(List<String> left) withLines,
) => [
  for (var i = 0; i < lines.length; i++)
    (
      text: lines[i],
      after: after,
      without: () => withLines([...lines]..removeAt(i)),
    ),
];
