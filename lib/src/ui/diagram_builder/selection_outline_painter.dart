import 'package:flutter/material.dart';

/// Outlines a box of the drawing, over it, in the primary colour.
final class SelectionOutlinePainter extends CustomPainter {
  /// Outlines [rect] with a line [width] thick, in [color].
  const new({required this.rect, required this.color, required this.width});

  /// The box, or null for none.
  final Rect? rect;

  /// The line's colour.
  final Color color;

  /// The line's width, already allowed for the preview's scale.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final box = rect;
    if (box == null) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box.inflate(width * 1.5),
        Radius.circular(width * 2),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(SelectionOutlinePainter oldDelegate) =>
      oldDelegate.rect != rect ||
      oldDelegate.color != color ||
      oldDelegate.width != width;
}
