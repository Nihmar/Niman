import 'package:flutter/material.dart';
import 'package:niman/src/ocr/ocr_placed_lines.dart';
import 'package:niman/src/ui/ocr/ocr_lines_scope.dart';

/// Where a recognized line was tapped: the point in the window, the line's
/// box in the window, and how far along the box, from its start edge, the
/// tap fell as a fraction of its width (0 to 1).
typedef OcrLineTap = ({Offset at, Rect box, double along});

/// The recognized lines over page [pageNumber] of a scan (#596), placed at
/// [pageRect]'s scale from their boxes: each one a target, the selected
/// one tinted as the Text pane tints it. [onPick] gets the line tapped and
/// where ([OcrLineTap]). Nothing where the file has no text.
List<Widget> ocrLineOverlays(
  BuildContext context,
  Rect pageRect,
  int pageNumber, {
  required void Function(OcrPlacedLine line, OcrLineTap tap) onPick,
}) {
  final scope = OcrLinesScope.maybeOf(context);
  if (scope == null) return const [];
  final size = pageRect.size;
  final selected = scope.selected;
  return [
    for (final line in scope.lines.lines)
      if (line.page == pageNumber)
        Positioned(
          left: line.box.left * size.width,
          top: line.box.top * size.height,
          width: (line.box.right - line.box.left) * size.width,
          height: (line.box.bottom - line.box.top) * size.height,
          child: _LineBox(
            key: Key('ocr-line-${line.sourceLine}'),
            selected: line == selected,
            onPick: (tap) => onPick(line, tap),
          ),
        ),
  ];
}

final class _LineBox extends StatelessWidget {
  const new({required this.selected, required this.onPick, super.key});

  final bool selected;
  final ValueChanged<OcrLineTap> onPick;

  void _tapped(BuildContext context, TapUpDetails details) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    // The page may be zoomed: the box is measured in its own coordinates
    // and placed in the window's through the transform between them.
    final shown = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final width = box.size.width;
    onPick((
      at: details.globalPosition,
      box: shown,
      along: width <= 0 ? 0.5 : (details.localPosition.dx / width).clamp(0, 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => _tapped(context, details),
        child: DecoratedBox(
          decoration: selected
              ? BoxDecoration(
                  color: accent.withValues(alpha: 0.25),
                  border: Border.all(color: accent, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                )
              : const BoxDecoration(),
        ),
      ),
    );
  }
}
