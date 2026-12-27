import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/shelf/book/local_book_mark_tile.dart';

/// The highlights and annotations of a library book (#1524), or its bookmarks
/// (#1575): a heading with their number and one tile each, built as they come
/// near the screen — a book may have thousands. A sliver; nothing for a book
/// with none.
final class LocalBookMarks extends StatelessWidget {
  /// The [marks] under [heading], each opening its place through [onOpenPlace];
  /// [indent] is how far in from the start they sit. [name] starts their keys.
  const new({
    required this.marks,
    required this.heading,
    required this.name,
    required this.onOpenPlace,
    this.indent = 0,
    super.key,
  });

  /// The marks, in the notes' order.
  final List<AnnotationMark> marks;

  /// What they are.
  final String heading;

  /// What their keys start with.
  final String name;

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
                  '$heading \u00b7 ${marks.length}',
                  key: Key('${name}s-heading'),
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
              key: Key('$name-$i'),
              mark: marks[i],
              onOpen: () => onOpenPlace(marks[i].place),
            ),
          ),
        ],
      ),
    );
  }
}
