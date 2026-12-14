/// The books of an open library, read into their own index while the
/// library's `searchBooks` switch is on (#1510).
///
/// The switch is the library's setting, watched here: on, the books' file is
/// opened and the queue reads the shelf into it; off, the queue stops, the
/// file is closed and deleted. Closing the library stops the queue and keeps
/// the file, which the next open resumes from. The changes of the switch, of
/// the library and of the index are taken one after the other, so a switch
/// turned off and on again never has two queues on one file, and a queue of
/// one library never runs on another opened meanwhile: each has its own
/// connection, its own progress and its own end.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/db/book_index_files.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/books/book_queue.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_shelf.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/books/pdf_parts.dart';
import 'package:niman/src/search/tokens/stem_language.dart';

/// What a library gives the books' reading to work with.
typedef BooksHost = ({
  String? Function() root,
  IndexDatabase? Function() index,
  Set<StemLanguage> Function() languages,
  ValueListenable<bool> Function() enabled,
  Stream<void> indexChanges,
});

/// The reading of the open library's books.
final class LibraryBooks {
  /// Books of the library [host] describes; the file is made with [locate]
  /// (null — a test with no index file — reads nothing), pdfium started with
  /// [startPdfium] and the converted EPUBs found in [cacheDir]. A test hands
  /// the [progress] it watches.
  new({
    required this.host,
    required this.locate,
    required this.cacheDir,
    required this.startPdfium,
    ValueNotifier<BookCounts?>? progress,
  }) : _progress = progress ?? ValueNotifier(null);

  /// The open library.
  final BooksHost host;

  /// Where a library's books file is, or null where there is none.
  final Future<File> Function(String libraryPath)? locate;

  /// Where the converted EPUBs are kept.
  final Future<String> Function() cacheDir;

  /// Starts pdfium.
  final PdfiumStarter startPdfium;

  static const AppLogger _log = AppLogger(name: 'books');

  /// What the queue has done in the open library; null while it reads
  /// nothing: the switch is off, or no library is open.
  ValueListenable<BookCounts?> get progress => _progress;
  final ValueNotifier<BookCounts?> _progress;

  Future<void> _chain = Future<void>.value();
  _Reading? _reading;
  ValueListenable<bool>? _watched;
  StreamSubscription<void>? _changes;
  int _session = 0;

  /// A library was opened: the books are read if its switch is on, and are
  /// from now on whenever it is.
  void attach() {
    final session = ++_session;
    final switchOf = host.enabled();
    _watched = switchOf..addListener(_follow);
    _changes = host.indexChanges.listen((_) => _reading?.queue.changed());
    unawaited(_turn(() => _apply(session, switchOf.value)));
  }

  /// The library is closing: the queue stops, and the file is kept for the
  /// next open.
  Future<void> detach() {
    _session++;
    _watched?.removeListener(_follow);
    _watched = null;
    unawaited(_changes?.cancel());
    _changes = null;
    return _turn(() => _apply(_session, false, delete: false));
  }

  /// The stem languages of the library changed: every book is compared again
  /// with the ones it was stemmed with.
  void languagesChanged() => _reading?.queue.changed();

  void _follow() {
    final session = _session;
    final on = _watched?.value ?? false;
    unawaited(_turn(() => _apply(session, on)));
  }

  Future<void> _turn(Future<void> Function() change) =>
      _chain = _chain.then((_) => change()).catchError((Object error) {
        _log.warning('the books could not be followed: $error');
      });

  /// Makes the reading what [on] says, for the library of [session].
  Future<void> _apply(int session, bool on, {bool delete = true}) async {
    final running = _reading;
    if (!on || session != _session) {
      if (running == null) return;
      _reading = null;
      await running.close(delete: delete);
      if (_reading == null) _progress.value = null;
      return;
    }
    if (running != null) return;
    final root = host.root();
    final index = host.index();
    final place = locate;
    if (root == null || index == null || place == null) return;
    final file = bookIndexFileBeside(await place(root));
    final db = await openBookIndexFile(file);
    // The library closed, or the switch went off, while the file was opening.
    if (session != _session || !(_watched?.value ?? false)) {
      await db.close();
      return;
    }
    final store = BookStore(db);
    final reader = BookReader(
      root: root,
      cacheDir: cacheDir,
      startPdfium: startPdfium,
    );
    final queue = BookQueue(
      store: store,
      read: reader.read,
      shelf: () => shelfOf(index),
      languages: host.languages,
      root: root,
    );
    void forward() => _progress.value = queue.progress.value;
    queue.progress.addListener(forward);
    _reading = _Reading(
      file,
      db,
      queue,
      () => queue.progress.removeListener(forward),
    );
    queue.start();
    _log.info('books: reading the shelf of $root');
  }

  /// Releases what the object holds.
  Future<void> dispose() async {
    await detach();
    _progress.dispose();
  }
}

/// One library's reading: its file, its connection and its queue.
final class _Reading {
  const new(this.file, this.db, this.queue, this._unlisten);

  final File file;
  final BookIndexDatabase db;
  final BookQueue queue;
  final void Function() _unlisten;

  Future<void> close({required bool delete}) async {
    await queue.stop();
    _unlisten();
    queue.dispose();
    await db.close();
    if (delete) await deleteBookIndexFile(file);
  }
}
