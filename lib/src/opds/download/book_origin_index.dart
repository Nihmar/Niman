/// Which catalog entries are in the library (#1521).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/download/book_in_library.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:path/path.dart' as p;

/// The answer to "is this entry of this catalog in the library, and where":
/// a snapshot of `.niman/books.json` over the files that are still there,
/// built on a background isolate and read synchronously, so a page of rows
/// asks nothing at the time it is drawn.
///
/// [find] answers from the snapshot. The snapshot is made by [refresh] (the
/// first call is what loads it) and made again, by itself, when this app
/// records, moves or drops an origin ([BookOrigins.changes]) and when a sync
/// brings `books.json` or one of the books it names (`syncChanges`). The
/// index is a [ChangeNotifier]: it tells when the snapshot changed, so a row
/// that read "Download" can read "In the library".
///
/// A book is in the snapshot only if its file exists when the snapshot was
/// made: an entry for a file that has not arrived yet, or that is gone, is
/// not. When the same entry was taken twice (an EPUB and a PDF), the later
/// is the answer.
final class BookOriginIndex extends ChangeNotifier {
  /// The index of the library at [root]; [syncChanges] is the stream of the
  /// library-relative paths a sync wrote locally, when there is one.
  new({required this.root, Stream<Set<String>>? syncChanges}) {
    _subscriptions = [
      BookOrigins.changes.listen((changed) {
        if (changed == root) unawaited(refresh());
      }),
      ?syncChanges?.listen((paths) {
        if (paths.contains(BookOrigins.filePath) ||
            paths.any(_candidates.contains)) {
          unawaited(refresh());
        }
      }),
    ];
  }

  /// The library's absolute path.
  final String root;

  late final List<StreamSubscription<Object?>> _subscriptions;
  Map<String, BookInLibrary> _snapshot = const {};
  Set<String> _candidates = const {};
  bool _loaded = false;
  bool _disposed = false;
  Future<void>? _running;
  bool _again = false;

  static const AppLogger _log = AppLogger(name: 'opds-origins');

  /// Whether the snapshot has been made once.
  bool get isLoaded => _loaded;

  /// The book taken from the entry [entryId] of the catalog [catalogId], when
  /// its file is in the library; null otherwise, and before the first
  /// [refresh].
  BookInLibrary? find(String catalogId, String entryId) =>
      _snapshot[_key(catalogId, entryId)];

  /// Where the book of [entryId] of [catalogId] is, library-relative, or null.
  String? pathOf(String catalogId, String entryId) =>
      find(catalogId, entryId)?.path;

  /// Makes the snapshot again from `books.json` and the files on disk, on a
  /// background isolate. Calls that come while it runs are served by one more
  /// run, not one each. Tells its listeners when the answer changed.
  Future<void> refresh() {
    if (_disposed) return Future<void>.value();
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _run();
  }

  Future<void> _run() async {
    try {
      do {
        _again = false;
        final read = await _read(root);
        if (_disposed) return;
        final next = {
          for (final book in read.books)
            _key(book.origin.catalogId, book.origin.entryId): book,
        };
        _candidates = read.candidates;
        final changed = !_loaded || !mapEquals(next, _snapshot);
        _snapshot = next;
        _loaded = true;
        if (changed) notifyListeners();
      } while (_again && !_disposed);
    } on Object catch (error) {
      _log.warning('could not read the books of a library: $error');
    } finally {
      _running = null;
    }
  }

  /// The books named in `books.json` whose files are there, the latest taking
  /// of an entry first, and every path the file names.
  static Future<({List<BookInLibrary> books, Set<String> candidates})> _read(
    String root,
  ) => Isolate.run(() {
    final (:entries, problem: _) = LibraryStateFile.readBlocking(
      root,
      BookOrigins.filePath,
    );
    final candidates = <String>{};
    final newest = <String, BookInLibrary>{};
    for (final MapEntry(:key, :value) in entries.entries) {
      final origin = BookOrigin.fromJson(value);
      if (origin == null) continue;
      candidates.add(key);
      if (!File(p.joinAll([root, ...key.split('/')])).existsSync()) continue;
      final id = _key(origin.catalogId, origin.entryId);
      final held = newest[id];
      if (held == null || origin.at.isAfter(held.origin.at)) {
        newest[id] = BookInLibrary(path: key, origin: origin);
      }
    }
    return (books: newest.values.toList(), candidates: candidates);
  });

  static String _key(String catalogId, String entryId) =>
      '$catalogId\u0000$entryId';

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
