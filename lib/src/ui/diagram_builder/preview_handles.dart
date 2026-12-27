import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';

/// What the preview offers on the selected step or participant (#1415): the
/// **+** handles, of which the one after it is also dragged to another one
/// to join them (#1583).
final class PreviewHandles {
  /// Handles for a drawing that runs [direction].
  const new({
    required this.direction,
    required this.afterLabel,
    required this.onAfter,
    required this.onConnect,
    required this.carries,
    required this.canConnect,
    this.onBeside,
    this.canBeside,
    this.besideLabel,
  });

  /// Which way the drawing runs, which says where the handles stand.
  final FlowchartDirection direction;

  /// What the handle after it is called.
  final String afterLabel;

  /// Adds one joined after the one with the id.
  final ValueChanged<String> onAfter;

  /// Joins the first to the second.
  final void Function(String from, String to) onConnect;

  /// Whether the one with the id has handles.
  final bool Function(String id) carries;

  /// Whether the first may be joined to the second.
  final bool Function(String from, String to) canConnect;

  /// Adds one beside the one with the id, or null where the kind has no
  /// such thing.
  final ValueChanged<String>? onBeside;

  /// What the handle beside it is called, or null for a step's.
  final String? besideLabel;

  /// Whether the one with the id has a place to add beside it.
  final bool Function(String id)? canBeside;
}
