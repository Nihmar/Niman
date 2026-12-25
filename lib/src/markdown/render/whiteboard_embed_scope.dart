/// How a note's `![[Name.canvas]]` is drawn as the whiteboard it names
/// (#1615).
///
/// As with `TodoBlockScope`, the renderer knows the embed and nothing of
/// whiteboards. A surface with no scope shows the embed as the text it is.
library;

import 'package:flutter/widgets.dart';

/// Draws the whiteboard at an absolute path; [placeholder] stands in for one
/// that cannot be read.
typedef WhiteboardEmbedBuilder = Widget Function(
  String path,
  Widget placeholder,
);

/// What the embeds under it draw whiteboards with.
final class WhiteboardEmbedScope extends InheritedWidget {
  /// A scope over [child] drawing with [builder]; null draws none.
  const new({required this.builder, required super.child, super.key});

  /// What draws them, or null.
  final WhiteboardEmbedBuilder? builder;

  /// The builder of the nearest scope, or null; the caller is rebuilt when it
  /// changes.
  static WhiteboardEmbedBuilder? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<WhiteboardEmbedScope>()
      ?.builder;

  @override
  bool updateShouldNotify(WhiteboardEmbedScope oldWidget) =>
      builder != oldWidget.builder;
}
