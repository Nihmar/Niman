/// What a parsed diagram says, as one string (#1415): everything the engine
/// reads, drawn or not, so two diagrams can be compared by what they draw,
/// here and in another Mermaid (#1584).
library;

import 'dart:convert';

import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/flow_node_style.dart';
import 'package:niman/src/diagrams/flow_statements.dart';
import 'package:niman/src/diagrams/gantt_model.dart';
import 'package:niman/src/diagrams/gantt_tasks.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';
import 'package:niman/src/diagrams/sequence_model.dart';
import 'package:niman/src/diagrams/timeline_model.dart';

/// The signature of [body], a fence's content: its diagram's
/// ([diagramSignature]) and the comments, directives and front matter in
/// it. Comments may be in any order: steps and participants are written
/// first, and a comment goes with its statement. Null when it is of a kind
/// with no builder.
///
/// Throws a [MermaidParseException] when the engine cannot read it.
String? bodySignature(String body) {
  final signature = diagramSignature(parseMermaid(body));
  if (signature == null) return null;
  final kept = [
    for (final line in readBodyLines(body))
      if (line.kept) line.text,
  ];
  // Of two directives the later one wins.
  bool isDirective(String line) => line.startsWith('%%{');
  return jsonEncode([
    signature,
    [...kept.where(isDirective)],
    ...[...kept.where((line) => !isDirective(line))]..sort(),
  ]);
}

/// The signature of [diagram], and null for a kind with no builder. A mind
/// map and a state diagram are flowcharts to the engine.
///
/// It lists what the builder writes and reads: a flowchart's direction,
/// nodes (id, label, shape, look, classes), edges, subgraphs, classes and
/// the statements stepped over; a sequence's participants and their boxes,
/// and all that happens, in order; a pie's title, `showData` and slices; the
/// settings and rows of a Gantt chart and of a timeline.
/// What is not drawn is in it too, such as a `stroke-dasharray` or a
/// `click`: another Mermaid may draw it.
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
  MermaidGantt(:final gantt) => jsonEncode(_gantt(gantt)),
  MermaidTimeline(:final timeline) => jsonEncode(_timeline(timeline)),
  _ => null,
};

/// A Gantt chart as written, not as it resolves: `after a` and the date it
/// comes to are two things, though they draw the same.
Map<String, Object?> _gantt(GanttChart chart) => {
  'kind': 'gantt',
  'title': chart.title,
  'dateFormat': chart.dateFormat,
  'axisFormat': chart.axisFormat,
  'excludes': [
    chart.excludes.weekends,
    [...chart.excludes.weekdays]..sort(),
    [for (final day in chart.excludes.days) day.toIso8601String()]..sort(),
  ],
  'sections': [
    for (final section in chart.sections)
      [
        section.name,
        for (final task in section.tasks)
          [
            task.label,
            task.id,
            if (task.startText case final start?)
              ganttReference(start)
            else
              null,
            ganttReference(task.endText),
            task.done,
            task.active,
            task.critical,
            task.milestone,
          ],
      ],
  ],
  'skipped': [for (final line in chart.skipped) _spaced(line)],
};

Map<String, Object?> _timeline(TimelineChart chart) => {
  'kind': 'timeline',
  'title': chart.title,
  'sections': [
    for (final section in chart.sections)
      [
        section.name,
        for (final period in section.periods) [period.label, period.events],
      ],
  ],
  'skipped': [for (final line in chart.skipped) _spaced(line)],
};

Map<String, Object?> _flowchart(Flowchart chart) {
  // A subgraph's own id is never drawn: it stands here for its place, so
  // that one no arrow could name may be given a better one.
  final place = {
    for (final (i, subgraph) in chart.subgraphs.indexed) subgraph.id: '#$i',
  };
  final nodes = {for (final node in chart.nodes) node.id};
  final order = {for (final (i, node) in chart.nodes.indexed) node.id: i};
  String end(String id) => nodes.contains(id) ? id : place[id] ?? id;
  final looks = chart.looks;
  final edgeLooks = <int, List<String>>{};
  // What is said of an edge by its place goes with the edge; what is said
  // of a node by its id may stand anywhere, those of one node in order.
  final skipped = <String>[];
  for (final line in chart.skipped) {
    final style = readFlowLinkStyle(line);
    if (style == null || style.edges.isEmpty) {
      skipped.add(_spaced(line));
      continue;
    }
    for (final edge in style.edges) {
      (edgeLooks[edge] ??= []).add(style.look);
    }
  }
  List<String> classes(String id) => [
    ...{...?looks?.classesOf(id)},
  ];
  return {
    'kind': 'flowchart',
    'direction': chart.direction.name,
    'nodes': [
      for (final node in chart.nodes)
        [
          node.id,
          _broken(node.label),
          node.shape.name,
          _look(node.style),
          classes(node.id),
        ],
    ],
    'edges': [
      for (final (i, edge) in chart.edges.indexed)
        [
          end(edge.from),
          end(edge.to),
          edge.label,
          edge.style.name,
          edge.start.name,
          edge.end.name,
          edge.startLabel,
          edge.endLabel,
          edgeLooks[i],
        ],
    ],
    'subgraphs': [
      for (final subgraph in chart.subgraphs)
        [
          _broken(subgraph.title),
          // The layout takes them as a set.
          [...subgraph.nodeIds]
            ..sort((a, b) => _compare(order[a] ?? -1, order[b] ?? -1, a, b)),
          subgraph.direction?.name,
          place[subgraph.parent],
          _look(subgraph.style),
          classes(subgraph.id),
        ],
    ],
    'classes': [
      for (final name in [...?looks?.classes.keys]..sort())
        [name, _look(looks!.classes[name])],
    ],
    'named': [
      for (final id in [...?looks?.named]..sort())
        if (!nodes.contains(id) && !place.containsKey(id)) id,
    ],
    'skipped': _bySubject(skipped),
    'unmet': _bySubject(chart.unmet),
  };
}

/// [label] with every line break written the one way: they draw the same.
String _broken(String label) => label.replaceAll('\n', '<br/>');

int _compare(int a, int b, String first, String second) =>
    a == b ? first.compareTo(second) : a.compareTo(b);

/// The statements about the whole diagram, of which the last wins.
final RegExp _texts = RegExp(
  r'^(?:title|accTitle|accDescr)\b',
  caseSensitive: false,
);

/// The statements [lines], those about one thing together and in order:
/// they may stand anywhere.
List<String> _bySubject(List<String> lines) {
  String subject(String line) =>
      _texts.hasMatch(line) ? '' : line.split(' ').elementAtOrNull(1) ?? '';
  final places = [for (final (i, line) in lines.indexed) (subject(line), i)]
    ..sort((a, b) => a.$1 == b.$1 ? a.$2 - b.$2 : a.$1.compareTo(b.$1));
  return [for (final (_, i) in places) lines[i]];
}

Object? _look(FlowNodeStyle? style) => style == null
    ? null
    : [
        style.fill?.toARGB32(),
        style.stroke?.toARGB32(),
        style.strokeWidth,
        style.color?.toARGB32(),
        for (final name in [...style.undrawn.keys]..sort())
          '$name:${_spaced(style.undrawn[name]!)}',
      ];

Map<String, Object?> _sequence(SequenceDiagram diagram) {
  // A box is where its participants are, so they say the order.
  final boxes = {
    for (final p in diagram.participants) ?p.box,
    for (var i = 0; i < diagram.boxes.length; i++) i,
  }.toList();
  return {
    'kind': 'sequence',
    'participants': [
      for (final p in diagram.participants)
        [
          p.id,
          p.label,
          p.isActor,
          if (p.box == null) null else boxes.indexOf(p.box!),
        ],
    ],
    'boxes': [
      for (final box in [for (final i in boxes) diagram.boxes[i]])
        [
          box.title,
          // The same as none, but for a title that would be read as one.
          if (box.colorText?.toLowerCase() == 'transparent')
            null
          else
            _colour(box.colorText),
        ],
    ],
    'items': _items(diagram.items),
    'skipped': _bySubject([for (final line in diagram.skipped) _spaced(line)]),
    'unmet': _bySubject(diagram.unmet),
  };
}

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
        item.activates,
        item.deactivates,
      ],
      SequenceNote() => [
        'note',
        item.placement.name,
        item.participants,
        item.text,
      ],
      SequenceActivation() => ['activation', item.participant, item.active],
      SequenceNumbering() => ['number', item.start, item.step, item.visible],
      SequenceShade() => ['shade', _colour(item.colorText), _items(item.items)],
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

String? _colour(String? text) => text == null ? null : _spaced(text);

/// [text] with every run of spaces made one.
String _spaced(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');
