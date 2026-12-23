/// Follows a reader through one document and writes down where they are
/// (#281), for a pane to feed as its view moves.
///
/// A place is written once the reader rests, and when the pane lets the
/// document go. A place the view merely settled on is not written: a
/// document opened and not moved is not a reading, and must not outdate,
/// by its newer time, the place another device wrote.
library;

import 'dart:async';

import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';

/// The reading position of the document at one path.
final class ReadingTracker {
  /// Follows the document at [path], an absolute path, among [positions];
  /// null positions, or a path outside their library, keep nothing.
  new(ReadingPositions? positions, String path)
    : _store = positions,
      _key = positions?.keyOf(path),
      _root = positions?.root;

  /// Follows the document under a key among the positions of a store; a
  /// null store or key keeps nothing.
  new keyed(this._store, this._key) : _root = null;

  /// How long the reader rests before the place is written down.
  static const Duration restDelay = Duration(seconds: 1);

  final PositionStore? _store;
  final String? _key;

  /// The library the document is in, whose reading time it counts in
  /// (#1576); null for one outside any.
  final String? _root;

  /// Whether the document was set where it was left: moves before are the
  /// view settling, not the reader.
  bool _placed = false;

  /// The place last written down, or found written when the document
  /// opened.
  BookLocation? _saved;

  /// Where the reader moved to, not yet written down.
  BookLocation? _unsaved;

  /// How far through the document the reader was at [_unsaved], when known.
  double? _unsavedProgress;

  /// The chapter of the book the reader was in at [_unsaved], when known.
  ReadingChapter? _unsavedChapter;
  Timer? _timer;

  /// Where the document was left, or null.
  Future<BookLocation?> read() async {
    final store = _store;
    final key = _key;
    if (store == null || key == null) return null;
    return await store.read(key);
  }

  /// The document is set: at [location], where it was left, or at its
  /// start when null. The moves from here on are the reader's.
  void placed(BookLocation? location) {
    _saved = location;
    _placed = true;
    _tellMoved();
  }

  /// The document is read again from [start], null while it is being opened:
  /// the place it was left at is no more, written down or not.
  void startedOver(BookLocation? start) {
    _timer?.cancel();
    _unsaved = null;
    _unsavedProgress = null;
    _unsavedChapter = null;
    _saved = start;
  }

  /// The reader is at [here].
  void moved(BookLocation here, {double? progress, ReadingChapter? chapter}) {
    if (!_placed || _key == null) return;
    _tellMoved();
    _timer?.cancel();
    if (here.isNear(_saved)) {
      _unsaved = null;
      return;
    }
    _unsaved = here;
    _unsavedProgress = progress;
    _unsavedChapter = chapter;
    _timer = Timer(restDelay, _write);
  }

  /// Writes down where the reader moved to, if they moved: the pane is
  /// letting the document go.
  void flush() {
    _write();
    if (_root case final root? when _placed && _key != null) {
      ActivityFeed.tell(ReaderLeft(root));
    }
  }

  void _tellMoved() {
    if (_root case final root? when _key != null) {
      ActivityFeed.tell(ReaderMoved(root));
    }
  }

  void _write() {
    _timer?.cancel();
    final here = _unsaved;
    final progress = _unsavedProgress;
    final chapter = _unsavedChapter;
    final store = _store;
    final key = _key;
    _unsaved = null;
    _unsavedProgress = null;
    _unsavedChapter = null;
    if (here == null || store == null || key == null) return;
    _saved = here;
    unawaited(
      store
          .write(key, here, progress: progress, chapter: chapter)
          .then((_) => ReadingProgress.written.value++),
    );
  }
}
