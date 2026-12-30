/// What the panel of a replace in the whole book shows and does (#1537): the
/// search, a moment after the writer stops typing; the hits and which are
/// chosen; the ones that cannot be edited, found out in the background; and
/// the replacing, once the writer says so.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/chapter_editing.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/replace/replace_chapter.dart';
import 'package:niman/src/epub/replace/replace_hits.dart';
import 'package:niman/src/epub/replace/replace_index.dart';
import 'package:niman/src/epub/replace/replace_locks.dart';
import 'package:niman/src/epub/replace/replace_run.dart';
import 'package:niman/src/epub/replace/replace_ticks.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/ui/epub_find.dart';

/// The replace of one book, while its panel is open.
final class EpubReplaceController extends ChangeNotifier {
  /// Replaces in the book at [path], which the reader has as [_document] and
  /// edits in [session]; [stamp] is the file the reader read.
  new({
    required this.path,
    required this.session,
    required this.stamp,
    required this._document,
    this.delay = epubFindDelay,
  });

  /// The book's absolute path.
  final String path;

  /// The edits of the book, once it has any.
  final EpubEditSession? Function() session;

  /// The file the reader read.
  final DiskStamp? Function() stamp;

  /// How long the query rests before it is searched.
  final Duration delay;

  EpubDocument _document;
  final ReplaceIndex _index = ReplaceIndex();
  String _query = '';
  FindOptions _options = const FindOptions();
  String _replacement = '';
  String? _message;

  /// What [_hits] are of.
  List<ReplaceChapter> _chapters = const [];
  ({String query, FindOptions options}) _searched = (
    query: '',
    options: const FindOptions(),
  );
  ReplaceHits _hits = ReplaceHits.none;
  ReplaceTicks _ticks = ReplaceTicks(0);
  final Map<String, ({ReplaceChapter of, ReplaceLocks locks})> _locks = {};

  Timer? _timer;
  int _wanted = 0;
  int _answered = 0;
  bool _searches = false;
  bool _checks = false;
  int? _done;
  int _total = 0;
  bool _cancelled = false;
  bool _disposed = false;

  /// The words searched for.
  String get query => _query;

  /// What the query means: the case, whole words.
  FindOptions get options => _options;

  /// The words that take their place.
  String get replacement => _replacement;
  set replacement(String value) {
    if (value == _replacement) return;
    _replacement = value;
    _message = null;
    notifyListeners();
  }

  /// What kept the last replace from changing anything; null when nothing is
  /// to be said.
  String? get message => _message;
  set message(String? value) {
    _message = value;
    if (!_disposed) notifyListeners();
  }

  /// The hits, in reading order.
  ReplaceHits get hits => _hits;

  /// How many hits are chosen.
  int get chosen => _ticks.chosen;

  /// Whether every hit is chosen, or none (false), or some (null).
  bool? get allChosen => switch (_ticks.chosen) {
    0 => false,
    final n when n == _ticks.free => true,
    _ => null,
  };

  /// Whether any hit can be chosen.
  bool get canChoose => _ticks.free > 0 && !running;

  /// Whether the hits on show are not the query's yet.
  bool get searching => _wanted != _answered;

  /// Whether the replacing can start.
  bool get canReplace => chosen > 0 && !searching && !running;

  /// Whether the replacing is under way.
  bool get running => _done != null;

  /// How many chapters are worked out, of [total].
  int get done => _done ?? 0;

  /// How many chapters have a chosen hit.
  int get total => _total;

  /// Whether hit [index] is chosen.
  bool isChosen(int index) => _ticks[index];

  /// The chapter hit [index] is in, by its file.
  String fileOf(int index) => _chapters[_hits.chapterOf(index)].file;

  /// The paragraph hit [index] is in.
  String paragraphOf(int index) =>
      _chapters[_hits.chapterOf(index)].text.paragraph(_hits.leaves[index]);

  /// Why hit [index] cannot be replaced, and whether that is so of its whole
  /// chapter; null as far as is known.
  ({ChapterLock lock, bool whole})? lockOf(int index) {
    final locks = _locks[fileOf(index)]?.locks;
    final lock = locks?.of(_hits.leaves[index]);
    return lock == null ? null : (lock: lock, whole: locks!.whole != null);
  }

  /// Searches for [text], a moment after the writer stops typing.
  void find(String text) {
    if (text == _query) return;
    _query = text;
    _message = null;
    _ask();
  }

  /// Searches the same words with other [options].
  void findWith(FindOptions options) {
    _options = options;
    _message = null;
    _ask(now: true);
  }

  /// Searches now what was typed.
  void findNow() {
    if (_timer != null) _ask(now: true);
  }

  /// The book is [document] now, or something was written in it: the hits are
  /// found again, unless they are of the text as it is.
  void textChanged(EpubDocument document) {
    if (running || _disposed) return;
    final again = !identical(document, _document);
    if (!again && _index.isCurrent(document, session())) return;
    _document = document;
    _ask();
  }

  void _ask({bool now = false}) {
    _wanted++;
    _timer?.cancel();
    _timer = null;
    if (now || _query.isEmpty) {
      unawaited(_search());
    } else {
      _timer = Timer(delay, () {
        _timer = null;
        unawaited(_search());
      });
    }
    notifyListeners();
  }

  /// Searches until the answer is to the last question: one search at a time,
  /// each over the text as it is when it starts.
  Future<void> _search() async {
    if (_searches) return;
    _searches = true;
    try {
      while (searching && _timer == null && !_disposed) {
        final asked = _wanted;
        final query = _query;
        final options = _options;
        if (query.isNotEmpty) await _index.read(_document, session());
        if (asked != _wanted || _disposed) continue;
        final chapters = _index.chapters;
        final hits = query.isEmpty
            ? ReplaceHits.none
            : await findToReplaceInBackground(
                chapters,
                query,
                options: options,
              );
        if (asked != _wanted || _disposed) continue;
        _answered = asked;
        _take(chapters, hits, (query: query, options: options));
      }
    } finally {
      _searches = false;
    }
  }

  void _take(
    List<ReplaceChapter> chapters,
    ReplaceHits hits,
    ({String query, FindOptions options}) searched,
  ) {
    final ticks = ReplaceTicks(hits.length);
    if (searched == _searched) {
      carryTicks(
        from: _chapters,
        last: _hits,
        lastTicks: _ticks,
        to: chapters,
        next: hits,
        nextTicks: ticks,
      );
    }
    _chapters = chapters;
    _hits = hits;
    _ticks = ticks;
    _searched = searched;
    for (var c = 0; c + 1 < hits.firsts.length; c++) {
      _lock(c);
    }
    notifyListeners();
    unawaited(_check());
  }

  /// Marks the hits of chapter [c] that cannot be edited, as far as is known.
  void _lock(int c) {
    final known = _locks[_chapters[c].file];
    if (known == null || !identical(known.of, _chapters[c])) return;
    for (var i = _hits.firsts[c]; i < _hits.firsts[c + 1]; i++) {
      if (known.locks.of(_hits.leaves[i]) != null) _ticks.lock(i);
    }
  }

  /// Finds out which hits cannot be edited, a chapter at a time: the chapters
  /// with hits of the query as it is by then.
  Future<void> _check() async {
    if (_checks) return;
    _checks = true;
    try {
      while (!_disposed && !running) {
        final c = _unchecked();
        if (c == null) return;
        final chapter = _chapters[c];
        final locks = await _locksOf(chapter);
        if (_disposed) return;
        _locks[chapter.file] = (
          of: chapter,
          locks: locks ?? const ReplaceLocks(),
        );
        final now = _chapters.indexWhere((at) => identical(at, chapter));
        if (now < 0) continue;
        _lock(now);
        notifyListeners();
      }
    } finally {
      _checks = false;
    }
  }

  int? _unchecked() {
    for (var c = 0; c + 1 < _hits.firsts.length; c++) {
      if (_hits.firsts[c + 1] > _hits.firsts[c] &&
          !identical(_locks[_chapters[c].file]?.of, _chapters[c])) {
        return c;
      }
    }
    return null;
  }

  Future<ReplaceLocks?> _locksOf(ReplaceChapter chapter) {
    final editing = session()?.chapter(chapter.file);
    return editing == null
        ? readReplaceLocks(
            path: path,
            file: chapter.file,
            searched: chapter.text.paragraphs,
            expected: stamp(),
          )
        : _openLocks(editing, chapter);
  }

  /// Chooses hit [index], or leaves it out.
  void choose(int index, {required bool on}) {
    _ticks.choose(index, on: on);
    notifyListeners();
  }

  /// Chooses every hit that can be replaced, or none.
  void chooseAll({required bool on}) {
    _ticks.chooseAll(on: on);
    notifyListeners();
  }

  /// Replaces the chosen hits in [edits]. Throws [ChapterOpenException] when
  /// the book is not the file the reader read.
  Future<ReplaceOutcome> replace(EpubEditSession edits) async {
    final choices = [
      for (var c = 0; c + 1 < _hits.firsts.length; c++) ?_choiceOf(c),
    ];
    _total = choices.length;
    _done = 0;
    _cancelled = false;
    _message = null;
    notifyListeners();
    try {
      return await replaceInBook(
        edits,
        choices,
        _replacement,
        cancelled: () => _cancelled || _disposed,
        onProgress: (done) {
          _done = done;
          if (!_disposed) notifyListeners();
        },
      );
    } finally {
      _done = null;
      if (!_disposed) {
        notifyListeners();
        unawaited(_check());
      }
    }
  }

  /// Stops the replacing: nothing is changed.
  void cancel() => _cancelled = true;

  ReplaceChoice? _choiceOf(int c) {
    final chosen = [
      for (var i = _hits.firsts[c]; i < _hits.firsts[c + 1]; i++)
        if (_ticks[i]) i,
    ];
    if (chosen.isEmpty) return null;
    Int32List of(Int32List values) =>
        Int32List.fromList([for (final i in chosen) values[i]]);
    return (
      file: _chapters[c].file,
      searched: _chapters[c].text.paragraphs,
      leaves: of(_hits.leaves),
      starts: of(_hits.starts),
      ends: of(_hits.ends),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// The locks of a chapter that is open to be edited, on an isolate.
Future<ReplaceLocks> _openLocks(
  ChapterEditing editing,
  ReplaceChapter chapter,
) => _openLocksOf(
  editing.text,
  editing.chapter.lock,
  editing.guard.blocks,
  chapter.text.paragraphs,
);

/// A function of its own, so that the closure carries nothing of the editing.
Future<ReplaceLocks> _openLocksOf(
  String markdown,
  ChapterLock? whole,
  List<({int first, int last, ChapterLock lock})> locked,
  List<String> searched,
) => runApart(
  () => replaceLocksOf(
    markdown: markdown,
    whole: whole,
    locked: locked,
    searched: searched,
  ),
);
