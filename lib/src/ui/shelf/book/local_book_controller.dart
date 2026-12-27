import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/book/local_book_source.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// What a library book's page shows and does (#1524): the book as its source
/// reads it, read again whenever the library's books or notes may have
/// changed.
///
/// One read runs at a time. A signal that comes while it does asks for exactly
/// one more, and an answer that left before a write of this page settled is
/// dropped, so an older answer never replaces a newer one. A star or the read
/// state shows as soon as it is chosen and is written after; a write that
/// fails puts back what the note says and is reported to [onVerdictFailed].
final class LocalBookController extends ChangeNotifier {
  /// The page of the book at library-relative [path], read from `source`
  /// and again whenever `changed` notifies. [book] is what the Shelf knows of
  /// it already, shown until the first read lands.
  new({
    required this._source,
    required this.path,
    required this._book,
    required this._changed,
    this.onVerdictFailed,
    this._now = DateTime.now,
  }) {
    _changed.addListener(_onChanged);
    _changes = _source.changesOf(path).listen((_) => _onChanged());
    unawaited(_read());
  }

  static const AppLogger _log = AppLogger(name: 'shelf');

  final LocalBookSource _source;
  final Listenable _changed;
  final DateTime Function() _now;
  late final StreamSubscription<void> _changes;

  /// The book's library-relative path.
  final String path;

  /// Told when a star or the read state could not be written, once for the
  /// writes that were under way together.
  VoidCallback? onVerdictFailed;

  final ShelfBook _book;
  LocalBook? _loaded;
  String? _description;

  // Which content of the file was asked what it is about.
  ({String? fingerprint})? _described;
  bool _failed = false;
  bool _gone = false;
  bool _disposed = false;

  // An answer is dropped when a write came or settled after it was asked for.
  int _epoch = 0;
  bool _reading = false;
  bool _again = false;

  Future<bool> _tail = Future<bool>.value(true);
  int _pending = 0;
  bool _verdictFailed = false;
  bool _deleting = false;

  // What was chosen and is not in the note yet.
  ({int? value})? _chosenStars;
  ({DateTime? day})? _chosenDay;

  /// The book, as the last read has it; until then, as the Shelf knew it.
  ShelfBook get book => _loaded?.book ?? _book;

  /// What the last read found; null until one lands.
  LocalBook? get loaded => _loaded;

  /// Whether the first read has not landed.
  bool get isLoading => _loaded == null && !_failed && !_gone;

  /// Whether the last read failed; what was read before it is still shown.
  bool get hasFailed => _failed;

  /// Whether the library has no book at [path] any more.
  bool get isGone => _gone;

  /// Whether the library annotates: without it there is nothing to rate,
  /// review or mark.
  bool get annotates => _source.annotates;

  /// What the book says it is about; null when it does not, or was not read
  /// for it yet.
  String? get description => _description;

  /// The stars shown, 1 to 5; null for none.
  int? get stars =>
      _chosenStars != null ? _chosenStars!.value : _loaded?.verdict.rating;

  /// The day the book was read, as shown; null when it was not.
  DateTime? get finished =>
      _chosenDay != null ? _chosenDay!.day : _loaded?.verdict.finished;

  /// Whether the book is read, as shown.
  bool get isRead => finished != null;

  /// How far through the book the reader is, 0 to 1.
  double? get progress => _loaded?.progress;

  /// Whether the book is read, being read or not begun, as shown.
  ShelfReadState get state {
    if (_chosenDay == null) return _loaded?.state ?? ShelfReadState.unread;
    return ShelfReadState.of(
      finished: _chosenDay!.day != null,
      placed: progress != null,
      progress: progress,
    );
  }

  /// Whether the book has a place to read again from: it is begun or read.
  bool get hasPlace => state != ShelfReadState.unread || progress != null;

  /// What the note says of the review; empty when it says nothing.
  String get review => _loaded?.verdict.review ?? '';

  /// Why the book would not take a change of its details or its cover now;
  /// null when it would, or was not read yet.
  EpubNotRewritten? get rewriteBar => _loaded?.rewriteBar;

  /// The companion note, library-relative; null while the book has none.
  String? get companion => _loaded?.companion;

  /// The catalog the book came from; null for one added by hand.
  String? get catalogId => _loaded?.catalogId;

  /// The highlights and annotations, in the notes' order.
  List<AnnotationMark> get marks => _loaded?.marks ?? const [];

  /// The bookmarks (#1575), in the notes' order.
  List<AnnotationMark> get bookmarks => _loaded?.bookmarks ?? const [];

  /// Reads the book again after a failure.
  void retry() {
    if (_disposed) return;
    _failed = false;
    notifyListeners();
    _requestRead();
  }

  /// Gives the book [stars], 1 to 5, or none when null.
  Future<void> rate(int? stars) {
    if (!_takesVerdicts) return Future.value();
    _chosenStars = (value: stars);
    notifyListeners();
    return _write(() => _source.rate(path, stars), verdict: true);
  }

  /// Says the book was read today, or, when not [read], that it was not.
  Future<void> markRead({required bool read}) {
    if (!_takesVerdicts) return Future.value();
    _chosenDay = (day: read ? FileVerdict.dayOf(_now()) : null);
    notifyListeners();
    return _write(() => _source.markRead(path, read: read), verdict: true);
  }

  bool get _takesVerdicts =>
      !_disposed && !_deleting && annotates && _loaded != null;

  /// Deletes the book with [delete], which says whether it went; false while
  /// another is under way.
  ///
  /// The stars and the read state chosen before are written first, and none is
  /// taken until it ends: written after, they would make the note of a book
  /// that is gone.
  Future<bool> deleteWith(Future<bool> Function() delete) async {
    if (_deleting) return false;
    _deleting = true;
    try {
      await _tail;
      return await delete();
    } finally {
      _deleting = false;
    }
  }

  /// Makes [review] the review. It still writes after [dispose]: a review
  /// typed as the page went away is not lost. Throws when it cannot.
  Future<void> writeReview(String review) async {
    final ok = await _write(
      () => _source.writeReview(path, review),
      verdict: false,
    );
    if (!ok) throw StateError("The book's note could not be written");
  }

  // The writes run one after the other, in the order they were chosen.
  Future<bool> _write(Future<void> Function() write, {required bool verdict}) {
    _pending++;
    _epoch++;
    final run = _tail.then((_) async {
      try {
        await write();
        return true;
      } on Object catch (error) {
        _log.warning('a book of the Shelf could not be written: $error');
        return false;
      }
    });
    _tail = run;
    return run.then((ok) {
      _settled(ok: ok, verdict: verdict);
      return ok;
    });
  }

  void _settled({required bool ok, required bool verdict}) {
    _pending--;
    if (!ok && verdict) _verdictFailed = true;
    if (_pending > 0) return;
    // What was read before the last write does not know of it.
    _epoch++;
    if (_disposed) return;
    if (_verdictFailed) {
      _verdictFailed = false;
      // Back to what the note says.
      _chosenStars = null;
      _chosenDay = null;
      notifyListeners();
      onVerdictFailed?.call();
    }
    _requestRead();
  }

  void _onChanged() {
    if (_disposed) return;
    _requestRead();
  }

  void _requestRead() {
    if (_reading) {
      _again = true;
      return;
    }
    unawaited(_read());
  }

  Future<void> _read() async {
    _reading = true;
    final epoch = _epoch;
    try {
      final read = await _source.read(path);
      if (_disposed || epoch != _epoch) return;
      _land(read);
    } on Object catch (error) {
      if (_disposed || epoch != _epoch) return;
      _log.warning('a book of the Shelf could not be read: $error');
      _failed = true;
      notifyListeners();
    } finally {
      _reading = false;
      if (!_disposed && _again) {
        _again = false;
        unawaited(_read());
      }
    }
  }

  void _land(LocalBook? read) {
    _failed = false;
    _gone = read == null;
    if (read != null) {
      _loaded = read;
      unawaited(_describe(read.book));
      // What the note says now is what was chosen, unless a write is still
      // on its way.
      if (_pending == 0) {
        _chosenStars = null;
        _chosenDay = null;
      }
    }
    notifyListeners();
  }

  // Asked again when the file's content is another. What it said before is
  // shown until the answer comes.
  Future<void> _describe(ShelfBook book) async {
    final asked = (fingerprint: book.fingerprint);
    if (_described == asked) return;
    _described = asked;
    String? description;
    try {
      description = await _source.describe(book);
    } on Object catch (error) {
      _log.warning('a book of the Shelf could not be described: $error');
    }
    if (_disposed || _described != asked || _description == description) return;
    _description = description;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _changed.removeListener(_onChanged);
    unawaited(_changes.cancel());
    super.dispose();
  }
}
