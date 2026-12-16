import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_pages.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/catalog_browser.dart';
import 'package:niman/src/ui/shelf/catalog_browser_page.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/library_catalog_downloads.dart';
import 'package:niman/src/ui/shelf/online_comic_screen.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs_page.dart';
import 'package:niman/src/ui/shelf/shelf_column.dart';
import 'package:niman/src/ui/shelf/shelf_library_books.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/shelf/shelf_page_closing.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf (#1523): the library's books, and the library's OPDS catalogs.
///
/// On a wide window a column — **In the library**, **Catalogs** and each
/// catalog, **Add catalog** — stands beside the page it picks. On a phone,
/// and on a tablet held upright, there is no column: the library's page is
/// the tab, with a **Catalogs** button in its header. A book's own page
/// (#1524) stands where the library's was, or is pushed over the shell.
///
/// The catalogs are the library's `LibraryFeature.catalogs`: off, there is
/// no column entry and no button, and the library's page is all there is.
final class ShelfView extends StatefulWidget {
  /// The Shelf of [session]'s library; [openFile] opens a book, comic or
  /// PDF at its library-relative path in its reader, as the tree does.
  ///
  /// [opener], [downloads] and [thumbnail] are the seams of the catalogs'
  /// browsing: the feeds, the answers about downloads and the thumbnails.
  /// Left out, the library's own engine answers (`LibraryCatalogDownloads`,
  /// its thumbnails); a test hands in fakes.
  const new({
    required this.session,
    required this.openFile,
    this.opener = openCatalogFeeds,
    this.probe,
    this.downloads,
    this.thumbnail,
    this.grid,
    this.back,
    this.host,
    super.key,
  });

  /// The open library.
  final LibrarySession session;

  /// Opens a file in its reader.
  final ValueChanged<String> openFile;

  /// Opens a catalog's feeds.
  final CatalogFeedsOpener opener;

  /// What tries a catalog's address, when it is not the service's own.
  final CatalogProbeFn? probe;

  /// Makes what answers the rows about downloads, given the library's
  /// catalogs and what opens a book; the library's engine's when null.
  final CatalogDownloadsFactory? downloads;

  /// Draws a thumbnail; the library's when null.
  final CatalogThumbnailBuilder? thumbnail;

  /// What answers for the library's books; the library's own when null.
  final ShelfGridSourceFn? grid;

  /// Where the shell offers the system's Back to the Shelf first.
  final ShelfBack? back;

  /// What a library book's page needs of the shell.
  final ShelfBookHost? host;

  @override
  State<ShelfView> createState() => _ShelfViewState();
}

final class _ShelfViewState extends State<ShelfView> {
  late final ShelfCatalogs _catalogs = ShelfCatalogs(widget.session);
  late final CatalogActions _actions = CatalogActions(
    session: widget.session,
    catalogs: _catalogs,
    probe: widget.probe,
  );
  final ShelfRoutes _routes = ShelfRoutes();
  late final ShelfLibraryBooks _books;
  late final ShelfGridController _grid;
  late final CatalogDownloads _downloads = (widget.downloads ?? _engine)(
    _catalogs,
    _open,
    _readOnline,
  );
  late final CatalogThumbnailBuilder _thumbnail =
      widget.thumbnail ?? thumbnailsFrom(_thumbnailOf);
  late final ShelfGridSourceFn _source = widget.grid ?? _books.grid;
  late final ShelfBookPages _pages = ShelfBookPages(
    books: _books,
    host: widget.host,
    open: _open,
    leave: _routes.closeAll,
    catalogName: (id) => _catalogs.byId(id)?.name,
    onAuthor: (name) => unawaited(_showAuthor(name)),
  );
  String? _selected;

  /// The library book whose page stands beside the column.
  ShelfBook? _book;

  @override
  void initState() {
    super.initState();
    _books = ShelfLibraryBooks(widget.session);
    _grid = ShelfGridController(source: _source, changed: _books);
  }

  @override
  void dispose() {
    _grid.dispose();
    _books.dispose();
    if (_downloads case final ChangeNotifier notifier) notifier.dispose();
    _catalogs.dispose();
    super.dispose();
  }

  /// The library's answers about downloads: its engine, in the language of
  /// the moment.
  static CatalogDownloads _engine(
    ShelfCatalogs catalogs,
    ValueChanged<String> open,
    void Function(Catalog catalog, OpdsEntry entry) readOnline,
  ) => LibraryCatalogDownloads(
    catalogs: catalogs,
    open: open,
    readOnline: readOnline,
    defaultFolder: () => AppStrings.booksFolderDefault,
    unknownAuthor: () => AppStrings.unknownAuthorFolder,
  );

  /// A thumbnail from the library's engine; none while no library is open.
  ThumbnailRequest _thumbnailOf(Catalog catalog, OpdsLink link) {
    final books = _catalogs.books;
    return books == null
        ? ThumbnailRequest.answered(null)
        : books.thumbnail(catalog, link);
  }

  /// Opens a book: the pages the Shelf pushed over the shell go first, or the
  /// reader would open behind them.
  void _open(String path) {
    _routes.closeAll();
    widget.openFile(path);
  }

  /// Reads a comic the catalog serves page by page, on a page of its own over
  /// the shell: one the Shelf pushed, so that opening a book of the library
  /// takes it away with the others.
  void _readOnline(Catalog catalog, OpdsEntry entry) {
    final books = _catalogs.books;
    if (books == null) return;
    unawaited(
      _routes.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => OnlineComicScreen(
            session: widget.session,
            books: books,
            catalog: catalog,
            entry: entry,
          ),
        ),
      ),
    );
  }

  /// Opens the page of [book]: beside the column, or over the shell.
  void _openBook(ShelfBook book) {
    if (ShelfShape.column(context)) return setState(() => _book = book);
    unawaited(
      _routes.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) =>
              _pages.page(
                book,
                pushed: true,
                onClose: () => closeShelfPage(context),
              ) ??
              const Scaffold(),
        ),
      ),
    );
  }

  /// Shows the books of the author called [name] in the grid: those the index
  /// files under that name, or, where it spells the name another way, those
  /// that have its words.
  Future<void> _showAuthor(String name) async {
    final names = await _names((source) => source.authors(matching: name));
    if (!mounted) return;
    final author = names.where((author) => author.name == name).firstOrNull;
    _routes.closeAll();
    setState(() => _book = null);
    _grid.filter = author == null
        ? ShelfFilter(text: name)
        : ShelfFilter(author: author);
  }

  /// Picks the catalog [id] in the column, or the library's books.
  void _select(String? id) => setState(() {
    _selected = id;
    _book = null;
  });

  Future<void> _add() async {
    final added = await _actions.add(context);
    if (added != null && mounted) _select(added.id);
  }

  Future<void> _remove(Catalog catalog) async {
    final removed = await _actions.remove(context, catalog);
    if (removed && mounted && _selected == catalog.id) {
      setState(() => _selected = null);
    }
  }

  /// Opens [catalog] on a page of its own.
  void _push(Catalog catalog) {
    unawaited(
      _routes.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => CatalogBrowserPage(
            catalogs: _catalogs,
            catalogId: catalog.id,
            actions: _actions,
            opener: widget.opener,
            downloads: _downloads,
            thumbnail: _thumbnail,
            routes: _routes,
          ),
        ),
      ),
    );
  }

  void _openCatalogs() {
    unawaited(
      _routes.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => ShelfCatalogsPage(
            catalogs: _catalogs,
            actions: _actions,
            onOpen: _push,
          ),
        ),
      ),
    );
  }

  Future<List<ShelfName>> _names(
    Future<List<ShelfName>> Function(ShelfGridSource source) ask,
  ) async {
    final source = await _source();
    return source == null ? const [] : await ask(source);
  }

  /// The library page's header: the search, the filters and the order, with
  /// the **Catalogs** button where no [column] lists them.
  Widget _header({required bool column}) => ListenableBuilder(
    listenable: _grid,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ShelfHeader(
        filter: _grid.filter,
        onFilter: (filter) => _grid.filter = filter,
        sort: _grid.sort,
        onSort: (sort) => _grid.sort = sort,
        counts: _grid.counts,
        catalogs: _catalogs.catalogs,
        catalogsOn: _catalogs.enabled,
        onCatalogs: column ? null : _openCatalogs,
        authors: (text) => _names((source) => source.authors(matching: text)),
        series: (text) => _names((source) => source.series(matching: text)),
        back: widget.back,
      ),
    ),
  );

  /// The page of the book opened beside the column, if one is.
  Widget? _bookPage() => switch (_book) {
    final book? => _pages.page(
      book,
      pushed: false,
      back: widget.back,
      onClose: () => setState(() => _book = null),
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _catalogs,
      builder: (context, _) {
        final column = ShelfShape.column(context);
        final catalogsOn = _catalogs.enabled;
        final selected = column && catalogsOn
            ? _catalogs.byId(_selected)
            : null;
        final page = selected == null
            ? (column ? _bookPage() : null) ??
                  ShelfLibraryPage(
                    controller: _grid,
                    onOpen: widget.openFile,
                    onBook: _openBook,
                    covers: _books.cover,
                    header: _header(column: column),
                  )
            : CatalogBrowser(
                key: ValueKey(selected.id),
                catalog: selected,
                actions: _actions,
                opener: widget.opener,
                downloads: _downloads,
                thumbnail: _thumbnail,
                routes: _routes,
              );
        if (!column) return page;
        return Row(
          key: const Key('shelf-view'),
          children: [
            ListenableBuilder(
              listenable: _grid,
              builder: (context, _) => ShelfColumn(
                books: _grid.counts.all,
                catalogs: _catalogs.catalogs,
                catalogsOn: catalogsOn,
                selectedId: selected?.id,
                onLibrary: () => _select(null),
                onOpen: (catalog) => _select(catalog.id),
                onAdd: () => unawaited(_add()),
                onEdit: (catalog) => unawaited(_actions.edit(context, catalog)),
                onRemove: (catalog) => unawaited(_remove(catalog)),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ],
        );
      },
    );
  }
}
