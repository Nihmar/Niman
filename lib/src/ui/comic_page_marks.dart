/// Where a comic's page was annotated (#1420): an area as a dashed outline in
/// the marks' colour, and a badge in the page's corner counting its
/// annotations. A tap on either opens what it stands for.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/action_sheet.dart' show menuAnchorAt;
import 'package:niman/src/ui/comic_outline_painter.dart';

/// Opens the annotations [marks] stand for, from [anchor] on screen.
typedef ComicOpenMarks = void Function(List<AnnotationMark> marks, Rect anchor);

/// The marks of one page, drawn over the page's own rectangle.
final class ComicPageMarks extends StatelessWidget {
  /// Draws the [marks] of a page [size] big, zoomed to [zoom].
  const new({
    required this.marks,
    required this.size,
    required this.zoom,
    required this.onOpen,
    super.key,
  });

  /// The annotations of the page.
  final List<AnnotationMark> marks;

  /// The page's size on screen before the zoom.
  final Size size;

  /// How far the page is zoomed.
  final double zoom;

  /// A tap on a mark.
  final ComicOpenMarks onOpen;

  /// The marks, by the area they point at: the same area is one outline.
  Map<PageArea, List<AnnotationMark>> get _areas {
    final areas = <PageArea, List<AnnotationMark>>{};
    for (final mark in marks) {
      final area = switch (mark.place) {
        final PdfLocation place => place.area,
        _ => null,
      };
      if (area != null) (areas[area] ??= []).add(mark);
    }
    return areas;
  }

  @override
  Widget build(BuildContext context) {
    if (marks.isEmpty) return const SizedBox.shrink();
    final scale = 1 / zoom;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (index, entry) in _areas.entries.indexed)
          Positioned.fromRect(
            rect: _scaled(unitRectOf(entry.key)),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: Key('comic-mark-area-$index'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) =>
                    onOpen(entry.value, menuAnchorAt(details.globalPosition)),
                child: CustomPaint(
                  painter: ComicOutlinePainter(
                    color: comicMarkColour,
                    zoom: zoom,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: 8 * scale,
          right: 8 * scale,
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topRight,
            child: _Badge(
              count: marks.length,
              onTap: (anchor) => onOpen(marks, anchor),
            ),
          ),
        ),
      ],
    );
  }

  Rect _scaled(Rect unit) => Rect.fromLTRB(
    unit.left * size.width,
    unit.top * size.height,
    unit.right * size.width,
    unit.bottom * size.height,
  );
}

/// The count of a page's annotations, in the corner.
final class _Badge extends StatelessWidget {
  const new({required this.count, required this.onTap});

  final int count;
  final ValueChanged<Rect> onTap;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      key: const Key('comic-mark-badge'),
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => onTap(menuAnchorAt(details.globalPosition)),
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: comicMarkColour,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            color: Color(0xFF3A2A00),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
