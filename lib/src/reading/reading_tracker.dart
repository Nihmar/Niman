/// Follows a reader through one document and writes down where they are
/// (#281), for a pane to feed as its view moves.
///
/// A place is written once the reader rests, and when the pane lets the
/// document go. A place the view merely settled on is not written: a
/// document opened and not moved is not a reading, and must not outdate,
/// by its newer time, the place another device wrote.
///
/// A document read in incognito (`IncognitoReading`) is followed all the
/// same, and nothing of it is written: every reader passes here, so this is
/// where the mode is heeded, and nowhere else.
library;

import 'dart:async';

import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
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

  /// Where the reader moved to, not yet written down, how far through the
  /// document that is and in which chapter of a book, when known.
  HeldPlace? _unsaved;

  /// Whether the reader moved to [_unsaved] in incognito.
  bool _unsavedIncognito = false;
  Timer? _timer;

  /// The last write, for what reads the place back.
  Future<void>? _writing;

  /// Whether the document was read in incognito since it was last set. It
  /// outlives the mode, which may end under a view still moving — a tab that
  /// is closing —: what is read then is still not the reader's place.
  bool get readIncognito => _incognito;
  bool _incognito = false;

  /// The document, as `IncognitoReading` knows it; null when nothing is kept
  /// of it, and there is nothing to keep back.
  ReadingId? get id => switch ((_store, _key)) {
    (_?, final key?) => (root: _root, key: key),
    _ => null,
  };

  /// Whether what is read now is kept back.
  bool _isIncognito() {
    final id = this.id;
    if (id != null && IncognitoReading.shared.isOn(id)) _incognito = true;
    return _incognito;
  }

  /// Where the document was left, or null; in incognito, where the reader
  /// had got to, when a view before this one got them anywhere.
  Future<BookLocation?> read() async {
    final id = this.id;
    if (id != null && _isIncognito()) {
      final held = IncognitoReading.shared.held(id);
      if (held != null) return held.location;
    }
    return await _left();
  }

  /// Where the store says the document was left, once what was being written
  /// is.
  Future<BookLocation?> _left() async {
    final store = _store;
    final key = _key;
    if (store == null || key == null) return null;
    if (_writing case final writing?) await writing;
    return await store.read(key);
  }

  /// The document is set: at [location], where it was left, or at its
  /// start when null. The moves from here on are the reader's.
  void placed(BookLocation? location) {
    _saved = location;
    _placed = true;
    told();
  }

  /// The document is read again from [start], null while it is being opened:
  /// the place it was left at is no more, written down or not.
  void startedOver(BookLocation? start) {
    stayHere(keep: false);
    _saved = start;
  }

  /// The reader is at [here].
  void moved(BookLocation here, {double? progress, ReadingChapter? chapter}) {
    if (!_placed || _key == null) return;
    final incognito = _isIncognito();
    // The place reached before the mode was turned on is the book's.
    if (_unsaved != null && _unsavedIncognito != incognito) _write();
    told();
    _timer?.cancel();
    if (here.isNear(_saved)) {
      _unsaved = null;
      return;
    }
    _unsaved = (location: here, progress: progress, chapter: chapter);
    _unsavedIncognito = incognito;
    _timer = Timer(restDelay, _write);
  }

  /// Writes down where the reader moved to, if they moved: the pane is
  /// letting the document go.
  void flush() {
    _write();
    if (_root case final root?
        when _placed && _key != null && !_isIncognito()) {
      ActivityFeed.tell(ReaderLeft(root));
    }
  }

  /// Counts the time read (#1576): the document moved under the reader, or,
  /// [aloud], a voice goes on reading it. In incognito it is not counted.
  void told({bool aloud = false}) {
    if (_root case final root? when _key != null && !_isIncognito()) {
      ActivityFeed.tell(ReaderMoved(root, aloud: aloud));
    }
  }

  /// Whether the reader has got, in incognito, to another place than the one
  /// the document was left at.
  Future<bool> strayed() async {
    _write();
    final id = this.id;
    final held = id == null ? null : IncognitoReading.shared.held(id);
    return held != null && !held.location.isNear(await _left());
  }

  /// Ends the incognito where the reader is: with [keep], the place they got
  /// to is written down as any other.
  void stayHere({required bool keep}) {
    keep ? _write() : _drop();
    final id = this.id;
    if (id == null) return;
    final held = IncognitoReading.shared.held(id);
    _incognito = false;
    IncognitoReading.shared.end(id);
    if (keep && held != null) _keep(held);
  }

  /// Ends the incognito, and answers where the document was left, for the
  /// view to go back to and then say so ([placed]): its moves until then are
  /// not the reader's.
  Future<BookLocation?> goBack() {
    _drop();
    _placed = false;
    _incognito = false;
    if (id case final id?) IncognitoReading.shared.end(id);
    return _left();
  }

  void _drop() {
    _timer?.cancel();
    _unsaved = null;
  }

  void _write() {
    final here = _unsaved;
    _drop();
    if (here == null) return;
    _saved = here.location;
    if (!_unsavedIncognito) return _keep(here);
    if (id case final id?) IncognitoReading.shared.hold(id, here);
  }

  void _keep(HeldPlace here) {
    final store = _store;
    final key = _key;
    if (store == null || key == null) return;
    _writing = store
        .write(
          key,
          here.location,
          progress: here.progress,
          chapter: here.chapter,
        )
        .then((_) => ReadingProgress.written.value++);
  }
}
