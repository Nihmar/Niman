import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The arrow being drawn from a **+** handle to the pointer (#1583): dashed,
/// since it is not there yet, and the box it would reach outlined.
final class ConnectLinePainter extends CustomPainter {
  /// An arrow [from] the handle [to] the pointer, over [target].
  const new({
    required this.from,
    required this.to,
    required this.target,
    required this.color,
  });

  /// The handle's centre.
  final Offset from;

  /// Where the pointer is.
  final Offset to;

  /// The box letting go here would join, or null.
  final Rect? target;

  /// The colour of both.
  final Color color;

  static const double _dash = 7;
  static const double _gap = 5;
  static const double _head = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color;
    final box = target;
    if (box != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(4), const Radius.circular(6)),
        paint,
      );
    }
    final along = to - from;
    final length = along.distance;
    if (length == 0) return;
    final step = along / length;
    for (var at = 0.0; at < length; at += _dash + _gap) {
      canvas.drawLine(
        from + step * at,
        from + step * math.min(at + _dash, length),
        paint,
      );
    }
    final across = Offset(-step.dy, step.dx) * (_head / 2);
    final back = to - step * _head;
    canvas.drawPath(
      Path()..addPolygon([to, back + across, back - across], true),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(ConnectLinePainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.target != target ||
      oldDelegate.color != color;
}
