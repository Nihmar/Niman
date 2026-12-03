import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows a message's arrow [kind] by.
String messageKindLabel(MessageKind kind) => switch (kind) {
  MessageKind.request => AppStrings.diagramBuilderMsgRequest,
  MessageKind.reply => AppStrings.diagramBuilderReply,
  MessageKind.line => AppStrings.diagramBuilderMsgLine,
  MessageKind.dashedLine => AppStrings.diagramBuilderMsgDashedLine,
  MessageKind.cross => AppStrings.diagramBuilderMsgCross,
  MessageKind.dashedCross => AppStrings.diagramBuilderMsgDashedCross,
  MessageKind.async => AppStrings.diagramBuilderMsgAsync,
  MessageKind.dashedAsync => AppStrings.diagramBuilderMsgDashedAsync,
};

/// A small drawing of a message's arrow (#1415): its line, solid or
/// dashed, and its end.
final class MessageKindGlyph extends StatelessWidget {
  /// The glyph of [kind].
  const new({required this.kind, required this.color, super.key});

  /// Which arrow.
  final MessageKind kind;

  /// The line's colour.
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(32, 16),
      painter: _ArrowPainter(kind, color),
    ),
  );
}

final class _ArrowPainter extends CustomPainter {
  const new(this.kind, this.color);

  final MessageKind kind;
  final Color color;

  bool get _dashed => switch (kind) {
    MessageKind.reply ||
    MessageKind.dashedLine ||
    MessageKind.dashedCross ||
    MessageKind.dashedAsync => true,
    _ => false,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = color;
    final y = size.height / 2;
    final end = size.width - 2;
    if (_dashed) {
      for (var x = 1.0; x < end - 4; x += 6) {
        canvas.drawLine(Offset(x, y), Offset(x + 3.5, y), paint);
      }
    } else {
      canvas.drawLine(Offset(1, y), Offset(end - 3, y), paint);
    }
    switch (kind) {
      case MessageKind.request || MessageKind.reply:
        canvas.drawPath(
          Path()
            ..moveTo(end, y)
            ..lineTo(end - 7, y - 4)
            ..lineTo(end - 7, y + 4)
            ..close(),
          Paint()..color = color,
        );
      case MessageKind.cross || MessageKind.dashedCross:
        canvas
          ..drawLine(Offset(end - 6, y - 4), Offset(end, y + 4), paint)
          ..drawLine(Offset(end - 6, y + 4), Offset(end, y - 4), paint);
      case MessageKind.async || MessageKind.dashedAsync:
        canvas
          ..drawLine(Offset(end - 6, y - 4), Offset(end, y), paint)
          ..drawLine(Offset(end - 6, y + 4), Offset(end, y), paint);
      case MessageKind.line || MessageKind.dashedLine:
        break;
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
