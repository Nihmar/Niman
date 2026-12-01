import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/ruler_pixels.dart';
import 'package:niman/src/markdown/render/source_ruler.dart';

/// The colours of the overview ruler's marks (#1402).
typedef RulerColors = ({
  Color heading,
  Color spelling,
  Color find,
  Color currentFind,
  Color caret,
});

/// Paints the overview ruler (#1402) over the scrollbar's track, which
/// [track] gives in this painter's coordinates, or null where there is no bar:
/// a phone has none, and a note that fits its pane needs none.
///
/// Three lanes side by side — headings, find matches, spelling — and the
/// caret's line across all of them. It is drawn again only when what it marks
/// changes (the painter's `repaint`), and what it draws is the track's height
/// of pixel rows, whatever the note holds ([SourceRuler.pixels]).
final class RulerPainter extends CustomPainter {
  /// Draws [ruler] along [track], in [colors].
  const new({
    required this.ruler,
    required this.track,
    required this.extent,
    required this.colors,
    super.repaint,
  });

  /// What is marked.
  final SourceRuler ruler;

  /// The track the marks are laid along, or null.
  final Rect? Function() track;

  /// How tall the note is on the scrollbar's scale: the scroll extent and one
  /// viewport.
  final double Function() extent;

  /// The marks' colours.
  final RulerColors colors;

  /// How tall a mark is: a pixel row is one, and a mark that thin is lost on
  /// a track of this width.
  static const double markHeight = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final area = track();
    if (area == null || area.height < 1) return;
    final pixels = ruler.pixels(area.height.floor(), extent());
    final lane = area.width / 3;
    final paint = Paint();
    void mark(int row, int lane0, int lanes, Color color, [double? height]) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          area.left + lane0 * lane,
          area.top + row,
          lanes * lane,
          height ?? markHeight,
        ),
        paint,
      );
    }

    for (var row = 0; row < pixels.length; row++) {
      final mask = pixels[row];
      if (mask == 0) continue;
      bool has(RulerKind kind) => mask & kind.bit != 0;
      if (has(RulerKind.heading)) mark(row, 0, 1, colors.heading);
      if (has(RulerKind.find)) mark(row, 1, 1, colors.find);
      if (has(RulerKind.currentFind)) {
        mark(row, 1, 1, colors.currentFind, markHeight + 2);
      }
      if (has(RulerKind.spelling)) mark(row, 2, 1, colors.spelling);
      if (has(RulerKind.caret)) mark(row, 0, 3, colors.caret);
    }
  }

  @override
  bool shouldRepaint(RulerPainter oldDelegate) =>
      !identical(oldDelegate.ruler, ruler) || oldDelegate.colors != colors;
}
