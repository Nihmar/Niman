import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows [shape] by.
String stepShapeLabel(StepShape shape) => switch (shape) {
  StepShape.box => AppStrings.diagramBuilderShapeBox,
  StepShape.rounded => AppStrings.diagramBuilderShapeRounded,
  StepShape.pill => AppStrings.diagramBuilderShapePill,
  StepShape.choice => AppStrings.diagramBuilderShapeChoice,
  StepShape.circle => AppStrings.diagramBuilderShapeCircle,
  StepShape.doubleCircle => AppStrings.diagramBuilderShapeDoubleCircle,
  StepShape.subroutine => AppStrings.diagramBuilderShapeSubroutine,
  StepShape.database => AppStrings.diagramBuilderShapeDatabase,
  StepShape.hexagon => AppStrings.diagramBuilderShapeHexagon,
  StepShape.flag => AppStrings.diagramBuilderShapeFlag,
  StepShape.parallelogram => AppStrings.diagramBuilderShapeParallelogram,
  StepShape.parallelogramAlt => AppStrings.diagramBuilderShapeParallelogramAlt,
  StepShape.trapezoid => AppStrings.diagramBuilderShapeTrapezoid,
  StepShape.trapezoidAlt => AppStrings.diagramBuilderShapeTrapezoidAlt,
  StepShape.start => AppStrings.diagramBuilderShapeStart,
  StepShape.end => AppStrings.diagramBuilderShapeEnd,
  StepShape.fork || StepShape.join => AppStrings.diagramBuilderShapeFork,
  StepShape.note => AppStrings.diagramBuilderAddNote,
};

/// What a [shape] is in a state diagram, a rounded box being any state.
String stateShapeLabel(StepShape shape) => shape == StepShape.rounded
    ? AppStrings.diagramBuilderAddState
    : stepShapeLabel(shape);

/// What the step or the group [id] of [chart] is called in the forms: a
/// start and an end by what they are, and by the group they are of.
String stepName(FlowchartDraft chart, String id) => switch (chart.step(id)) {
  StepDraft(:final shape, :final group)
      when shape == StepShape.start || shape == StepShape.end =>
    [
      stepShapeLabel(shape),
      if (group != null) ?chart.shownNameOf(group),
    ].join(' · '),
  _ => chart.shownNameOf(id) ?? id,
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
    const slant = 5.0;
    void polygon(List<Offset> corners) =>
        canvas.drawPath(Path()..addPolygon(corners, true), paint);
    // The box with its corners taken in by so much.
    void slanted({
      double topLeft = 0,
      double topRight = 0,
      double bottomLeft = 0,
      double bottomRight = 0,
    }) => polygon([
      box.topLeft.translate(topLeft, 0),
      box.topRight.translate(-topRight, 0),
      box.bottomRight.translate(-bottomRight, 0),
      box.bottomLeft.translate(bottomLeft, 0),
    ]);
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
        polygon([
          box.topCenter,
          box.centerRight,
          box.bottomCenter,
          box.centerLeft,
        ]);
      case StepShape.circle:
        canvas.drawCircle(box.center, box.height / 2, paint);
      case StepShape.doubleCircle:
        canvas
          ..drawCircle(box.center, box.height / 2, paint)
          ..drawCircle(box.center, box.height / 2 - 3, paint);
      case StepShape.subroutine:
        canvas
          ..drawRect(box, paint)
          ..drawLine(
            box.topLeft.translate(4, 0),
            box.bottomLeft.translate(4, 0),
            paint,
          )
          ..drawLine(
            box.topRight.translate(-4, 0),
            box.bottomRight.translate(-4, 0),
            paint,
          );
      case StepShape.database:
        final lid = Rect.fromLTWH(box.left + 3, box.top, box.width - 6, 5);
        final foot = lid.shift(Offset(0, box.height - lid.height));
        canvas
          ..drawOval(lid, paint)
          ..drawLine(lid.centerLeft, foot.centerLeft, paint)
          ..drawLine(lid.centerRight, foot.centerRight, paint)
          ..drawArc(foot, 0, pi, false, paint);
      case StepShape.hexagon:
        polygon([
          box.topLeft.translate(slant, 0),
          box.topRight.translate(-slant, 0),
          box.centerRight,
          box.bottomRight.translate(-slant, 0),
          box.bottomLeft.translate(slant, 0),
          box.centerLeft,
        ]);
      case StepShape.flag:
        polygon([
          box.topLeft,
          box.topRight,
          box.bottomRight,
          box.bottomLeft,
          box.centerLeft.translate(slant, 0),
        ]);
      case StepShape.parallelogram:
        slanted(topLeft: slant, bottomRight: slant);
      case StepShape.parallelogramAlt:
        slanted(topRight: slant, bottomLeft: slant);
      case StepShape.trapezoid:
        slanted(topLeft: slant, topRight: slant);
      case StepShape.trapezoidAlt:
        slanted(bottomLeft: slant, bottomRight: slant);
      case StepShape.start:
        canvas.drawCircle(box.center, 6, Paint()..color = color);
      case StepShape.end:
        canvas
          ..drawCircle(box.center, box.height / 2, paint)
          ..drawCircle(box.center, 4, Paint()..color = color);
      case StepShape.fork || StepShape.join:
        canvas.drawRect(
          Rect.fromCenter(center: box.center, width: box.width, height: 5),
          Paint()..color = color,
        );
      case StepShape.note:
        polygon([
          box.topLeft,
          box.topRight.translate(-slant, 0),
          box.topRight.translate(0, slant),
          box.bottomRight,
          box.bottomLeft,
        ]);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.color != color;
}
