/// What one open library offers the Shelf (#1522): its books as the index
/// has them, the reading of what each book says about itself, and a signal
/// when the rows changed.
library;

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_file_reader.dart';
import 'package:niman/src/shelf/covers/book_covers.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_queue.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/shelf/shelf_timer.dart';

/// What the Shelf is given of a library's index: the index, what runs a write
/// for the index to wait for it before it closes, and the signal of its
/// writes.
typedef ShelfIndex = ({
  GeneratedDatabase index,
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
  }) : covers = covers ?? BookCovers(root: root, holds: holds) {
    queries = ShelfBookQueries(_db);
    _queue = ShelfBookQueue(
      store: ShelfBookStore(_db),
      beside: _beside,
      root: root,
      read: read,
      holds: holds,
      onWritten: _announce,
      timer: _timer,
    );
    _index = indexChanges.listen((_) {
      _queue.changed();
      _announce();
    });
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

  /// The books' covers, made when one is asked for and kept on the device.
  final BookCovers covers;

  final GeneratedDatabase _db;
  final ShelfBookWrites _beside;
  final ShelfTimer _timer;
  late final ShelfBookQueue _queue;
  late final StreamSubscription<void> _index;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  Future<void>? _wanting;
  Timer? _announcing;
  bool _disposed = false;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// Fires when the books' rows may have changed: a book was read, one was
  /// added, moved or removed. One signal for a run of them; the Shelf asks
  /// [queries] again.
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

  void _announce() {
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
    unawaited(_index.cancel());
    _announcing?.cancel();
    _announcing = null;
    unawaited(_changes.close());
  }
}
