import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// The library's books as the Shelf on screen asks for them (#1522).
///
/// Making one is the Shelf being opened: the books of the library start to be
/// read. It follows the library: when the session opens another one, or makes
/// its index again, the books are that one's. It notifies when the books may
/// have changed.
final class ShelfLibraryBooks extends ChangeNotifier {
  /// The books of [session]'s library.
  new(this.session) {
    _events = session.events.listen((_) => _follow());
    _bind();
  }

  /// The open library.
  final LibrarySession session;

  static const AppLogger _log = AppLogger(name: 'shelf');

  late final StreamSubscription<int> _events;
  StreamSubscription<void>? _changes;
  LibraryShelf? _shelf;
  bool _disposed = false;

  /// The books at library-relative [paths], by path; those the index does not
  /// know are left out, and all of them are while no library is open.
  Future<Map<String, ShelfBook>> byPaths(Iterable<String> paths) async {
    final shelf = _shelf;
    if (shelf == null) return const {};
    await shelf.want();
    return await shelf.queries.byPaths(paths);
  }

  /// Asks for the cover of [book].
  CoverRequest cover(ShelfBook book) =>
      _shelf?.covers.request(book) ?? CoverRequest.answered(null);

  /// Takes up the library's books when the session has changed them.
  void _follow() {
    if (_disposed || session.librarySettings.shelf == _shelf) return;
    _bind();
    notifyListeners();
  }

  void _bind() {
    unawaited(_changes?.cancel());
    final shelf = _shelf = session.librarySettings.shelf;
    _changes = shelf?.changes.listen((_) => notifyListeners());
    if (shelf != null) unawaited(_want(shelf));
  }

  Future<void> _want(LibraryShelf shelf) async {
    try {
      await shelf.want();
    } on Object catch (error) {
      // The next ask for the books tries again.
      if (!shelf.isDisposed) _log.warning('no books to show: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events.cancel());
    unawaited(_changes?.cancel());
    super.dispose();
  }
}
