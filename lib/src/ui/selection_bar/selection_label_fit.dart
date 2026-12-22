import 'package:flutter/widgets.dart';

/// Whether every one of [labels] can be read whole in a box [width] wide, on
/// two lines at most and with no word broken, at the text's size on
/// [context].
///
/// What the bar lays itself out by: the languages' words and the reader's
/// text size are not known to a design.
bool labelsFit(
  BuildContext context,
  Iterable<String> labels, {
  required double width,
  required TextStyle? style,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  final drawn = DefaultTextStyle.of(context).style.merge(style);
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: drawn),
      maxLines: 2,
      textScaler: scaler,
      textDirection: direction,
    )..layout(maxWidth: width < 0 ? 0 : width);
    final fits = !painter.didExceedMaxLines && painter.width <= width;
    // Its widest word, on a line of its own.
    final word = painter.minIntrinsicWidth;
    painter.dispose();
    if (!fits || word > width) return false;
  }
  return true;
}
