import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/shelf_timer.dart';

/// Asks for the duplicates of the library open now; null while there is none.
typedef BookDuplicatesSourceFn = Future<BookDuplicatesSource?> Function();

/// Keeps the book at a path of a group in the place of the others.
typedef KeepBook = Future<void> Function(BookDuplicates group, String kept);

/// The duplicate books the Shelf lists, and the one of each group to keep.
///
/// Nothing is searched until somebody looks ([look]), and while somebody does
/// the groups follow the library.
final class ShelfDuplicates extends ChangeNotifier {
  /// The duplicates [_source] finds, again some time after [_changed] tells.
  /// [_trash] says whether the library's trash is on, and [_keep] keeps a
  /// book: null where nothing can be taken away.
  new({
    required this._source,
    required this._changed,
    required this._trash,
    required this._keep,
    this._timer = Timer.new,
  }) {
    _changed.addListener(_onChanged);
  }

  final BookDuplicatesSourceFn _source;
  final Listenable _changed;
  final Future<bool> Function() _trash;
  final KeepBook? _keep;
  final ShelfTimer _timer;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// How long after a change the books are compared again: they are all of the
  /// library's, and while it reads them one changes at a time.
  static const Duration follow = Duration(seconds: 2);

  BookDuplicatesFound? _found;
  bool _failed = false;
  bool _trashOn = true;
  bool _stale = true;
  bool _again = false;
  bool _disposed = false;
  DuplicateStop? _stop;
  Timer? _waiting;
  BookDuplicates? _keeping;

  /// The books picked to be kept, by path.
  final Set<String> _picked = {};

  /// What the last search found; null before the first ended.
  BookDuplicatesFound? get found => _found;

  /// Whether the last search ended in an error.
  bool get hasFailed => _failed;

  /// Whether the library's trash is on: with it off no book is taken away.
  bool get isTrashOn => _trashOn;

  /// Whether a book can be kept in the place of others now.
  bool get canKeep => _keep != null && _trashOn && _keeping == null;

  /// Whether the others of [group] are being taken away.
  bool isKeeping(BookDuplicates group) => identical(_keeping, group);

  /// The book of [group] to keep: the first unless another was picked.
  BookDuplicate keptOf(BookDuplicates group) => group.books.firstWhere(
    (book) => _picked.contains(book.path),
    orElse: () => group.books.first,
  );

  /// Picks the book at [path] as the one of [group] to keep.
  void pick(BookDuplicates group, String path) {
    _picked
      ..removeAll([for (final book in group.books) book.path])
      ..add(path);
    notifyListeners();
  }

  /// Somebody looks at the duplicates: they are searched for, unless nothing
  /// changed since they were.
  void look() {
    if (_stale) unawaited(search());
  }

  void _onChanged() {
    _stale = true;
    if (_disposed || !hasListeners || _waiting != null) return;
    _waiting = _timer(follow, () {
      _waiting = null;
      if (!_disposed && hasListeners) unawaited(search());
    });
  }

  /// Searches the library, once more after the search under way.
  Future<void> search() async {
    _again = true;
    if (_stop != null) return;
    final stop = _stop = DuplicateStop();
    try {
      while (_again && !_disposed) {
        _again = false;
        _stale = false;
        final trash = await _trash();
        final source = await _source();
        final found = source == null
            ? (groups: <BookDuplicates>[], aside: <BooksSetAside>[], waiting: 0)
            : await source.find(stop: stop);
        if (_disposed || found == null) return;
        _trashOn = trash;
        _found = found;
        _failed = false;
        notifyListeners();
      }
    } on Object catch (error) {
      if (_disposed) return;
      _log.warning('the duplicate books could not be looked for: $error');
      _failed = true;
      _stale = true;
      notifyListeners();
    } finally {
      _stop = null;
    }
  }

  /// Keeps the book picked of [group] in the place of the others.
  Future<void> keepOne(BookDuplicates group) async {
    final keep = _keep;
    if (!canKeep || keep == null) return;
    _keeping = group;
    notifyListeners();
    try {
      await keep(group, keptOf(group).path);
      await search();
    } finally {
      _keeping = null;
      if (!_disposed) notifyListeners();
    }
  }

  /// Remembers that the books of [group] are no duplicates; the key to take
  /// that back by, null when it could not be remembered.
  Future<String?> setAside(BookDuplicates group) async {
    final key = await (await _source())?.setAside(group);
    if (!_disposed) await search();
    return key;
  }

  /// Has the group of [key] be duplicates again.
  Future<void> takeBack(String key) async {
    await (await _source())?.takeBack(key);
    if (!_disposed) await search();
  }

  @override
  void dispose() {
    _disposed = true;
    _stop?.ask();
    _waiting?.cancel();
    _changed.removeListener(_onChanged);
    super.dispose();
  }
}
