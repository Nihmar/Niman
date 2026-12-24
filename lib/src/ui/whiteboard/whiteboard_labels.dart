/// The words the whiteboard's painters draw (#1609): laid out once each, as
/// they come into view, and kept from frame to frame.
library;

import 'package:flutter/painting.dart';

/// Laid-out texts by what they say and how.
final class WhiteboardLabels {
  final Map<(String, TextStyle, double, TextDirection), TextPainter> _laid = {};

  /// How many are kept.
  static const int _most = 400;

  /// How many texts are laid out.
  int get length => _laid.length;

  /// [text] in [style], on at most [lines] lines of [width].
  TextPainter of(
    String text,
    TextStyle style, {
    required TextDirection direction,
    double width = double.infinity,
    int lines = 1,
  }) {
    final key = (text, style, width, direction);
    final kept = _laid[key];
    if (kept != null) return kept;
    if (_laid.length >= _most) dispose();
    return _laid[key] = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: lines,
      ellipsis: '…',
    )..layout(maxWidth: width);
  }

  /// Lets every text go.
  void dispose() {
    for (final painter in _laid.values) {
      painter.dispose();
    }
    _laid.clear();
  }
}
