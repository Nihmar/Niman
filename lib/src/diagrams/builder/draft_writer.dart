/// Writes any draft as Mermaid (#1415).
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_writer.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/gantt_writer.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_writer.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/pie_writer.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_writer.dart';
import 'package:niman/src/diagrams/builder/state_writer.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_writer.dart';

/// The body of the ```` ```mermaid ```` fence for [draft], header line
/// first, with no line ending after the last line.
///
/// The one canonical form: whatever the draft was read from, it is written
/// the same way, and reading it back gives an equal draft.
String writeDraft(DiagramDraft draft) => switch (draft) {
  PieDraft() => writePie(draft),
  FlowchartDraft(isState: true) => writeStateDiagram(draft),
  FlowchartDraft() => writeFlowchart(draft),
  SequenceDraft() => writeSequence(draft),
  MindMapDraft() => writeMindMap(draft),
  GanttDraft() => writeGantt(draft),
  TimelineDraft() => writeTimeline(draft),
  _ => throw ArgumentError.value(draft, 'draft', 'not a builder diagram'),
};
