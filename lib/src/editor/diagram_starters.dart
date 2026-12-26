/// The starters the Diagram command drops (#1415) and the edit that drops
/// them.
///
/// Small on purpose: a writer who asks for a kind gets a diagram with the
/// shape of that kind, then edits the source. A test holds each one to the
/// engine's parser and layout.
library;

import 'package:flutter/painting.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/md_editing.dart';

/// A minimal mind map as a whole fence: a root and one child. What Insert
/// mind map drops.
const String mermaidMindMapTemplate =
    '```mermaid\n'
    'mindmap\n'
    '  root((Mind map))\n'
    '    Idea\n'
    '```';

/// What a kind starts from.
extension DiagramStarter on DiagramKind {
  /// The fence's body: the header and a few lines that show the kind's
  /// shape.
  String get starter => switch (this) {
    DiagramKind.flowchart =>
      'flowchart TD\n'
          '  A[Start] --> B{Choice}\n'
          '  B -->|Yes| C[Done]\n'
          '  B -->|No| A',
    DiagramKind.sequence =>
      'sequenceDiagram\n'
          '  Alice->>Bob: Hello\n'
          '  Bob-->>Alice: Hi!',
    DiagramKind.pie =>
      'pie title Pets\n'
          '  "Dogs" : 6\n'
          '  "Cats" : 4\n'
          '  "Fish" : 2',
    DiagramKind.gantt =>
      'gantt\n'
          '  title Plan\n'
          '  dateFormat YYYY-MM-DD\n'
          '  section Work\n'
          '  Design : a1, 2026-01-05, 5d\n'
          '  Build : after a1, 7d',
    DiagramKind.mindMap =>
      'mindmap\n'
          '  root((Mind map))\n'
          '    Idea',
    DiagramKind.timeline =>
      'timeline\n'
          '  title Milestones\n'
          '  2024 : Started\n'
          '  2025 : Grew',
    DiagramKind.classDiagram =>
      'classDiagram\n'
          '  class Animal {\n'
          '    +String name\n'
          '    +eat()\n'
          '  }\n'
          '  Animal <|-- Duck',
    DiagramKind.stateDiagram =>
      'stateDiagram-v2\n'
          '  [*] --> Idle\n'
          '  Idle --> Working : start\n'
          '  Working --> Idle : stop\n'
          '  Working --> [*]',
    DiagramKind.erDiagram =>
      'erDiagram\n'
          '  CUSTOMER ||--o{ ORDER : places\n'
          '  CUSTOMER {\n'
          '    string name\n'
          '  }',
    DiagramKind.c4 =>
      'C4Context\n'
          '  title System context\n'
          '  Person(user, "User")\n'
          '  System(app, "System", "What it does")\n'
          '  Rel(user, app, "Uses")',
    DiagramKind.requirement =>
      'requirementDiagram\n'
          '  requirement need {\n'
          '    id: 1\n'
          '    text: The system shall work\n'
          '    risk: low\n'
          '    verifymethod: test\n'
          '  }\n'
          '  element app {\n'
          '    type: system\n'
          '  }\n'
          '  app - satisfies -> need',
    DiagramKind.journey =>
      'journey\n'
          '  title My day\n'
          '  section Morning\n'
          '    Wake up: 3: Me\n'
          '    Coffee: 5: Me',
    DiagramKind.gitGraph =>
      'gitGraph\n'
          '  commit\n'
          '  branch feature\n'
          '  checkout feature\n'
          '  commit\n'
          '  checkout main\n'
          '  merge feature',
    DiagramKind.kanban =>
      'kanban\n'
          '  todo[To do]\n'
          '    task1[First task]\n'
          '  doing[Doing]\n'
          '    task2[Second task]\n'
          '  done[Done]',
    DiagramKind.quadrant =>
      'quadrantChart\n'
          '  title Priorities\n'
          '  x-axis Low effort --> High effort\n'
          '  y-axis Low value --> High value\n'
          '  quadrant-1 Do first\n'
          '  quadrant-2 Plan\n'
          '  quadrant-3 Skip\n'
          '  quadrant-4 Delegate\n'
          '  Task A: [0.3, 0.7]',
    DiagramKind.xyChart =>
      'xychart-beta\n'
          '  title "Sales"\n'
          '  x-axis [jan, feb, mar]\n'
          '  y-axis "Units" 0 --> 100\n'
          '  bar [30, 60, 45]\n'
          '  line [30, 60, 45]',
    DiagramKind.sankey =>
      'sankey-beta\n'
          '  Wages,Budget,100\n'
          '  Budget,Rent,40\n'
          '  Budget,Food,30',
    DiagramKind.block =>
      'block-beta\n'
          '  columns 3\n'
          '  A["Input"] B["Process"] C["Output"]\n'
          '  A --> B\n'
          '  B --> C',
    DiagramKind.packet =>
      'packet-beta\n'
          '  0-15: "Source port"\n'
          '  16-31: "Destination port"',
    DiagramKind.radar =>
      'radar-beta\n'
          '  axis s["Speed"], p["Power"], r["Range"]\n'
          '  curve m["Model"]{3, 4, 5}\n'
          '  max 5',
    DiagramKind.treemap =>
      'treemap-beta\n'
          '"Budget"\n'
          '    "Rent": 40\n'
          '    "Food": 30',
    DiagramKind.architecture =>
      'architecture-beta\n'
          '  group api(cloud)[API]\n'
          '  service db(database)[Database] in api\n'
          '  service server(server)[Server] in api\n'
          '  db:L -- R:server',
  };

  /// The first label of the [starter]: the text left selected after the
  /// insert, so typing replaces it.
  String get firstLabel => switch (this) {
    DiagramKind.flowchart => 'Start',
    DiagramKind.sequence => 'Hello',
    DiagramKind.pie => 'Pets',
    DiagramKind.gantt => 'Plan',
    DiagramKind.mindMap => 'Mind map',
    DiagramKind.timeline => 'Milestones',
    DiagramKind.classDiagram => 'Animal',
    DiagramKind.stateDiagram => 'Idle',
    DiagramKind.erDiagram => 'CUSTOMER',
    DiagramKind.c4 => 'System context',
    DiagramKind.requirement => 'The system shall work',
    DiagramKind.journey => 'My day',
    DiagramKind.gitGraph => 'feature',
    DiagramKind.kanban => 'First task',
    DiagramKind.quadrant => 'Priorities',
    DiagramKind.xyChart => 'Sales',
    DiagramKind.sankey => 'Wages',
    DiagramKind.block => 'Input',
    DiagramKind.packet => 'Source port',
    DiagramKind.radar => 'Model',
    DiagramKind.treemap => 'Budget',
    DiagramKind.architecture => 'API',
  };
}

/// Inserts [kind]'s starter as a `mermaid` fence on lines of its own, as a
/// table is, with its first label selected so typing replaces it.
MarkdownEdit insertDiagramStarter({
  required String text,
  required TextSelection selection,
  required DiagramKind kind,
}) {
  final body = kind.starter.split('\n');
  final label = kind.firstLabel;
  var line = 0;
  while (line < body.length && !body[line].contains(label)) {
    line++;
  }
  final column = body[line].indexOf(label);
  final edit = insertBlock(
    text: text,
    selection: selection,
    block: <String>['```mermaid', ...body, '```'],
    // One line down: the fence's opener.
    caret: (line: line + 1, column: column),
  );
  final start = edit.selection.extentOffset;
  return MarkdownEdit(
    text: edit.text,
    selection: TextSelection(
      baseOffset: start,
      extentOffset: start + label.length,
    ),
  );
}

/// Inserts [body] as a fence called [language] on lines of its own, as a table
/// is, with the caret on the line after the closing fence: what the diagram
/// builder writes when it is done, and the view editor.
///
/// Not at the end of the closing line: in `live` the caret in a fence shows
/// its source, and what was just made would be hidden.
MarkdownEdit insertDrawnFence({
  required String text,
  required TextSelection selection,
  required String body,
  String language = 'mermaid',
}) {
  final edit = insertBlock(
    text: text,
    selection: selection,
    block: <String>['```$language', ...body.split('\n'), '```'],
  );
  var written = edit.text;
  final end = edit.selection.extentOffset;
  if (end >= written.length) written = '$written\n';
  return MarkdownEdit(
    text: written,
    selection: TextSelection.collapsed(offset: end + 1),
  );
}
