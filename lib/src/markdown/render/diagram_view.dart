/// A Mermaid fence drawn as a diagram in the read view (#530).
///
/// The block is still a fenced code block; this is the branch that draws it
/// when its language is `mermaid`. A source that does not parse is shown as
/// code, with the offending line underlined and the message under it, so a
/// syntax error is a note the reader can fix, not a blank block.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/diagram_header.dart';
import 'package:niman/src/diagrams/diagram_cache.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/markdown/render/diagram_edit_scope.dart';
import 'package:niman/src/markdown/render/diagram_full_screen.dart';
import 'package:niman/src/markdown/render/diagram_save_button.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/strings.dart' show AppStrings;

/// Draws one diagram block, or its source when it does not parse.
final class BlockDiagramView extends StatelessWidget {
  /// Creates a view of [source] (the fence's content).
  const new({
    required this.source,
    required this.theme,
    this.onTapSource,
    this.fullScreen = true,
    this.fenceLine,
    super.key,
  });

  /// The diagram's Mermaid source, the fence lines stripped.
  final String source;

  /// The typography and colours it is drawn with.
  final MarkdownTheme theme;

  /// Called with a line of the diagram's own source (1-based) to show the
  /// source again: the whole diagram on a tap, the offending line on an
  /// error.
  final void Function(int line)? onTapSource;

  /// Whether the diagram carries its buttons — the one that opens it alone,
  /// and Edit and Save as image where the note offers them; an export draws
  /// it without.
  final bool fullScreen;

  /// The 0-based line of the note this block's fence opens on, or null when
  /// it is not known: with it, and a `DiagramEditScope` above, a pie, a
  /// flowchart or a sequence carries an Edit button (#1415).
  final int? fenceLine;

  /// The style the diagram is drawn with, from the note's theme.
  DiagramStyle styleFor(BuildContext context) => DiagramStyle(
    fontSize: theme.body.fontSize ?? 14,
    fontFamily: theme.body.fontFamily,
    palette: DiagramPalette.of(Theme.of(context).brightness),
  );

  @override
  Widget build(BuildContext context) {
    final style = styleFor(context);
    final result = diagramCache.resolve(source, style);
    return switch (result) {
      DiagramReady(:final drawing) => _diagram(context, drawing, style),
      DiagramFailed(:final error) => _error(context, error),
    };
  }

  Widget _diagram(
    BuildContext context,
    DiagramDrawing drawing,
    DiagramStyle style,
  ) {
    // A diagram wider than the pane is shrunk to fit it, never cut: the
    // full screen view is where it is read at its own size.
    final canvas = GestureDetector(
      onTap: onTapSource == null ? null : () => onTapSource!(1),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: CustomPaint(
          size: drawing.size,
          painter: DiagramPainter(drawing: drawing, style: style),
        ),
      ),
    );
    // The button keeps the block's top right corner, wherever the diagram
    // stands: on the diagram's own, a narrow one put it mid-page. It is laid
    // out in the stack, not placed over it: a stack is as tall as its tallest
    // laid-out child, so a wide, short diagram (a Gantt chart, scaled to the
    // pane's width, is a few pixels high) gets a block as tall as the button
    // is, and the button stays inside the box a tap is tested against.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.blockSpacing / 2),
      child: Stack(
        children: [
          Center(child: canvas),
          if (fullScreen)
            Align(
              alignment: Alignment.topRight,
              // Edit, the button only some kinds carry, is on the side the
              // row grows from: Save and Full screen keep their places.
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_edit(context) case final edit?)
                    IconButton(
                      key: const Key('diagram-edit'),
                      tooltip: AppStrings.diagramEdit,
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: edit,
                    ),
                  if (DiagramSaveScope.of(context) case final save?)
                    DiagramSaveButton(
                      drawing: drawing,
                      style: style,
                      source: source,
                      fenceLine: fenceLine,
                      onSave: save,
                    ),
                  IconButton(
                    key: const Key('diagram-full-screen'),
                    tooltip: AppStrings.fullScreen,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.fullscreen),
                    onPressed: () => _openFullScreen(context, drawing, style),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// What the Edit button does, or null when there is none: the note offers
  /// editing, the fence's line is known, and the diagram is one of the three
  /// kinds with a builder (the first word of its source says, no more).
  VoidCallback? _edit(BuildContext context) {
    final line = fenceLine;
    final edit = DiagramEditScope.of(context);
    if (line == null || edit == null || !sourceHasBuilder(source)) return null;
    return () => edit(line);
  }

  Widget _error(BuildContext context, MermaidParseException error) {
    final lines = source.split('\n');
    final troubled = (error.line - 1).clamp(0, lines.length - 1);
    final spans = <TextSpan>[];
    for (var i = 0; i < lines.length; i++) {
      spans.add(
        TextSpan(
          text: lines[i],
          style: i == troubled
              ? const TextStyle(decoration: TextDecoration.underline)
              : null,
        ),
      );
      if (i != lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }
    final errorColor = Theme.of(context).colorScheme.error;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.blockSpacing / 2),
      child: GestureDetector(
        onTap: onTapSource == null ? null : () => onTapSource!(error.line),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.codeBackground,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: EdgeInsets.all(theme.codePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(style: theme.code, children: spans)),
              const SizedBox(height: 6),
              Text(
                error.toString(),
                style: theme.code.copyWith(color: errorColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFullScreen(
    BuildContext context,
    DiagramDrawing drawing,
    DiagramStyle style,
  ) {
    unawaited(
      showDialog<void>(
        context: context,
        // The view is opaque and keeps to the safe area itself, so it
        // covers the whole screen rather than leaving the barrier's bars.
        useSafeArea: false,
        barrierLabel: AppStrings.diagramTitle,
        builder: (context) => DiagramFullScreen(drawing: drawing, style: style),
      ),
    );
  }
}
