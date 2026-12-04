/// The outline drawn round an area of a comic's page (#1420): dashed for what
/// a note annotated, solid for what a link points at. Its stroke is the
/// width it has on screen, whatever the page is zoomed to.
library;

import 'package:flutter/material.dart';

/// The colour of the marks of annotated areas and of the badge of a page's
/// annotations, the yellow of the highlighter.
const Color comicMarkColour = Color(0xFFF2B705);

/// An outline round the whole of the box it is painted in.
final class ComicOutlinePainter extends CustomPainter {
  /// An outline of [color], [stroke] logical pixels wide on screen at a zoom
  /// of [zoom]; dashed when [dashed].
  const new({
    required this.color,
    required this.zoom,
    this.stroke = 2,
    this.dashed = true,
  });

  /// The outline's colour.
  final Color color;

  /// How far the page is zoomed: the stroke and the dashes are divided by it.
  final double zoom;

  /// The stroke's width on screen.
  final double stroke;

  /// Whether the outline is dashed.
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final width = stroke / zoom;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final rect = (Offset.zero & size).deflate(width / 2);
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(3 / zoom)));
    if (!dashed) {
      canvas.drawPath(outline, paint);
      return;
    }
    final dash = 6 / zoom;
    final gap = 4 / zoom;
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash + gap) {
        canvas.drawPath(metric.extractPath(at, at + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(ComicOutlinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.zoom != zoom ||
      oldDelegate.stroke != stroke ||
      oldDelegate.dashed != dashed;
}
