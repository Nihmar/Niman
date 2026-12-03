import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';

/// What the preview offers on the selected step of a flowchart (#1415): the
/// two **+** handles.
final class PreviewHandles {
  /// Handles for a chart running [direction].
  const new({
    required this.direction,
    required this.onAfter,
    required this.onBeside,
    required this.canBeside,
  });

  /// Which way the chart runs, which says where the handles stand.
  final FlowchartDirection direction;

  /// Adds a step joined after the step with the id.
  final ValueChanged<String> onAfter;

  /// Adds a step beside the step with the id.
  final ValueChanged<String> onBeside;

  /// Whether the step with the id has a place to add beside it.
  final bool Function(String id) canBeside;
}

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

/// One round **+** handle, centred on [center] of the preview, with a 48 dp
/// target.
final class PlusHandle extends StatelessWidget {
  /// A handle named [label].
  const new({
    required this.center,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Where it stands, in the preview's own coordinates.
  final Offset center;

  /// What a screen reader calls it.
  final String label;

  /// Called on a tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: center.dx - 24,
      top: center.dy - 24,
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Tooltip(
          message: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: SizedBox.square(
                  dimension: 32,
                  child: Icon(Icons.add, size: 20, color: scheme.onPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where the two handles of a step stand, given the step's [box] on screen:
/// one on the side the chart runs towards, one on the side across it.
({Offset after, Offset beside}) handleCenters(
  Rect box,
  FlowchartDirection direction, {
  double gap = 28,
}) => switch (direction) {
  FlowchartDirection.down => (
    after: box.bottomCenter.translate(0, gap),
    beside: box.centerRight.translate(gap, 0),
  ),
  FlowchartDirection.up => (
    after: box.topCenter.translate(0, -gap),
    beside: box.centerRight.translate(gap, 0),
  ),
  FlowchartDirection.right => (
    after: box.centerRight.translate(gap, 0),
    beside: box.bottomCenter.translate(0, gap),
  ),
  FlowchartDirection.left => (
    after: box.centerLeft.translate(-gap, 0),
    beside: box.bottomCenter.translate(0, gap),
  ),
};
