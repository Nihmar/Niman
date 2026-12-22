import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';

/// The Shelf's books as a grid in a `CustomScrollView` (#1523): tiles built
/// as they come near the screen, as many across as the width holds, and
/// [onNearEnd] when the last of them is near.
///
/// A tile is kept by its book's path: when the list is read again, a tile
/// that is still there keeps its cover and is not asked for it twice.
final class ShelfBookSliver extends StatelessWidget {
  /// The grid of [items], opening a book through [onOpen].
  const new({
    required this.items,
    required this.onOpen,
    this.onNearEnd,
    this.covers,
    this.origin,
    this.actions,
    super.key,
  });

  /// The books, in order.
  final List<ShelfItem> items;

  /// Opens a book's page.
  final ValueChanged<ShelfBook> onOpen;

  /// Asked for after the frame in which the end of [items] was built, while
  /// there may be more; null when there is no more.
  final VoidCallback? onNearEnd;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// What each tile's line of origin says.
  final ShelfOriginLabel? origin;

  /// Each book's menu and the selection.
  final ShelfBookActions? actions;

  /// The side margin of the grid.
  static const double margin = 16;

  static const double _spacing = 12;

  /// How many tiles go across a grid [width] wide.
  static int columnsFor(double width) {
    final tile = width < 480 ? 100.0 : 116.0;
    return math.max(1, ((width + _spacing) / (tile + _spacing)).floor());
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: margin),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(constraints.crossAxisExtent);
          final width =
              (constraints.crossAxisExtent - _spacing * (columns - 1)) /
              columns;
          // Two rows from the end is early enough for the page to come first.
          final near = items.length - columns * 2;
          // Where each book is, made once for all the tiles that ask.
          Map<String, int>? places;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: _spacing,
              mainAxisSpacing: 16,
              mainAxisExtent: ShelfBookTile.extentFor(context, width),
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                if (i >= near && onNearEnd != null) {
                  SchedulerBinding.instance.addPostFrameCallback(
                    (_) => onNearEnd?.call(),
                  );
                }
                final item = items[i];
                return ShelfBookTile(
                  key: ValueKey(item.book.path),
                  item: item,
                  onOpen: onOpen,
                  covers: covers,
                  origin: origin,
                  actions: actions,
                );
              },
              childCount: items.length,
              findChildIndexCallback: (key) {
                if (key is! ValueKey<String>) return null;
                return (places ??= {
                  for (final (i, item) in items.indexed) item.book.path: i,
                })[key.value];
              },
            ),
          );
        },
      ),
    );
  }
}
