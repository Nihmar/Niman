// Shared by the diagram builder's tests (#1415): seeded random drafts with
// nasty text, and the signature a draft is expected to parse back to.
import 'dart:math';

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';
import 'package:niman/src/diagrams/pie_model.dart';
import 'package:niman/src/diagrams/sequence_model.dart';

/// Pieces of text that break a Mermaid line, glued at random.
const List<String> nastyPieces = [
  '"',
  '""',
  '|',
  '||',
  '-->',
  '---',
  '==>',
  '-.->',
  '~~~',
  ';',
  ':',
  '::',
  '%%',
  '%',
  '%%{init}%%',
  '#',
  '##',
  '#quot;',
  '#58;',
  '#35;',
  '#;',
  '&',
  '&amp;',
  '&#65;',
  '&#x41;',
  '&nbsp;',
  '&lt;',
  '&&amp;',
  '#&amp;',
  '[',
  ']',
  '[[',
  '((',
  '))',
  '(',
  ')',
  '{',
  '}',
  '{{',
  '>',
  '<',
  '<br/>',
  '<b>x</b>',
  '/',
  r'\',
  "'",
  ' ',
  '  ',
  '\t',
  '\n',
  '\r\n',
  ' ',
  ' ',
  '\u0085',
  '\u0001',
  'end',
  'subgraph',
  'style A fill:#f00',
  'A --> B',
  'Note over A: x',
  'participant X',
  'title',
  'showData',
  '日本語',
  'café',
  '\u{1F600}',
  'a',
  'Z',
  '7',
];

/// A random label of up to four pieces and some letters.
String nastyText(Random random) {
  final count = random.nextInt(5);
  final buffer = StringBuffer();
  for (var i = 0; i < count; i++) {
    buffer.write(nastyPieces[random.nextInt(nastyPieces.length)]);
    if (random.nextInt(3) == 0) buffer.write('word');
  }
  return buffer.toString();
}

/// A random label that is not empty.
String nastyLabel(Random random) {
  final text = nastyText(random);
  return text.isEmpty ? 'x' : text;
}

T pick<T>(Random random, List<T> values) =>
    values[random.nextInt(values.length)];

PieDraft randomPie(Random random) {
  var pie = PieDraft(
    title: random.nextBool() ? nastyText(random) : null,
    showData: random.nextBool(),
  );
  final count = 1 + random.nextInt(5);
  for (var i = 0; i < count; i++) {
    final value = pick(random, [
      1.0,
      2.5,
      386.0,
      0.25,
      1e-7,
      12345.678,
      random.nextInt(1000) + 1.0,
    ]);
    pie = pie.addSlice(label: nastyText(random), value: value);
  }
  return pie;
}

FlowchartDraft randomFlowchart(Random random) {
  var chart = FlowchartDraft(
    direction: pick(random, FlowchartDirection.values),
  );
  final count = random.nextInt(6);
  for (var i = 0; i < count; i++) {
    chart = chart.addStep(
      label: random.nextInt(8) == 0 ? '' : nastyText(random),
      shape: pick(random, StepShape.values),
    );
  }
  if (chart.steps.isNotEmpty) {
    final arrows = random.nextInt(7);
    for (var i = 0; i < arrows; i++) {
      chart = chart.addArrow(
        ArrowDraft(
          from: pick(random, chart.steps).id,
          to: pick(random, chart.steps).id,
          label: random.nextBool() ? nastyText(random) : null,
          line: pick(random, ArrowLine.values),
          ends: pick(random, ArrowEnds.values),
        ),
      );
    }
  }
  return chart;
}

SequenceDraft randomSequence(Random random) {
  var sequence = const SequenceDraft();
  final count = 1 + random.nextInt(4);
  for (var i = 0; i < count; i++) {
    sequence = sequence.addParticipant(
      label: random.nextInt(6) == 0 ? '' : nastyText(random),
      kind: pick(random, ParticipantKind.values),
    );
  }
  final ids = [for (final p in sequence.participants) p.id];
  final items = random.nextInt(7);
  for (var i = 0; i < items; i++) {
    if (random.nextInt(3) == 0) {
      final placement = pick(random, NotePlacement.values);
      final two = placement == NotePlacement.over && random.nextBool();
      sequence = sequence.addItem(
        NoteDraft(
          placement: placement,
          participants: [pick(random, ids), if (two) pick(random, ids)],
          text: nastyText(random),
        ),
      );
    } else {
      sequence = sequence.addItem(
        MessageDraft(
          from: pick(random, ids),
          to: pick(random, ids),
          text: nastyText(random),
          kind: pick(random, MessageKind.values),
        ),
      );
    }
  }
  return sequence;
}

final RegExp _breaks = RegExp(r'\r\n|\r|\n');

String _html(String text) => text.replaceAll(_breaks, '<br/>');

String _flat(String text) => text.replaceAll(_breaks, ' ');

/// The signature the drawing parser is expected to give [draft] once it is
/// written: what the draft says, laid out as the engine's own model.
String expectedSignature(Object draft) {
  switch (draft) {
    case PieDraft():
      return diagramSignature(
        MermaidPie(
          PieChart(
            title: draft.effectiveTitle == null
                ? null
                : _flat(draft.effectiveTitle!),
            showData: draft.showData,
            slices: [
              for (final SliceDraft s in draft.slices)
                PieSlice(label: _flat(s.label), value: s.value),
            ],
          ),
        ),
      )!;
    case FlowchartDraft():
      return diagramSignature(
        MermaidFlowchart(
          Flowchart(
            direction: switch (draft.direction) {
              FlowchartDirection.down => FlowDirection.topDown,
              FlowchartDirection.right => FlowDirection.leftRight,
              FlowchartDirection.up => FlowDirection.bottomUp,
              FlowchartDirection.left => FlowDirection.rightLeft,
            },
            nodes: [
              for (final step in draft.steps)
                FlowNode(
                  id: step.id,
                  label: step.label.isEmpty ? step.id : _html(step.label),
                  shape: switch (step.shape) {
                    StepShape.box => FlowNodeShape.rect,
                    StepShape.rounded => FlowNodeShape.round,
                    StepShape.pill => FlowNodeShape.stadium,
                    StepShape.choice => FlowNodeShape.diamond,
                    StepShape.circle => FlowNodeShape.circle,
                  },
                ),
            ],
            edges: [
              for (final arrow in draft.arrows)
                FlowEdge(
                  from: arrow.from,
                  to: arrow.to,
                  label: arrow.effectiveLabel == null
                      ? null
                      : _html(arrow.effectiveLabel!),
                  style: FlowEdgeStyle.values.byName(arrow.line.name),
                  start: arrow.effectiveEnds == ArrowEnds.both
                      ? FlowEdgeEnd.arrow
                      : FlowEdgeEnd.none,
                  end: switch (arrow.effectiveEnds) {
                    ArrowEnds.arrow || ArrowEnds.both => FlowEdgeEnd.arrow,
                    ArrowEnds.none => FlowEdgeEnd.none,
                    ArrowEnds.circle => FlowEdgeEnd.circle,
                    ArrowEnds.cross => FlowEdgeEnd.cross,
                  },
                ),
            ],
            subgraphs: const [],
          ),
        ),
      )!;
    case SequenceDraft():
      return diagramSignature(
        MermaidSequence(
          SequenceDiagram(
            participants: [
              for (final p in draft.participants)
                SequenceParticipant(
                  id: p.id,
                  label: p.label.isEmpty ? p.id : _html(p.label),
                ),
            ],
            items: [
              for (final item in draft.items)
                switch (item) {
                  MessageDraft() => SequenceMessage(
                    from: item.from,
                    to: item.to,
                    text: _html(item.text),
                    dashed: item.kind.arrow.contains('--'),
                    arrow: switch (item.kind) {
                      MessageKind.request ||
                      MessageKind.reply => SequenceArrow.filled,
                      MessageKind.line ||
                      MessageKind.dashedLine => SequenceArrow.none,
                      MessageKind.cross ||
                      MessageKind.dashedCross => SequenceArrow.cross,
                      MessageKind.async ||
                      MessageKind.dashedAsync => SequenceArrow.open,
                    },
                  ),
                  NoteDraft() => SequenceNote(
                    placement: switch (item.placement) {
                      NotePlacement.leftOf => SequenceNotePlacement.leftOf,
                      NotePlacement.rightOf => SequenceNotePlacement.rightOf,
                      NotePlacement.over => SequenceNotePlacement.over,
                    },
                    participants: item.participants,
                    text: _html(item.text),
                  ),
                },
            ],
          ),
        ),
      )!;
  }
  throw ArgumentError.value(draft);
}
