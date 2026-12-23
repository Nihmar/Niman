import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/scroll_page_keys.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection_bar.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_sliver.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_states.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/shelf/shelf_reading_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The **In the library** page of the Shelf (#1523): the **Reading** row, and
/// below it the grid of the library's books under the filter and the order of
/// [controller].
///
/// It is one scroll: [header], the row, a heading and the grid go up together.
/// The row is there while no filter is on.
final class ShelfLibraryPage extends StatefulWidget {
  /// The page of the books [controller] reads, opening files through
  /// [onOpen] and books' own pages through [onBook];
  /// [header] sits above everything (the filter bar, or the phone's
  /// **Catalogs** button).
  const new({
    required this.controller,
    required this.onOpen,
    required this.onBook,
    this.header,
    this.covers,
    this.origin,
    this.actions,
    super.key,
  });

  /// The books, the filter and the order.
  final ShelfGridController controller;

  /// Opens a file at its library-relative path in its reader.
  final ValueChanged<String> onOpen;

  /// Opens a book's page (#1524).
  final ValueChanged<ShelfBook> onBook;

  /// What heads the page, if anything.
  final Widget? header;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// What the line of origin of a book of a catalog says.
  final ShelfOriginLabel? origin;

  /// Each book's menu and the selection, whose bar lies over the page's foot;
  /// null where there is neither.
  final ShelfBookActions? actions;

  @override
  State<ShelfLibraryPage> createState() => _ShelfLibraryPageState();
}

final class _ShelfLibraryPageState extends State<ShelfLibraryPage> {
  final ScrollController _scroll = ScrollController();
  late int _tops = widget.controller.firstPages;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_toTop);
  }

  @override
  void didUpdateWidget(ShelfLibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_toTop);
      widget.controller.addListener(_toTop);
      _tops = widget.controller.firstPages;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_toTop);
    _scroll.dispose();
    super.dispose();
  }

  // A new first page (filter, order, another library) starts at the top.
  void _toTop() {
    final tops = widget.controller.firstPages;
    if (tops == _tops) return;
    _tops = tops;
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final header = widget.header;
    final onOpen = widget.onOpen;
    final onBook = widget.onBook;
    final covers = widget.covers;
    final origin = widget.origin;
    final actions = widget.actions;
    final page = ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        return CustomScrollView(
          // Kept across a visit to a catalog: the offset goes in the page
          // storage with the key.
          key: const PageStorageKey<String>('shelf-library-page'),
          controller: _scroll,
          slivers: [
            if (header != null) SliverToBoxAdapter(child: header),
            if (c.filter.isNone)
              SliverToBoxAdapter(
                child: ShelfReadingRow(
                  items: c.reading,
                  onOpen: onOpen,
                  onBook: onBook,
                  covers: covers,
                  origin: origin,
                  actions: actions,
                  loading: c.isLoading,
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 8),
                child: Text(
                  c.filter.isNone ? AppStrings.shelfAll : AppStrings.shelfFound,
                  key: const Key('shelf-grid-heading'),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ),
            if (c.items.isNotEmpty)
              ShelfBookSliver(
                items: c.items,
                onOpen: onBook,
                covers: covers,
                origin: origin,
                actions: actions,
                onNearEnd: c.hasMore ? () => unawaited(c.loadMore()) : null,
              ),
            if (c.items.isEmpty || c.hasFailed) ShelfGridStates(controller: c),
            // With room for the selection's bar, there or not: the last row
            // is never under it, and nothing moves when it comes or goes.
            SliverLayoutBuilder(
              builder: (context, constraints) => SliverToBoxAdapter(
                child: SizedBox(
                  height: actions == null
                      ? 24
                      : 24 +
                            ShelfSelectionBar.heightFor(
                              context,
                              constraints.crossAxisExtent,
                            ),
                ),
              ),
            ),
          ],
        );
      },
    );
    return ScrollPageKeys(controller: _scroll, child: page);
  }
}
