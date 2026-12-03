import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The kinds of Mermaid diagram Niman draws (#1415): what the Diagram
/// command's picker lists.
///
/// The enum is the catalogue, as `ToolbarItem` is the toolbar's: what a
/// kind is called, hints at and looks like lives here, its starter text in
/// `diagram_starters.dart`. [header] is the first word of a fence of this
/// kind, which is also what holds the catalogue to the engine's own parser.
///
/// The [common] kinds come first, in the order the picker shows them.
enum DiagramKind {
  /// `flowchart`: steps and choices.
  flowchart('flowchart', Icons.schema_outlined, common: true),

  /// `sequenceDiagram`: messages in turn.
  sequence('sequenceDiagram', Icons.compare_arrows, common: true),

  /// `pie`: shares of a whole.
  pie('pie', Icons.pie_chart_outline, common: true),

  /// `gantt`: tasks on dates.
  gantt('gantt', Icons.view_timeline_outlined, common: true),

  /// `mindmap`: ideas round a root.
  mindMap('mindmap', Icons.account_tree_outlined, common: true),

  /// `timeline`: events in order.
  timeline('timeline', Icons.timeline, common: true),

  /// `classDiagram`: types and their relations.
  classDiagram('classDiagram', Icons.class_outlined, common: true),

  /// `stateDiagram-v2`: states and the moves between them.
  stateDiagram('stateDiagram-v2', Icons.change_circle_outlined, common: true),

  /// `erDiagram`: entities and their relationships.
  erDiagram('erDiagram', Icons.dataset_linked_outlined),

  /// `C4Context`: people and systems.
  c4('C4Context', Icons.layers_outlined),

  /// `requirementDiagram`: requirements and what satisfies them.
  requirement('requirementDiagram', Icons.fact_check_outlined),

  /// `journey`: how each step of a task went.
  journey('journey', Icons.route_outlined),

  /// `gitGraph`: branches and commits.
  gitGraph('gitGraph', Icons.fork_right),

  /// `kanban`: columns of cards.
  kanban('kanban', Icons.view_kanban_outlined),

  /// `quadrantChart`: points on two axes.
  quadrant('quadrantChart', Icons.scatter_plot_outlined),

  /// `xychart-beta`: bars and lines over categories.
  xyChart('xychart-beta', Icons.stacked_line_chart),

  /// `sankey-beta`: flows between nodes.
  sankey('sankey-beta', Icons.waterfall_chart),

  /// `block-beta`: blocks in a grid.
  block('block-beta', Icons.view_module_outlined),

  /// `packet-beta`: the fields of a packet by their bits.
  packet('packet-beta', Icons.view_week_outlined),

  /// `radar-beta`: curves over axes.
  radar('radar-beta', Icons.radar),

  /// `treemap-beta`: a tree as rectangles of a size each.
  treemap('treemap-beta', Icons.space_dashboard_outlined),

  /// `architecture-beta`: services in groups, joined by edges.
  architecture('architecture-beta', Icons.cloud_outlined);

  new(this.header, this.icon, {this.common = false});

  /// The word a fence of this kind opens with, in the spelling the starter
  /// uses.
  final String header;

  /// The kind's outline icon.
  final IconData icon;

  /// Whether the picker shows the kind before the full list.
  final bool common;

  /// The kinds the picker shows first, in order.
  static List<DiagramKind> get commonKinds => [
    for (final kind in values)
      if (kind.common) kind,
  ];

  /// The kind's name, in the app's language.
  String get label => switch (this) {
    DiagramKind.flowchart => AppStrings.diagramKindFlowchart,
    DiagramKind.sequence => AppStrings.diagramKindSequence,
    DiagramKind.pie => AppStrings.diagramKindPie,
    DiagramKind.gantt => AppStrings.diagramKindGantt,
    DiagramKind.mindMap => AppStrings.diagramKindMindMap,
    DiagramKind.timeline => AppStrings.diagramKindTimeline,
    DiagramKind.classDiagram => AppStrings.diagramKindClass,
    DiagramKind.stateDiagram => AppStrings.diagramKindState,
    DiagramKind.erDiagram => AppStrings.diagramKindEr,
    DiagramKind.c4 => AppStrings.diagramKindC4,
    DiagramKind.requirement => AppStrings.diagramKindRequirement,
    DiagramKind.journey => AppStrings.diagramKindJourney,
    DiagramKind.gitGraph => AppStrings.diagramKindGitGraph,
    DiagramKind.kanban => AppStrings.diagramKindKanban,
    DiagramKind.quadrant => AppStrings.diagramKindQuadrant,
    DiagramKind.xyChart => AppStrings.diagramKindXyChart,
    DiagramKind.sankey => AppStrings.diagramKindSankey,
    DiagramKind.block => AppStrings.diagramKindBlock,
    DiagramKind.packet => AppStrings.diagramKindPacket,
    DiagramKind.radar => AppStrings.diagramKindRadar,
    DiagramKind.treemap => AppStrings.diagramKindTreemap,
    DiagramKind.architecture => AppStrings.diagramKindArchitecture,
  };

  /// One line on what the kind is for, under its name.
  String get hint => switch (this) {
    DiagramKind.flowchart => AppStrings.diagramHintFlowchart,
    DiagramKind.sequence => AppStrings.diagramHintSequence,
    DiagramKind.pie => AppStrings.diagramHintPie,
    DiagramKind.gantt => AppStrings.diagramHintGantt,
    DiagramKind.mindMap => AppStrings.diagramHintMindMap,
    DiagramKind.timeline => AppStrings.diagramHintTimeline,
    DiagramKind.classDiagram => AppStrings.diagramHintClass,
    DiagramKind.stateDiagram => AppStrings.diagramHintState,
    DiagramKind.erDiagram => AppStrings.diagramHintEr,
    DiagramKind.c4 => AppStrings.diagramHintC4,
    DiagramKind.requirement => AppStrings.diagramHintRequirement,
    DiagramKind.journey => AppStrings.diagramHintJourney,
    DiagramKind.gitGraph => AppStrings.diagramHintGitGraph,
    DiagramKind.kanban => AppStrings.diagramHintKanban,
    DiagramKind.quadrant => AppStrings.diagramHintQuadrant,
    DiagramKind.xyChart => AppStrings.diagramHintXyChart,
    DiagramKind.sankey => AppStrings.diagramHintSankey,
    DiagramKind.block => AppStrings.diagramHintBlock,
    DiagramKind.packet => AppStrings.diagramHintPacket,
    DiagramKind.radar => AppStrings.diagramHintRadar,
    DiagramKind.treemap => AppStrings.diagramHintTreemap,
    DiagramKind.architecture => AppStrings.diagramHintArchitecture,
  };
}
