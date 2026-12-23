import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';

/// Outlines the selected part of the drawing, over it, in the primary
/// colour: round its box, or along its line.
final class SelectionOutlinePainter extends CustomPainter {
  /// Outlines [target] with a line [width] thick, in [color].
  const new({required this.target, required this.color, required this.width});

  /// The selected part, or null for none.
  final DraftTarget? target;

  /// The line's colour.
  final Color color;

  /// The line's width, already allowed for the preview's scale.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final target = this.target;
    if (target == null) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    if (target.line.isNotEmpty) {
      canvas.drawPath(Path()..addPolygon(target.line, false), paint);
      if (target.rect.isEmpty) return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        target.rect.inflate(width * 1.5),
        Radius.circular(width * 2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(SelectionOutlinePainter oldDelegate) =>
      !identical(oldDelegate.target, target) ||
      oldDelegate.color != color ||
      oldDelegate.width != width;
}
