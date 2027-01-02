/// What one open library offers the Shelf (#1522): its books as the index
/// has them, the reading of what each book says about itself, and a signal
/// when the rows changed.
library;

import 'dart:async';

import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/shelf/book_descriptions.dart';
import 'package:niman/src/shelf/book_file_reader.dart';
import 'package:niman/src/shelf/covers/book_covers.dart';
import 'package:niman/src/shelf/duplicates/dismissed_books.dart';
import 'package:niman/src/shelf/duplicates/library_book_duplicates.dart';
import 'package:niman/src/shelf/grid/library_shelf_grid.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_queue.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/shelf/shelf_timer.dart';

/// What the Shelf is given of a library's index: the index, what runs a write
/// for the index to wait for it before it closes, and the signal of its
/// writes.
typedef ShelfIndex = ({
  IndexDatabase index,
  ShelfBookWrites beside,
  Stream<void> changes,
});

/// The Shelf's side of one library.
///
/// Made with the library's session over its index, and gone with it
/// ([dispose], which stops the reading at once). Nothing is read, queried or
/// created until the Shelf asks: a user who never opens it pays nothing, and
/// no file kept only in the cloud is fetched for them.
final class LibraryShelf {
  /// The Shelf of the library at [root] over its index `_db`.
  ///
  /// `indexChanges` fires on every write of the index, which is how the books
  /// of a library that changed are found. `_beside` runs every write of the
  /// Shelf's, for the index to wait for it before it closes
  /// (`Indexer.beside`). `read` reads one book file,
  /// `holds` is where the files it opens are told to the views that rename
  /// or delete files, and `_timer` is how it waits.
  new({
    required this.root,
    required this._db,
    required Stream<void> indexChanges,
    this._beside = ShelfBookQueue.alone,
    ShelfBookRead read = readBookFile,
    FileHolds? holds,
    BookCovers? covers,
    this._timer = Timer.new,
    this.coalesce = const Duration(milliseconds: 250),
  }) : covers = covers ?? BookCovers(root: root, holds: holds),
       descriptions = BookDescriptions(root: root, holds: holds) {
    queries = ShelfBookQueries(_db);
    _grid = LibraryShelfGrid(root: root, db: _db);
    duplicates = LibraryBookDuplicates(
      root: root,
      db: _db,
      grid: _grid,
      beside: _beside,
      holds: holds,
    );
    _queue = ShelfBookQueue(
      store: ShelfBookStore(_db),
      beside: _beside,
      root: root,
      read: read,
      holds: holds,
      onWritten: _announce,
      timer: _timer,
    );
    _changed = [
      indexChanges.listen((_) {
        _queue.changed();
        _factsChanged();
      }),
      BookOrigins.changes.listen((changed) {
        if (changed == root) _factsChanged();
      }),
    ];
    ReadingProgress.written.addListener(_factsChanged);
  }

  /// The library's absolute path.
  final String root;

  /// How long after the rows changed [changes] fires, at the soonest: a run
  /// of changes is one signal.
  final Duration coalesce;

  /// What the Shelf reads of the books from the index. Once [want] has
  /// completed: until then an index from before the books may have no table
  /// for them.
  late final ShelfBookQueries queries;

  /// What the Shelf's grid asks for (#1523): as [queries], once [want] has
  /// completed.
  ShelfGridSource get grid => _grid;

  /// Finds the books that are there twice: as [queries], once [want] has
  /// completed.
  late final LibraryBookDuplicates duplicates;

  /// The books' covers, made when one is asked for and kept on the device.
  final BookCovers covers;

  /// What the books are about, read off their files when one is asked for.
  final BookDescriptions descriptions;

  final IndexDatabase _db;
  final ShelfBookWrites _beside;
  final ShelfTimer _timer;
  late final ShelfBookQueue _queue;
  late final List<StreamSubscription<Object?>> _changed;
  StreamSubscription<Set<String>>? _sync;
  late final LibraryShelfGrid _grid;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  Future<void>? _wanting;
  Timer? _announcing;
  bool _disposed = false;

  // How many runs hold the signal back, and whether one was asked meanwhile.
  int _quiet = 0;
  bool _asked = false;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// Fires when the books may have changed: one was read for its details,
  /// added, moved or removed, or what its reader made of it changed. One
  /// signal for a run of them; the Shelf asks [queries] and [grid] again.
  Stream<void> get changes => _changes.stream;

  /// Whether the library is closed and the Shelf with it.
  bool get isDisposed => _disposed;

  /// The Shelf is on its way to being shown: the index is made to have the
  /// books (an index from before them is filled from its rows), and the
  /// books that wait start to be read, newest first, one at a time. Completes
  /// when [queries] can be asked; the reading goes on behind it. Asking again
  /// is the same ask.
  Future<void> want() => _wanting ??= _want();

  Future<void> _want() async {
    try {
      await _beside(() => ensureShelfBooks(_db));
    } on Object catch (error) {
      // Asked again, it tries again.
      _wanting = null;
      if (!_disposed) _log.warning('the books were not made: $error');
      rethrow;
    }
    if (!_disposed) _queue.want();
  }

  /// Follows [changes], the library-relative paths the sync wrote here: a
  /// place read on another device, or where a book came from, is no note and
  /// no change of the index.
  void followSync(Stream<Set<String>> changes) {
    if (_disposed) return;
    unawaited(_sync?.cancel());
    _sync = changes.listen((paths) {
      if (paths.contains(ReadingPositions.filePath) ||
          paths.contains(BookOrigins.filePath)) {
        _factsChanged();
      } else if (paths.contains(DismissedBooks.filePath)) {
        _announce();
      }
    });
  }

  /// What is said of the books changed: the grid reads it again when asked.
  void _factsChanged() {
    _grid.forget();
    _announce();
  }

  /// The book at library-relative [path]; null when the index has none there.
  /// It starts no reading: a book is asked for by its reader as well, in a
  /// library whose Shelf nobody may ever open.
  Future<ShelfBook?> bookAt(String path) async {
    await _beside(() => ensureShelfBooks(_db));
    return (await queries.byPaths([path]))[path];
  }

  /// Whether the library has a book. It starts no reading: this is asked of a
  /// library whose Shelf nobody may ever open.
  Future<bool> hasBooks() async {
    await _beside(() => ensureShelfBooks(_db));
    return (await queries.page(
      order: ShelfBookOrder.title,
      limit: 1,
    )).books.isNotEmpty;
  }

  /// Runs [run], many changes to the books that are one to who looks at them:
  /// [changes] says nothing until it ends, and then once.
  Future<T> quietly<T>(Future<T> Function() run) async {
    _quiet++;
    try {
      return await run();
    } finally {
      if (--_quiet == 0 && _asked) {
        _asked = false;
        _announce();
      }
    }
  }

  void _announce() {
    if (_quiet > 0) {
      _asked = true;
      return;
    }
    // Before the Shelf asks there is nothing for it to look at again.
    if (_disposed || _wanting == null || _announcing != null) return;
    if (!_changes.hasListener) return;
    _announcing = _timer(coalesce, () {
      _announcing = null;
      if (!_disposed) _changes.add(null);
    });
  }

  /// Stops reading, at once: the files being read, for what they say or for
  /// their covers, are not waited for and nothing is written after.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _queue.stop();
    covers.close();
    ReadingProgress.written.removeListener(_factsChanged);
    for (final subscription in _changed) {
      unawaited(subscription.cancel());
    }
    unawaited(_sync?.cancel());
    _announcing?.cancel();
    _announcing = null;
    unawaited(_changes.close());
  }
}
