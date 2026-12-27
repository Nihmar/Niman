/// Reads the body of a `mindmap` fence into a [MindMapDraft] (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/mindmap_parser.dart';

/// Reads [body], whose [lines] start, past those kept, with the `mindmap`
/// header.
///
/// How deep a topic is, the drawing parser says: indentation is measured
/// once. An `::icon(…)`, a `:::class` on a line of its own and a comment are
/// kept after the topic they follow.
///
/// Throws a [DraftUnsupported] for what a [MindMapDraft] does not hold.
MindMapDraft readMindMap(String body, List<BodyLine> lines) {
  final chart = parseMindmap(body);
  final parents = {for (final edge in chart.edges) edge.to: edge.from};
  final depths = <String, int>{};
  final preamble = <String>[];
  final kept = <String>[];
  final topics = <MindTopicDraft>[];
  final afterTopics = <List<String>>[];
  var last = preamble;
  var sawHeader = false;
  for (final line in lines) {
    if (line.kept) {
      last.add(line.text);
    } else if (!sawHeader) {
      if (line.text.toLowerCase() != 'mindmap') {
        throw DraftUnsupported(
          line.number,
          DraftIssue.unknownStatement,
          line.text,
        );
      }
      sawHeader = true;
      last = kept;
    } else if (line.text.startsWith('::')) {
      last.add(line.text);
    } else {
      final node = chart.nodes[topics.length];
      final parent = parents[node.id];
      final depth = depths[node.id] = parent == null ? 0 : depths[parent]! + 1;
      last = <String>[];
      afterTopics.add(last);
      topics.add(_topic(line, node, depth, last));
    }
  }
  return MindMapDraft(
    topics: List.unmodifiable(topics),
    preamble: preamble,
    kept: kept,
  );
}

MindTopicDraft _topic(
  BodyLine line,
  FlowNode node,
  int depth,
  List<String> kept,
) {
  final read = readMindmapNode(line.text);
  // A class written on the topic's own line is drawn here as its text.
  if (read.open.isEmpty && read.label.contains(':::')) {
    throw DraftUnsupported(line.number, DraftIssue.styling, line.text);
  }
  if (read.label.isEmpty) {
    throw DraftUnsupported(line.number, DraftIssue.unknownStatement, line.text);
  }
  final label = decodeMermaidEntities(read.label);
  return MindTopicDraft(
    id: node.id,
    // A blank one is how a topic with no text yet is written.
    label: label == ' ' ? '' : label,
    depth: depth,
    name: read.name,
    shape: MindShape.values.firstWhere((shape) => shape.open == read.open),
    kept: kept,
  );
}
