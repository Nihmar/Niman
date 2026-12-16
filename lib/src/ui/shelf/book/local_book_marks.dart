import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/shelf/book/local_book_mark_tile.dart';
import 'package:niman/src/ui/strings.dart';

/// The highlights and annotations of a library book (#1524): a heading with
/// their number and one tile each, built as they come near the screen — a
/// book may have thousands. A sliver; nothing for a book with none.
final class LocalBookMarks extends StatelessWidget {
  /// The [marks], each opening its place through [onOpenPlace]; [indent] is
  /// how far in from the start they sit.
  const new({
    required this.marks,
    required this.onOpenPlace,
    this.indent = 0,
    super.key,
  });

  /// The marks, in the notes' order.
  final List<AnnotationMark> marks;

  /// Opens the book at a place.
  final ValueChanged<BookLocation> onOpenPlace;

  /// How far in from the start the heading and the tiles sit.
  final double indent;

  @override
  Widget build(BuildContext context) {
    if (marks.isEmpty) return const SliverToBoxAdapter();
    final theme = Theme.of(context);
    return SliverPadding(
      padding: EdgeInsetsDirectional.only(start: indent),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  '${AppStrings.gatherHighlightsHeading} \u00b7 '
                  '${marks.length}',
                  key: const Key('local-book-marks-heading'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          SliverList.separated(
            itemCount: marks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, i) => LocalBookMarkTile(
              key: Key('local-book-mark-$i'),
              mark: marks[i],
              onOpen: () => onOpenPlace(marks[i].place),
            ),
          ),
        ],
      ),
    );
  }
}
