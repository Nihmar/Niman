// Shared by the diagram builder's tests (#1415): seeded random drafts with
// nasty text, and the signature a draft is expected to parse back to.
import 'dart:math';

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/look_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_looks.dart';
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

/// A line of the kind the builder keeps as it is written.
String randomKeptLine(Random random) => pick(random, const [
  '%% a note',
  '%% A --> B; "quoted" [',
  "%%{init: {'theme': 'dark'}}%%",
  '%%',
]);

/// What `style` and `classDef` give, drawn or not.
const List<String> _looks = [
  'fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d',
  'fill:tomato',
  'stroke-width:4px',
  'stroke:#123,stroke-dasharray:5 5',
];

List<String> _keptLines(Random random) => [
  if (random.nextInt(6) == 0)
    for (var i = random.nextInt(3); i >= 0; i--) randomKeptLine(random),
];

FlowchartDraft randomFlowchart(Random random) {
  var chart = FlowchartDraft(
    direction: pick(random, FlowchartDirection.values),
    preamble: [
      if (random.nextInt(8) == 0) '---\ntitle: "A: b"\n---',
      ..._keptLines(random),
    ],
    kept: _keptLines(random),
  );
  final groups = random.nextBool() ? 0 : 1 + random.nextInt(4);
  for (var i = 0; i < groups; i++) {
    final parents = [null, for (final group in chart.groups) group.id];
    chart = chart.addGroup(
      title: random.nextInt(8) == 0 ? '' : nastyText(random),
      parent: pick(random, parents),
    );
  }
  chart = chart.copyWith(
    groups: [
      for (final group in chart.groups)
        group
            .running(pick(random, [null, null, ...FlowchartDirection.values]))
            .copyWith(kept: _keptLines(random), keptAtEnd: _keptLines(random)),
    ],
  );
  final count = random.nextInt(8);
  for (var i = 0; i < count; i++) {
    chart = chart.addStep(
      label: random.nextInt(8) == 0 ? '' : nastyText(random),
      shape: pick(random, StepShape.ofFlowchart),
      group: pick(random, [null, for (final group in chart.groups) group.id]),
    );
  }
  chart = chart.copyWith(
    steps: [
      for (final step in chart.steps)
        step
            .copyWith(kept: _keptLines(random))
            .withClass(random.nextInt(4) == 0 ? 'hot' : null),
    ],
  );
  if (chart.steps.isNotEmpty) {
    final arrows = random.nextInt(7);
    final ends = chart.arrowEnds;
    for (var i = 0; i < arrows; i++) {
      chart = chart.addArrow(
        ArrowDraft(
          from: pick(random, ends),
          to: pick(random, ends),
          label: random.nextBool() ? nastyText(random) : null,
          line: pick(random, ArrowLine.values),
          ends: pick(random, ArrowEnds.values),
          looks: [
            if (random.nextInt(5) == 0) 'stroke:#f00,stroke-width:2px',
            if (random.nextInt(9) == 0) 'interpolate basis',
          ],
          kept: _keptLines(random),
        ),
      );
    }
  }
  final named = [
    for (final step in chart.steps) step.id,
    for (final group in chart.groups) group.id,
  ];
  final looks = random.nextBool() ? 0 : random.nextInt(5);
  for (var i = 0; i < looks; i++) {
    final leading = random.nextInt(3) == 0;
    final kept = _keptLines(random);
    chart = chart.copyWith(
      looks: [
        ...chart.looks,
        if (named.isEmpty || random.nextInt(3) == 0)
          ClassDefDraft(
            pick(random, const [
              ['hot'],
              ['cold', 'big'],
              ['default'],
            ]),
            pick(random, _looks),
            leading: leading,
            kept: kept,
          )
        else if (random.nextBool())
          ClassUseDraft(
            {pick(random, named), pick(random, named)}.toList(),
            pick(random, const [
              ['hot'],
              ['big', 'cold'],
              ['none'],
            ]),
            leading: leading,
            kept: kept,
          )
        else
          StyleDraft(
            pick(random, named),
            pick(random, _looks),
            leading: leading,
            kept: kept,
          ),
      ],
    );
  }
  return chart;
}

SequenceDraft randomSequence(Random random) {
  var sequence = SequenceDraft(
    preamble: _keptLines(random),
    kept: _keptLines(random),
  );
  final count = 1 + random.nextInt(5);
  for (var i = 0; i < count; i++) {
    sequence = sequence.addParticipant(
      label: random.nextInt(6) == 0 ? '' : nastyText(random),
      kind: pick(random, ParticipantKind.values),
    );
  }
  final ids = [for (final p in sequence.participants) p.id];
  if (random.nextInt(3) == 0) {
    for (var i = random.nextInt(3); i >= 0; i--) {
      final (boxed, box) = sequence.boxParticipant(
        pick(random, ids),
        colour: pick(random, const [null, 'Aqua', 'rgb(1, 2, 3)', '#abc']),
      );
      sequence = boxed.renameBox(
        box,
        random.nextInt(4) == 0 ? 'Red alert' : nastyText(random),
      );
      if (random.nextBool()) {
        sequence = sequence.withParticipantIn(pick(random, ids), box);
      }
    }
    sequence = sequence.copyWith(
      boxes: [
        for (final box in sequence.boxes)
          box.copyWith(kept: _keptLines(random), keptAtEnd: _keptLines(random)),
      ],
    );
  }
  sequence = sequence.copyWith(
    participants: [
      for (final p in sequence.participants)
        p.copyWith(kept: _keptLines(random)),
    ],
  );
  final open = <BlockKind>[];
  void add(SequenceItemDraft item) => sequence = sequence.addItem(item);
  final items = random.nextInt(10);
  for (var i = 0; i < items; i++) {
    switch (random.nextInt(12)) {
      case 0 || 1:
        final placement = pick(random, NotePlacement.values);
        final two = placement == NotePlacement.over && random.nextBool();
        add(
          NoteDraft(
            placement: placement,
            participants: [pick(random, ids), if (two) pick(random, ids)],
            text: nastyText(random),
          ),
        );
      case 2:
        final kind = pick(random, BlockKind.values);
        open.add(kind);
        add(
          BlockDraft(
            kind: kind,
            label: kind == BlockKind.rect
                ? pick(random, const ['rgb(1, 2, 3)', 'pink', ''])
                : nastyText(random),
          ),
        );
      case 3 when open.isNotEmpty:
        open.removeLast();
        add(const BlockEndDraft());
      case 4 when open.isNotEmpty && open.last.divider != null:
        add(SectionDraft(nastyText(random)));
      case 5:
        add(ActivationDraft(pick(random, ids), active: random.nextBool()));
      case 6:
        final start = random.nextBool() ? random.nextInt(50) : null;
        add(
          random.nextInt(3) == 0
              ? const AutonumberDraft(visible: false)
              : AutonumberDraft(start: start, step: start == null ? null : 10),
        );
      case 7:
        add(
          KeptLineDraft(
            random.nextBool()
                ? randomKeptLine(random)
                : 'link A: Page @ https://example.org',
          ),
        );
      case _:
        final mark = random.nextInt(6);
        add(
          MessageDraft(
            from: pick(random, ids),
            to: pick(random, ids),
            text: nastyText(random),
            kind: pick(random, MessageKind.values),
            activates: mark == 0,
            deactivates: mark == 1,
          ),
        );
    }
  }
  while (open.isNotEmpty) {
    open.removeLast();
    add(const BlockEndDraft());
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
      return diagramSignature(MermaidFlowchart(_expectedChart(draft)))!;
    case SequenceDraft():
      return diagramSignature(MermaidSequence(_expectedSequence(draft)))!;
  }
  throw ArgumentError.value(draft);
}

Flowchart _expectedChart(FlowchartDraft draft) {
  final looks = FlowLooks();
  void read({required bool leading}) {
    for (final look in draft.looks) {
      if (look.leading != leading) continue;
      switch (look) {
        case ClassDefDraft():
          looks.classDef('${look.names.join(',')} ${look.look}', 1);
        case ClassUseDraft():
          looks.assign('${look.ids.join(',')} ${look.classes.join(',')}', 1);
        case StyleDraft():
          looks.style('${look.id} ${look.look}', 1);
      }
    }
  }

  read(leading: true);
  for (final step in draft.steps) {
    if (step.className case final name?) looks.add(step.id, name);
  }
  read(leading: false);
  FlowDirection? running(FlowchartDirection? direction) => switch (direction) {
    null => null,
    FlowchartDirection.down => FlowDirection.topDown,
    FlowchartDirection.right => FlowDirection.leftRight,
    FlowchartDirection.up => FlowDirection.bottomUp,
    FlowchartDirection.left => FlowDirection.rightLeft,
  };
  // A subgraph is listed as it closes, so those inside come first.
  final closing = <GroupDraft>[];
  void close(String? parent) {
    for (final group in draft.groups) {
      if (group.parent != parent) continue;
      close(group.id);
      closing.add(group);
    }
  }

  close(null);
  return Flowchart(
    direction: running(draft.direction)!,
    looks: looks,
    skipped: [
      for (final (i, arrow) in draft.arrows.indexed)
        for (final look in arrow.looks) 'linkStyle $i $look',
    ],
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
            StepShape.flag => FlowNodeShape.asymmetric,
            final shape => FlowNodeShape.values.byName(shape.name),
          },
          style: looks.node(step.id),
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
    subgraphs: [
      for (final group in closing)
        FlowSubgraph(
          id: group.id,
          title: group.title.isEmpty ? group.id : _html(group.title),
          nodeIds: [
            for (final step in draft.steps)
              if (draft.groupsIn(group.id).contains(step.group)) step.id,
          ],
          direction: running(group.direction),
          parent: group.parent,
          style: looks.subgraph(group.id),
        ),
    ],
  );
}

SequenceDiagram _expectedSequence(SequenceDraft draft) {
  final rows = draft.items.iterator;
  final skipped = <String>[];
  // The items up to the row that ends them, which is left in the iterator.
  List<SequenceItem> items() {
    final read = <SequenceItem>[];
    while (rows.moveNext()) {
      switch (rows.current) {
        case BlockEndDraft() || SectionDraft():
          return read;
        case BlockDraft(kind: BlockKind.rect, :final label):
          read.add(SequenceShade(colorText: label, items: items()));
        case BlockDraft(:final kind, :final label):
          final sections = [
            SequenceSection(label: _html(label), items: items()),
          ];
          for (
            var row = rows.current;
            row is SectionDraft;
            row = rows.current
          ) {
            sections.add(
              SequenceSection(label: _html(row.label), items: items()),
            );
          }
          read.add(
            SequenceBlock(
              kind: SequenceBlockKind.values.byName(kind.name),
              sections: sections,
            ),
          );
        case final MessageDraft item:
          read.add(
            SequenceMessage(
              from: item.from,
              to: item.to,
              text: _html(item.text),
              dashed: item.kind.arrow.contains('--'),
              activates: item.activates,
              deactivates: item.deactivates,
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
          );
        case final NoteDraft item:
          read.add(
            SequenceNote(
              placement: switch (item.placement) {
                NotePlacement.leftOf => SequenceNotePlacement.leftOf,
                NotePlacement.rightOf => SequenceNotePlacement.rightOf,
                NotePlacement.over => SequenceNotePlacement.over,
              },
              participants: item.participants,
              text: _html(item.text),
            ),
          );
        case ActivationDraft(:final participant, :final active):
          read.add(
            SequenceActivation(participant: participant, active: active),
          );
        case AutonumberDraft(:final start, :final step, :final visible):
          read.add(
            SequenceNumbering(start: start, step: step, visible: visible),
          );
        case KeptLineDraft(:final text):
          if (!text.startsWith('%%')) skipped.add(text);
      }
    }
    return read;
  }

  final places = [for (final box in draft.boxes) box.id];
  return SequenceDiagram(
    items: items(),
    skipped: skipped,
    boxes: [
      for (final box in draft.boxes)
        SequenceBox(title: _html(box.title), colorText: box.colour),
    ],
    participants: [
      for (final p in draft.participants)
        SequenceParticipant(
          id: p.id,
          label: p.label.isEmpty ? p.id : _html(p.label),
          isActor: p.kind == ParticipantKind.actor,
          box: p.box == null ? null : places.indexOf(p.box!),
        ),
    ],
  );
}
