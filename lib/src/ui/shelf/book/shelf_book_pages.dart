/// The pages of the library's books, as the Shelf shows them (#1524): beside
/// its column, or pushed over the shell.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/shelf/book/library_local_books.dart';
import 'package:niman/src/shelf/book/local_book_batch.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/library_verdicts.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/cover/set_cover_flow.dart';
import 'package:niman/src/ui/shelf/details/edit_details_flow.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_flow.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_library_books.dart';
import 'package:path/path.dart' as p;

/// Makes the pages over the books of one session's libraries.
final class ShelfBookPages {
  /// Pages of [books], through what the shell gives ([host]).
  ///
  /// [open] opens a file of the library in its reader, the Shelf's own pages
  /// taken away first, and [leave] only takes them away. [catalogName] names
  /// the catalog of an id, null for one that is gone, and [onAuthor] shows an
  /// author's books. [delete] deletes the book at a path as the grid does,
  /// and says whether it went; null where nothing can be deleted.
  new({
    required this.books,
    required this.host,
    required this.open,
    required this.leave,
    required this.catalogName,
    required this.onAuthor,
    this.delete,
  });

  /// The library's books, as the Shelf on screen follows them.
  final ShelfLibraryBooks books;

  /// What the shell gives; null where there is none, and a place then opens
  /// as its file.
  final ShelfBookHost? host;

  /// Opens a file at its library-relative path.
  final ValueChanged<String> open;

  /// Takes the pages the Shelf pushed off the screen.
  final VoidCallback leave;

  /// The name of a catalog.
  final String? Function(String catalogId) catalogName;

  /// Shows the books of an author.
  final ValueChanged<String> onAuthor;

  /// Deletes the book at a library-relative path; whether it went.
  final Future<bool> Function(String path)? delete;

  LibrarySession get _session => books.session;

  /// What writes to many books of the library open now: the pages' own queue,
  /// so that no two writes run over each other. Null while no library is open.
  LocalBookBatch? get batch => switch (_session.librarySettings.shelf) {
    final shelf? => _sourceOf(shelf),
    null => null,
  };

  /// The books of the library open now, and the Shelf they are of: one for
  /// each library, for its writes to run one after another.
  (LibraryShelf, LibraryLocalBooks)? _source;

  LibraryLocalBooks _sourceOf(LibraryShelf shelf) {
    final held = _source;
    if (held != null && held.$1 == shelf) return held.$2;
    final session = _session;
    final unsaved = host?.unsaved;
    final source = LibraryLocalBooks(
      shelf: shelf,
      verdicts: () => libraryVerdicts(session),
      annotates: () => libraryAnnotates(session),
      beforeWrite: unsaved == null
          ? null
          : (note) => unsaved.saveUnder(p.join(shelf.root, note)),
      onWritten: (notes) {
        session.notify();
        // Their editors look at them again, whichever pane they are in.
        if (notes.isNotEmpty) {
          unsaved?.notifyDiskChanged({
            for (final note in notes) p.join(shelf.root, note),
          });
        }
      },
    );
    _source = (shelf, source);
    return source;
  }

  /// The page of [book], left through [onClose]; [pushed] on a route of its
  /// own, or else beside the Shelf's column, where [back] offers it the
  /// system's Back. Null while no library is open.
  Widget? page(
    ShelfBook book, {
    required VoidCallback onClose,
    required bool pushed,
    ShelfBack? back,
  }) {
    final shelf = _session.librarySettings.shelf;
    if (shelf == null) return null;
    return LocalBookPage(
      // Another book, or the same path in another library, is another page.
      key: ValueKey((shelf, book.path)),
      source: _sourceOf(shelf),
      book: book,
      bookPath: p.join(shelf.root, book.path),
      changed: books,
      unsaved: host?.unsaved,
      covers: books.cover,
      catalogName: catalogName,
      onOpen: () => open(book.path),
      onReadAgain: () => unawaited(_readAgain(shelf, book.path)),
      onReadIncognito: switch (host?.readIncognito) {
        final read? => () {
          leave();
          read(book.path);
        },
        null => null,
      },
      onOpenNote: open,
      onOpenPlace: (place) {
        final openPlace = host?.openPlace;
        if (openPlace == null) return open(book.path);
        leave();
        openPlace(book.path, place.toFragment());
      },
      onAuthor: onAuthor,
      onEditDetails: canRewriteBook(book)
          ? (context, book) => unawaited(
              showEditDetailsFlow(context, session: _session, book: book),
            )
          : null,
      onSetCover: canRewriteBook(book)
          ? (context, book) => unawaited(
              showSetCoverFlow(
                context,
                session: _session,
                book: book,
                covers: books.cover,
              ),
            )
          : null,
      onDelete: switch (delete) {
        final delete? => () => delete(book.path),
        null => null,
      },
      onClose: onClose,
      pushed: pushed,
      back: back,
    );
  }

  Future<void> _readAgain(LibraryShelf shelf, String path) async {
    await ReadingPositions(shelf.root).startOver(path);
    ReadingProgress.written.value++;
    // The library may have been left meanwhile.
    if (!shelf.isDisposed) open(path);
  }
}
