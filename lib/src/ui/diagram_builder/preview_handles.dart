import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';

/// What the preview offers on the selected step of a flowchart (#1415): the
/// two **+** handles.
final class PreviewHandles {
  /// Handles for a chart running [direction].
  const new({
    required this.direction,
    required this.onAfter,
    required this.onBeside,
    required this.canBeside,
  });

  /// Which way the chart runs, which says where the handles stand.
  final FlowchartDirection direction;

  /// Adds a step joined after the step with the id.
  final ValueChanged<String> onAfter;

  /// Adds a step beside the step with the id.
  final ValueChanged<String> onBeside;

  /// Whether the step with the id has a place to add beside it.
  final bool Function(String id) canBeside;
}
