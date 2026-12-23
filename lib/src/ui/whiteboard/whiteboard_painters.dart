/// The painters of a whiteboard surface (#1609): the dotted background and
/// the arrows under the cards.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_colors.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The whiteboard's ground and dotted grid.
final class WhiteboardBackgroundPainter extends CustomPainter {
  /// The ground of [surface] at [view] and [zoom], with a dot grid in [grid].
  const new({
    required this.view,
    required this.zoom,
    required this.grid,
    required this.surface,
  });

  /// The top left corner of the screen, in whiteboard units.
  final Offset view;

  /// How many screen pixels a whiteboard unit is.
  final double zoom;

  /// The colour of the dots.
  final Color grid;

  /// The colour behind everything.
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = surface);
    if (zoom < 0.3) return;
    const step = 32.0;
    final spacing = step * zoom;
    if (spacing < 8) return;
    final paint = Paint()..color = grid;
    final startX = -(view.dx * zoom) % spacing;
    final startY = -(view.dy * zoom) % spacing;
    for (var x = startX; x < size.width; x += spacing) {
      for (var y = startY; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), math.max(0.7, zoom), paint);
      }
    }
  }

  @override
  bool shouldRepaint(WhiteboardBackgroundPainter old) =>
      old.view != view ||
      old.zoom != zoom ||
      old.grid != grid ||
      old.surface != surface;
}

/// The arrows of a whiteboard, painted under the cards.
final class WhiteboardArrowsPainter extends CustomPainter {
  /// The arrows of [edges] between [nodes], at [view] and [zoom].
  const new({
    required this.edges,
    required this.nodes,
    required this.view,
    required this.zoom,
    required this.defaultColor,
    required this.labelColor,
  });

  /// The arrows to draw.
  final List<WhiteboardEdge> edges;

  /// The cards by id, where each arrow begins and ends.
  final Map<String, WhiteboardNode> nodes;

  /// The top left corner of the screen, in whiteboard units.
  final Offset view;

  /// How many screen pixels a whiteboard unit is.
  final double zoom;

  /// The colour of an arrow with none of its own.
  final Color defaultColor;

  /// The colour of an arrow's label.
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final edge in edges) {
      final from = nodes[edge.fromNode];
      final to = nodes[edge.toNode];
      if (from == null || to == null) continue;
      final a = _center(from, size);
      final b = _center(to, size);
      if (a == null || b == null) continue;
      final color = whiteboardColor(edge.color) ?? defaultColor;
      final paint = Paint()
        ..color = color
        ..strokeWidth = math.max(1.2, 1.6 * zoom)
        ..style = PaintingStyle.stroke;
      canvas.drawLine(a, b, paint);
      _arrowHead(canvas, a, b, paint);
      final label = edge.label;
      if (label != null && label.isNotEmpty && zoom >= 0.55) {
        final text = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: labelColor,
              fontSize: (12 * zoom).clamp(8, 18),
              backgroundColor: Color.alphaBlend(
                const Color(0xCCFFFFFF),
                labelColor.withValues(alpha: 0),
              ),
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();
        text.paint(
          canvas,
          (a + b) / 2 - Offset(text.width / 2, text.height / 2),
        );
        text.dispose();
      }
    }
  }

  Offset? _center(WhiteboardNode node, Size size) {
    final x = (node.x + node.width / 2 - view.dx) * zoom;
    final y = (node.y + node.height / 2 - view.dy) * zoom;
    if (x < -200 || y < -200 || x > size.width + 200 || y > size.height + 200) {
      return null;
    }
    return Offset(x, y);
  }

  void _arrowHead(Canvas canvas, Offset from, Offset to, Paint paint) {
    final direction = to - from;
    final length = direction.distance;
    if (length < 1) return;
    final unit = direction / length;
    final side = Offset(-unit.dy, unit.dx);
    const size = 8.0;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        to.dx - unit.dx * size * 1.6 + side.dx * size * 0.6,
        to.dy - unit.dy * size * 1.6 + side.dy * size * 0.6,
      )
      ..lineTo(
        to.dx - unit.dx * size * 1.6 - side.dx * size * 0.6,
        to.dy - unit.dy * size * 1.6 - side.dy * size * 0.6,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = paint.color);
  }

  @override
  bool shouldRepaint(WhiteboardArrowsPainter old) =>
      old.edges != edges ||
      old.nodes != nodes ||
      old.view != view ||
      old.zoom != zoom ||
      old.defaultColor != defaultColor ||
      old.labelColor != labelColor;
}
