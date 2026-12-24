/// The arrows of a whiteboard, over its groups and under its cards (#1610).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';

/// Paints the arrows whose box is in view, following the cards while they are
/// dragged.
final class WhiteboardArrowsPainter extends CustomPainter {
  /// The arrows of [scene], the one named [selected] standing out.
  new({
    required this.scene,
    required this.viewport,
    required this.preview,
    required this.labels,
    required this.scheme,
    required this.labelStyle,
    required this.direction,
    this.selected,
  }) : super(repaint: Listenable.merge([viewport, preview]));

  /// Whose arrows are drawn.
  final WhiteboardScene scene;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// Where a gesture has the cards.
  final WhiteboardPreview preview;

  /// The labels already laid out.
  final WhiteboardLabels labels;

  /// The theme's colours.
  final ColorScheme scheme;

  /// How a label is written.
  final TextStyle labelStyle;

  /// Which way it runs.
  final TextDirection direction;

  /// The id of the selected arrow, or null.
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = viewport.world;
    final zoom = viewport.zoom;
    // Never thinner than a pixel, however far.
    final width = math.max(2, 1.2 / zoom).toDouble();
    final visible = <(WhiteboardArrow, WhiteboardArrowShape)>[
      for (final arrow in scene.arrows)
        if (shapeOf(arrow) case final shape when shape.bounds.overlaps(shown))
          (arrow, shape),
    ];
    if (visible.isEmpty) return;
    canvas
      ..save()
      ..scale(zoom)
      ..translate(-viewport.place.dx, -viewport.place.dy);
    for (final (arrow, shape) in visible) {
      final picked = arrow.edge.id == selected;
      final color = picked
          ? scheme.primary
          : whiteboardColor(arrow.edge.color) ?? scheme.outline;
      if (picked) {
        canvas.drawPath(
          shape.line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width * 4
            ..color = scheme.primary.withValues(alpha: 0.25),
        );
      }
      canvas
        ..drawPath(
          shape.line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = picked ? width * 1.4 : width
            ..color = color,
        )
        ..drawPath(shape.heads, Paint()..color = color);
    }
    if (viewport.distance != WhiteboardDistance.far) {
      for (final (arrow, shape) in visible) {
        _label(canvas, arrow.edge.label ?? '', shape, shown);
      }
    }
    canvas.restore();
  }

  /// The line of [arrow] now: from where a gesture has its cards.
  WhiteboardArrowShape shapeOf(WhiteboardArrow arrow) =>
      preview.touches(arrow.from.id) || preview.touches(arrow.to.id)
      ? WhiteboardArrowShape.between(
          arrow.edge,
          preview.rectOf(arrow.from),
          preview.rectOf(arrow.to),
        )
      : arrow.shape;

  void _label(
    Canvas canvas,
    String label,
    WhiteboardArrowShape shape,
    Rect shown,
  ) {
    if (label.isEmpty) return;
    final at = shape.middle;
    const half = WhiteboardArrowShape.labelWidth / 2;
    if (!shown.inflate(half).contains(at)) return;
    final text = labels.of(
      label,
      labelStyle,
      direction: direction,
      width: WhiteboardArrowShape.labelWidth,
      lines: 2,
    );
    final box = Rect.fromCenter(
      center: at,
      width: text.width + 10,
      height: text.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      Paint()..color = scheme.surface,
    );
    text.paint(canvas, box.topLeft + const Offset(5, 2));
  }

  @override
  bool shouldRepaint(WhiteboardArrowsPainter old) =>
      old.scene != scene ||
      old.selected != selected ||
      old.scheme != scheme ||
      old.labelStyle != labelStyle ||
      old.direction != direction;
}
