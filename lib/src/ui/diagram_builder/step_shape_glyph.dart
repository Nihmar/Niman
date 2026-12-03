import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows [shape] by.
String stepShapeLabel(StepShape shape) => switch (shape) {
  StepShape.box => AppStrings.diagramBuilderShapeBox,
  StepShape.rounded => AppStrings.diagramBuilderShapeRounded,
  StepShape.pill => AppStrings.diagramBuilderShapePill,
  StepShape.choice => AppStrings.diagramBuilderShapeChoice,
  StepShape.circle => AppStrings.diagramBuilderShapeCircle,
};

/// A small outline of a step's shape (#1415), drawn in [color].
final class StepShapeGlyph extends StatelessWidget {
  /// The glyph of [shape].
  const new({required this.shape, required this.color, super.key});

  /// Which shape.
  final StepShape shape;

  /// The line's colour.
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(26, 20),
      painter: _GlyphPainter(shape, color),
    ),
  );
}

final class _GlyphPainter extends CustomPainter {
  const new(this.shape, this.color);

  final StepShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final box = (Offset.zero & size).deflate(1.5);
    switch (shape) {
      case StepShape.box:
        canvas.drawRect(box, paint);
      case StepShape.rounded:
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(4)),
          paint,
        );
      case StepShape.pill:
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, Radius.circular(box.height / 2)),
          paint,
        );
      case StepShape.choice:
        canvas.drawPath(
          Path()
            ..moveTo(box.center.dx, box.top)
            ..lineTo(box.right, box.center.dy)
            ..lineTo(box.center.dx, box.bottom)
            ..lineTo(box.left, box.center.dy)
            ..close(),
          paint,
        );
      case StepShape.circle:
        canvas.drawCircle(box.center, box.height / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.color != color;
}
