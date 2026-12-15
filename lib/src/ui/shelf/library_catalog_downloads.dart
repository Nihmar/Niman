import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';

/// The rows of a catalog, answered from the library's own books (#1521): a
/// book being downloaded, a book that is a file of the library, and what
/// **Download**, **Cancel** and **Read** do.
///
/// It owns nothing that matters: the downloads belong to the library
/// (`LibraryBooks`), so one goes on when the page that started it is gone.
/// This only listens to them, and follows the library when another is
/// opened.
final class LibraryCatalogDownloads extends ChangeNotifier
    implements CatalogDownloads {
  /// The answers over [catalogs]' library. [open] opens the book kept at a
  /// library-relative path, [readOnline] reads a comic a catalog serves page
  /// by page; the folder and the unknown author's folder are
  /// named by [defaultFolder] and [unknownAuthor], in the language of the
  /// moment.
  new({
    required this.catalogs,
    required this.open,
    required this.readOnline,
    required this.defaultFolder,
    required this.unknownAuthor,
  }) {
    catalogs.addListener(_follow);
    _follow();
  }

  /// The library's catalogs, which says when the library has changed.
  final ShelfCatalogs catalogs;

  /// Opens the book kept at a library-relative path.
  final ValueChanged<String> open;

  /// Reads a comic a catalog serves page by page, without downloading it.
  final void Function(Catalog catalog, OpdsEntry entry) readOnline;

  /// The name of the books folder, in the app's language.
  final String Function() defaultFolder;

  /// The name of the folder of a book with no author.
  final String Function() unknownAuthor;

  LibraryBooks? _books;
  bool _refreshed = false;

  void _follow() {
    final books = catalogs.books;
    if (identical(books, _books)) return;
    _books?.downloads.removeListener(notifyListeners);
    _books?.origins.removeListener(notifyListeners);
    _books = books;
    _refreshed = false;
    books?.downloads.addListener(notifyListeners);
    books?.origins.addListener(notifyListeners);
    notifyListeners();
  }

  @override
  CatalogRowState stateOf(Catalog catalog, OpdsEntry entry) {
    final books = _books;
    if (books != null) {
      final running = books.downloads.activeFor(catalog.id, entry.id);
      if (running != null) {
        return CatalogDownloading(running.progress.value.fraction);
      }
      // Read on the first row drawn, not before: opening a library, or the
      // Shelf, reads nothing of the books.
      if (!_refreshed) {
        _refreshed = true;
        unawaited(books.origins.refresh());
      }
      final kept = books.origins.find(catalog.id, entry.id);
      if (kept != null) return CatalogInLibrary(kept.path);
    }
    return CatalogRowState.of(entry);
  }

  @override
  VoidCallback? downloadOf(
    Catalog catalog,
    OpdsEntry entry,
    OpdsAcquisition format,
  ) {
    final books = _books;
    if (books == null || !format.isOpenable) return null;
    return () => books.download(
      catalog: catalog,
      entry: entry,
      acquisition: format,
      defaultFolder: defaultFolder(),
      unknownAuthor: unknownAuthor(),
    );
  }

  @override
  VoidCallback? cancelOf(Catalog catalog, OpdsEntry entry) =>
      _books?.downloads.activeFor(catalog.id, entry.id)?.cancel;

  @override
  VoidCallback? readOf(Catalog catalog, OpdsEntry entry) {
    final path = _books?.origins.pathOf(catalog.id, entry.id);
    return path == null ? null : () => open(path);
  }

  @override
  VoidCallback? readOnlineOf(Catalog catalog, OpdsEntry entry) =>
      _books == null || entry.pageStream == null
      ? null
      : () => readOnline(catalog, entry);

  @override
  void dispose() {
    catalogs.removeListener(_follow);
    _books?.downloads.removeListener(notifyListeners);
    _books?.origins.removeListener(notifyListeners);
    super.dispose();
  }
}
