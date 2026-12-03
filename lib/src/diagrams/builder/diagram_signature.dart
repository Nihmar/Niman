/// What a parsed diagram says, as one string (#1415): the fields the
/// builder models, so two diagrams can be compared by what they draw.
library;

import 'dart:convert';

import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';
import 'package:niman/src/diagrams/sequence_model.dart';

/// The signature of a flowchart, sequence or pie that [diagram] is, and null
/// for any other kind.
///
/// It lists what the builder writes and reads — direction, steps (id,
/// label, shape), arrows (ends, label, line); participants and their
/// order, messages, notes and blocks; title, `showData`, slices — and
/// whether a node or a box carries a style or a subgraph, which it does
/// not model.
String? diagramSignature(MermaidDiagram diagram) => switch (diagram) {
  MermaidFlowchart(:final chart) => jsonEncode(_flowchart(chart)),
  MermaidSequence(:final sequence) => jsonEncode(_sequence(sequence)),
  MermaidPie(:final pie) => jsonEncode({
    'kind': 'pie',
    'title': pie.title,
    'showData': pie.showData,
    'slices': [
      for (final slice in pie.slices) [slice.label, slice.value],
    ],
  }),
  _ => null,
};

Map<String, Object?> _flowchart(Flowchart chart) => {
  'kind': 'flowchart',
  'direction': chart.direction.name,
  'nodes': [
    for (final node in chart.nodes)
      [node.id, node.label, node.shape.name, node.style != null],
  ],
  'edges': [
    for (final edge in chart.edges)
      [
        edge.from,
        edge.to,
        edge.label,
        edge.style.name,
        edge.start.name,
        edge.end.name,
        edge.startLabel,
        edge.endLabel,
      ],
  ],
  'subgraphs': chart.subgraphs.length,
};

Map<String, Object?> _sequence(SequenceDiagram diagram) => {
  'kind': 'sequence',
  'participants': [
    for (final p in diagram.participants) [p.id, p.label],
  ],
  'items': _items(diagram.items),
};

List<Object?> _items(List<SequenceItem> items) => [
  for (final item in items)
    switch (item) {
      SequenceMessage() => [
        'message',
        item.from,
        item.to,
        item.text,
        item.dashed,
        item.twoWay,
        item.arrow.name,
      ],
      SequenceNote() => [
        'note',
        item.placement.name,
        item.participants,
        item.text,
      ],
      SequenceBlock() => [
        'block',
        item.kind.name,
        [
          for (final section in item.sections)
            [section.label, _items(section.items)],
        ],
      ],
    },
];
