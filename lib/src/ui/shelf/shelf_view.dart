import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection_area.dart';
import 'package:niman/src/ui/shelf/catalog_browser.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/shelf/shelf_place.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';

/// The Shelf's page (#1523): the library's books under their header, or the
/// catalog the column opened, or a book's own page (#1524), or the books that
/// are there twice.
///
/// On a wide window it is a page in the pane, and its column — **All**,
/// **Reading**, **Unread**, **Read**, **Duplicates**, **Catalogs** and each
/// catalog, **Add catalog** — is in the left island, as every place has its own
/// (`ShelfColumn`). On a phone, and on a tablet held upright, the library's
/// page is the whole tab, with a **Catalogs** button in its header; the
/// column of a tablet lies over the page. A book's page stands where the
/// library's was, or is pushed over the shell.
///
/// The catalogs are the library's `LibraryFeature.catalogs`: off, there is
/// no column entry and no button, and the library's page is all there is.
///
/// The page holds nothing: [place] does, so the page can go and come back, or
/// be drawn again, with the grid, its scroll and its covers where they were.
final class ShelfView extends StatelessWidget {
  /// The page of [place]; [columnBeside] says its column stands beside it,
  /// where the header leaves out what the column offers.
  ///
  /// [wayBack] holds what a phone's page goes back by, null while the Books
  /// are not a page: the header's title row then starts with the back arrow.
  const new({
    required this.place,
    this.columnBeside = false,
    this.wayBack,
    super.key,
  });

  /// The Shelf's state.
  final ShelfPlace place;

  /// Whether the column is on screen beside the page.
  final bool columnBeside;

  /// The way back of the phone's page, once there is one.
  final ValueListenable<VoidCallback?>? wayBack;

  /// The library page's header: the search, the filters and the order, with
  /// the read states and the **Catalogs** button where no column beside the
  /// page offers them.
  Widget _header(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([place.grid, wayBack]),
    builder: (context, _) {
      final grid = place.grid;
      return Padding(
        // On a phone the title row is the page's app bar, edge to edge.
        padding: isWideShell(context)
            ? const EdgeInsets.fromLTRB(16, 12, 16, 0)
            : EdgeInsets.zero,
        child: ShelfHeader(
          title: ShelfLabels.title(grid.filter),
          libraryName: place.libraryName,
          filter: grid.filter,
          onFilter: (filter) => grid.filter = filter,
          sort: grid.sort,
          onSort: (sort) => grid.sort = sort,
          descending: grid.descending,
          onDescending: (descending) => grid.descending = descending,
          counts: grid.counts,
          catalogs: place.catalogs.catalogs,
          catalogsOn: place.catalogs.enabled,
          columnBeside: columnBeside,
          onCatalogs: columnBeside ? null : place.openCatalogs,
          onDuplicates: columnBeside ? null : place.openDuplicates,
          authors: place.authors,
          series: place.series,
          back: place.back,
          onBack: isWideShell(context) ? null : wayBack?.value,
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: place,
    builder: (context, _) {
      final catalog = isWideShell(context) ? place.openCatalog : null;
      return KeyedSubtree(
        key: const Key('shelf-view'),
        child: catalog == null
            ? (ShelfShape.inPane(context)
                      ? place.bookPage() ?? place.duplicatesPage()
                      : null) ??
                  ShelfSelectionArea(
                    actions: place.bookActions,
                    back: place.back,
                    child: ShelfLibraryPage(
                      controller: place.grid,
                      onOpen: place.openFile,
                      onBook: place.openBook,
                      covers: place.books.cover,
                      origin: place.originOf,
                      header: _header(context),
                      actions: place.bookActions,
                    ),
                  )
            : CatalogBrowser(
                key: ValueKey(catalog.id),
                catalog: catalog,
                actions: place.actions,
                opener: place.opener,
                downloads: place.downloads,
                thumbnail: place.thumbnail,
                routes: place.routes,
                onLeave: place.closeCatalog,
                back: place.back,
              ),
      );
    },
  );
}
