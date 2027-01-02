/// What the Shelf holds, in one object that outlives its column and its
/// page: the catalogs, the books and the grid over them, the downloads and
/// the thumbnails, the pages it pushed, the catalog on screen and the book
/// open in the pane.
///
/// The shell makes it on the first visit to the Books and disposes it with
/// the shell. The column in the left island and the page in the pane are
/// drawn from it, so neither is the place a State lives in: the grid, its
/// scroll and the covers already read stay across a move to another place,
/// a column hidden and shown, or the window changing shape.
library;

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
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_pages.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/catalog_browser_page.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_flow.dart';
import 'package:niman/src/ui/shelf/details/edit_details_flow.dart';
import 'package:niman/src/ui/shelf/duplicates/shelf_duplicates.dart';
import 'package:niman/src/ui/shelf/duplicates/shelf_duplicates_page.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/library_catalog_downloads.dart';
import 'package:niman/src/ui/shelf/online_comic_screen.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs_page.dart';
import 'package:niman/src/ui/shelf/shelf_library_books.dart';
import 'package:niman/src/ui/shelf/shelf_page_closing.dart';
import 'package:niman/src/ui/shelf/shelf_page_route.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Shelf's state (#1523). It notifies when the catalogs change, and when
/// the catalog or the book on screen does; the grid has its own notifier.
final class ShelfPlace extends ChangeNotifier {
  /// The Shelf of [session]'s library; [openFile] opens a book, comic or PDF
  /// at its library-relative path in its reader, as the tree does.
  ///
  /// [context] is where the pages and the dialogs it opens go, the shell's,
  /// and [mounted] whether that is still there.
  ///
  /// [opener], [downloads] and [thumbnail] are the seams of the catalogs'
  /// browsing: the feeds, the answers about downloads and the thumbnails.
  /// Left out, the library's own engine answers (`LibraryCatalogDownloads`,
  /// its thumbnails); a test hands in fakes. [grid] answers for the library's
  /// books and [twice] for its duplicates, the library's own when null,
  /// [back] is where the shell offers the system's Back to the Shelf first,
  /// and [host] what a library book's page needs of the shell.
  new({
    required this.session,
    required this.openFile,
    required this.context,
    required this.mounted,
    this.opener = openCatalogFeeds,
    this.probe,
    CatalogDownloadsFactory? downloads,
    CatalogThumbnailBuilder? thumbnail,
    ShelfGridSourceFn? grid,
    BookDuplicatesSourceFn? twice,
    this.back,
    this.host,
  }) {
    catalogs = ShelfCatalogs(session);
    actions = CatalogActions(catalogs: catalogs, probe: probe);
    books = ShelfLibraryBooks(session);
    _source = grid ?? books.grid;
    this.grid = ShelfGridController(source: _source, changed: books);
    duplicates = ShelfDuplicates(
      source: twice ?? books.duplicates,
      changed: books,
      trash: () async => await session.ops?.trashEnabled ?? false,
      keep: switch (host?.keepOne) {
        final keep? => (group, kept) async {
          if (mounted()) await keep(context(), group.files, kept);
        },
        null => null,
      },
    );
    this.downloads = (downloads ?? _engine)(catalogs, _open, _readOnline);
    this.thumbnail = thumbnail ?? thumbnailsFrom(_thumbnailOf);
    pages = ShelfBookPages(
      books: books,
      host: host,
      open: _open,
      leave: routes.closeAll,
      catalogName: (id) => catalogs.byId(id)?.name,
      onAuthor: (name) => unawaited(_showAuthor(name)),
      delete: host?.delete == null
          ? null
          : (path) => bookActions.deleteBook(path),
    );
    selection = ShelfSelection(this.grid);
    bookActions = ShelfBookActions(
      selection: selection,
      session: session,
      batch: () => pages.batch,
      open: _open,
      details: openBook,
      editDetails: (book) => unawaited(
        showEditDetailsFlow(context(), session: session, book: book),
      ),
      setCover: (book) => unawaited(
        showSetCoverFlow(
          context(),
          session: session,
          book: book,
          covers: books.cover,
        ),
      ),
      host: host,
      context: context,
      mounted: mounted,
    );
    back?.first = selection.takeBack;
    catalogs.addListener(_notify);
  }

  /// The open library.
  final LibrarySession session;

  /// Opens a file in its reader.
  final ValueChanged<String> openFile;

  /// The context pages and dialogs open from.
  final BuildContext Function() context;

  /// Whether [context] is still there.
  final bool Function() mounted;

  /// Opens a catalog's feeds.
  final CatalogFeedsOpener opener;

  /// What tries a catalog's address, when it is not the service's own.
  final CatalogProbeFn? probe;

  /// Where the shell offers the system's Back to the Shelf first.
  final ShelfBack? back;

  /// What a library book's page needs of the shell.
  final ShelfBookHost? host;

  /// The library's name: its folder's.
  String get libraryName {
    final root = session.root;
    return root == null ? AppStrings.appTitle : p.basename(root);
  }

  /// The line of origin of a book of the catalog [id]: its name, or only that
  /// it came from a catalog once that is gone. Null until the catalogs are
  /// read, so that no name is first put wrong.
  String? originOf(String id) {
    if (!catalogs.loaded) return null;
    final catalog = catalogs.byId(id);
    return catalog == null
        ? AppStrings.shelfFromACatalog
        : AppStrings.shelfFromCatalog(catalog.name);
  }

  /// The library's catalogs.
  late final ShelfCatalogs catalogs;

  /// What adds, edits and removes a catalog.
  late final CatalogActions actions;

  /// The library's books, followed.
  late final ShelfLibraryBooks books;

  /// The books of the grid, under the filter and the order chosen.
  late final ShelfGridController grid;

  /// The books that are there twice.
  late final ShelfDuplicates duplicates;

  /// The books of the grid selected together.
  late final ShelfSelection selection;

  /// What is done to the books from the page that lists them.
  late final ShelfBookActions bookActions;

  /// What the catalogs' rows say about downloads.
  late final CatalogDownloads downloads;

  /// Draws the catalogs' thumbnails.
  late final CatalogThumbnailBuilder thumbnail;

  /// The pages of the library's books.
  late final ShelfBookPages pages;

  /// The pages the Shelf pushed over the shell.
  final ShelfRoutes routes = ShelfRoutes();

  late final ShelfGridSourceFn _source;
  String? _selected;
  ShelfBook? _book;
  bool _twice = false;
  bool _disposed = false;

  /// The catalog on screen: the one the column picked, while the library has
  /// the catalogs on and it is still there. Null is the library's books.
  Catalog? get openCatalog =>
      catalogs.enabled ? catalogs.byId(_selected) : null;

  /// The library book whose page stands in the pane, if one does.
  ShelfBook? get book => _book;

  /// Whether the duplicates stand in the grid's place, a book's page over them
  /// or not.
  bool get showsDuplicates => _twice;

  /// Whether a book's page, a catalog's or the duplicates stand in the grid's
  /// place.
  bool get inside => _book != null || openCatalog != null || _twice;

  /// Whether the page shows exactly [state] and nothing else — all the books
  /// for null — and no catalog: the column's row for it is the selected one.
  bool showsState(ShelfReadState? state) =>
      openCatalog == null &&
      !_twice &&
      grid.filter ==
          (state == null ? ShelfFilter.none : ShelfFilter(state: state));

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// A row of the column: the library's books in [state], or all of them for
  /// null, and no other filter. The order stays.
  void showState(ShelfReadState? state) {
    _selected = null;
    _book = null;
    _twice = false;
    grid.filter = state == null ? ShelfFilter.none : ShelfFilter(state: state);
    _notify();
  }

  /// A row of the column: [catalog], browsed in the pane.
  void showCatalog(Catalog catalog) => _select(catalog.id);

  /// Leaves the catalog on screen for the library's books, under the filter
  /// they had.
  void closeCatalog() {
    _selected = null;
    _notify();
  }

  void _select(String id) {
    selection.end();
    _selected = id;
    _book = null;
    _twice = false;
    _notify();
  }

  /// Opens a book: the pages the Shelf pushed over the shell go first, or the
  /// reader would open behind them.
  void _open(String path) {
    selection.end();
    routes.closeAll();
    openFile(path);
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
    final books = catalogs.books;
    return books == null
        ? ThumbnailRequest.answered(null)
        : books.thumbnail(catalog, link);
  }

  /// Reads a comic the catalog serves page by page, on a page of its own over
  /// the shell: one the Shelf pushed, so that opening a book of the library
  /// takes it away with the others.
  void _readOnline(Catalog catalog, OpdsEntry entry) {
    final books = catalogs.books;
    if (books == null || _disposed || !mounted()) return;
    unawaited(
      routes.push(
        context(),
        MaterialPageRoute<void>(
          builder: (context) => OnlineComicScreen(
            session: session,
            books: books,
            catalog: catalog,
            entry: entry,
          ),
        ),
      ),
    );
  }

  /// Opens the page of [book]: in the pane, or over the shell.
  void openBook(ShelfBook book) {
    if (_disposed || !mounted()) return;
    selection.end();
    final context = this.context();
    if (ShelfShape.inPane(context)) {
      _book = book;
      return _notify();
    }
    unawaited(
      routes.push(
        context,
        ShelfPageRoute(
          builder: (context) =>
              pages.page(
                book,
                pushed: true,
                onClose: () => closeShelfPage(context),
              ) ??
              const Scaffold(),
        ),
      ),
    );
  }

  /// The page of the book opened in the pane, if one is.
  Widget? bookPage() => switch (_book) {
    final book? => pages.page(
      book,
      pushed: false,
      back: back,
      onClose: () {
        _book = null;
        _notify();
      },
    ),
    null => null,
  };

  /// The **Duplicates**: in the pane, or over the shell.
  void openDuplicates() {
    if (_disposed || !mounted()) return;
    selection.end();
    final context = this.context();
    if (ShelfShape.inPane(context)) {
      _selected = null;
      _book = null;
      _twice = true;
      return _notify();
    }
    unawaited(
      routes.push(
        context,
        ShelfPageRoute(
          builder: (context) => _duplicatesPage(
            pushed: true,
            onClose: () => closeShelfPage(context),
          ),
        ),
      ),
    );
  }

  /// The page of the duplicates opened in the pane, if it is.
  Widget? duplicatesPage() => _twice
      ? _duplicatesPage(
          pushed: false,
          onClose: () {
            _twice = false;
            _notify();
          },
        )
      : null;

  Widget _duplicatesPage({
    required bool pushed,
    required VoidCallback onClose,
  }) => ShelfDuplicatesPage(
    duplicates: duplicates,
    onBook: openBook,
    onClose: onClose,
    pushed: pushed,
    covers: books.cover,
    origin: originOf,
    back: pushed ? null : back,
  );

  /// Shows the books of the author called [name] in the grid: those the index
  /// files under that name, or, where it spells the name another way, those
  /// that have its words.
  Future<void> _showAuthor(String name) async {
    final names = await authors(name);
    if (_disposed) return;
    final author = names.where((author) => author.name == name).firstOrNull;
    routes.closeAll();
    _selected = null;
    _book = null;
    _twice = false;
    grid.filter = author == null
        ? ShelfFilter(text: name)
        : ShelfFilter(author: author);
    _notify();
  }

  /// The authors whose names contain [matching].
  Future<List<ShelfName>> authors(String matching) =>
      _names((source) => source.authors(matching: matching));

  /// The series whose names contain [matching].
  Future<List<ShelfName>> series(String matching) =>
      _names((source) => source.series(matching: matching));

  Future<List<ShelfName>> _names(
    Future<List<ShelfName>> Function(ShelfGridSource source) ask,
  ) async {
    final source = await _source();
    return source == null || _disposed ? const [] : await ask(source);
  }

  /// **Add catalog**: the dialog, and the catalog it added on screen.
  /// Whether one was added.
  Future<bool> add() async {
    if (_disposed || !mounted()) return false;
    final added = await actions.add(context());
    if (added == null || _disposed) return false;
    _select(added.id);
    return true;
  }

  /// A catalog's **Edit**.
  Future<void> edit(Catalog catalog) async {
    if (_disposed || !mounted()) return;
    await actions.edit(context(), catalog);
  }

  /// A catalog's **Remove**: the library's books are what shows once it is
  /// gone.
  Future<void> remove(Catalog catalog) async {
    if (_disposed || !mounted()) return;
    final removed = await actions.remove(context(), catalog);
    if (removed && !_disposed && _selected == catalog.id) {
      _selected = null;
      _notify();
    }
  }

  /// Opens [catalog] on a page of its own.
  void _push(Catalog catalog) {
    unawaited(
      routes.push(
        context(),
        ShelfPageRoute(
          builder: (context) => CatalogBrowserPage(
            catalogs: catalogs,
            catalogId: catalog.id,
            actions: actions,
            opener: opener,
            downloads: downloads,
            thumbnail: thumbnail,
            routes: routes,
          ),
        ),
      ),
    );
  }

  /// The **Catalogs** button: the page that lists them, over the shell.
  void openCatalogs() {
    if (_disposed || !mounted()) return;
    unawaited(
      routes.push(
        context(),
        ShelfPageRoute(
          builder: (context) => ShelfCatalogsPage(
            catalogs: catalogs,
            actions: actions,
            onOpen: _push,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    catalogs.removeListener(_notify);
    if (back?.first == selection.takeBack) back?.first = null;
    bookActions.dispose();
    selection.dispose();
    grid.dispose();
    duplicates.dispose();
    books.dispose();
    if (downloads case final ChangeNotifier notifier) notifier.dispose();
    catalogs.dispose();
    super.dispose();
  }
}
