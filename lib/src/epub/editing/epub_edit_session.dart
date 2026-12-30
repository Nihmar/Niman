/// The editing of one book (#1535): the chapters opened to be edited, what
/// was changed in them, and the draft that keeps it on this device until the
/// changes are saved into the book.
///
/// A session knows the book by its path and the stamp it had when the first
/// chapter was read, so that a save can tell the file is still the one the
/// edits are of. It opens a chapter on an isolate and puts the draft on it;
/// counts the paragraphs changed and writes the draft a moment after the
/// writer stops, off the UI isolate.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextSelection;
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/draft/draft_merge.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/changed_count.dart';
import 'package:niman/src/epub/editing/chapter_editing.dart';
import 'package:niman/src/epub/editing/chapter_load.dart';

/// Why a chapter could not be opened.
enum ChapterOpenFailure {
  /// The book is not the file the session knows.
  bookChanged,

  /// The chapter could not be read.
  unreadable,
}

/// A chapter that could not be opened.
final class ChapterOpenException implements Exception {
  /// Not opened, for [failure].
  const new(this.failure, [this.detail = '']);

  /// Why.
  final ChapterOpenFailure failure;

  /// What, for the log.
  final String detail;

  @override
  String toString() => 'ChapterOpenException($failure: $detail)';
}

/// The edits of one book.
final class EpubEditSession extends ChangeNotifier {
  /// Edits the book at [path], the file [relativePath] of the library at
  /// [root]; its chapters, in reading order, are [chapters].
  ///
  /// [draft] is what is kept of it, and [expected] the stamp the book had
  /// when the reader read it. The pictures go under [cacheDir]. The draft is
  /// written [rest] after the last edit.
  new({
    required this.path,
    required this.root,
    required this.relativePath,
    required this.chapters,
    required this.cacheDir,
    required this.drafts,
    this.draft,
    this.expected,
    this.revision = 0,
    this.rest = const Duration(milliseconds: 500),
    this.onRefused,
  }) {
    for (final entry in (draft?.chapters ?? const {}).entries) {
      _counts[entry.key] = 0;
      unawaited(_countDraftChapter(entry.key, entry.value));
    }
  }

  static const AppLogger _log = AppLogger(name: 'epub-edit');

  /// The book's absolute path.
  final String path;

  /// The library's absolute path.
  final String root;

  /// The book's path in the library.
  final String relativePath;

  /// The book's chapters with text, by their path in the zip, in reading
  /// order.
  final List<String> chapters;

  /// Where the pictures are extracted.
  final String cacheDir;

  /// Where the draft is kept.
  final EpubDrafts drafts;

  /// What was kept of the book's edits before this session.
  EpubDraft? draft;

  /// The stamp the reader knew the book by.
  final DiskStamp? expected;

  /// The revision of the draft this session knows ([EpubDrafts.revisionOf]):
  /// as it was read, or as this session wrote it last.
  int revision;

  /// How long after the last edit the draft is written.
  final Duration rest;

  /// Where the editor is: the chapter and the line of the chapter as the book
  /// has it that the caret is on; set while an editor is open on the session.
  ({String file, int line}) Function()? where;

  /// Brings the editor to a line of a chapter's text, with something to say.
  void Function(String file, int line, {String? notice})? goTo;

  static final Set<EpubEditSession> _editing = {};

  /// Whether the session is being edited: its editor is open.
  bool get editing => _editing.contains(this);
  set editing(bool on) {
    if (on) {
      _editing.add(this);
    } else {
      _editing.remove(this);
    }
  }

  /// Whether the book [relativePath] of the library [root] is being edited
  /// by a session other than [mine]: two editors must not write one draft.
  static bool editedElsewhere(
    String root,
    String relativePath, {
    EpubEditSession? mine,
  }) => _editing.any(
    (s) => s != mine && s.root == root && s.relativePath == relativePath,
  );

  /// Told why an edit of a locked line was not made.
  void Function(ChapterLock lock)? onRefused;

  DiskStamp? _stamp;
  final Map<String, ChapterEditing> _open = {};
  final Map<String, Future<ChapterEditing>> _opening = {};
  final Map<String, int> _counts = {};
  final Map<String, int> _countedAt = {};
  Timer? _timer;
  Future<void> _writing = Future<void>.value();
  bool _disposed = false;

  /// Bumped when the changes are thrown away: a count still being worked out
  /// is of changes that are gone.
  int _epoch = 0;

  /// Whether another session wrote the book's draft since this one read or
  /// wrote it: what it holds is older than what is on disk. Waits for its own
  /// writes first.
  Future<bool> isBehind() async {
    await _writing;
    return revision != drafts.revisionOf(root, relativePath);
  }

  /// Completes when every write of the draft asked for so far has ended. After
  /// [dispose] that includes the last one: the session is done with the disk.
  Future<void> get kept => _writing;

  /// The book as it was when its first chapter was read: what a save checks
  /// the file against.
  DiskStamp? get stamp => _stamp;

  /// The chapter [file], when it is open.
  ChapterEditing? chapter(String file) => _open[file];

  /// The chapters open, by their path in the zip.
  Map<String, ChapterEditing> get opened => Map.unmodifiable(_open);

  /// How many paragraphs are changed in the whole book, as last counted.
  int get changedParagraphs =>
      _counts.values.fold(0, (sum, count) => sum + count);

  /// How many paragraphs wait for a place: in the chapters open, and in the
  /// draft's chapters not opened yet.
  int get unplacedParagraphs {
    var count = 0;
    for (final entry
        in (draft?.chapters ?? const <String, DraftChapter>{}).entries) {
      if (!_open.containsKey(entry.key)) count += entry.value.unplaced.length;
    }
    return _open.values.fold(count, (sum, c) => sum + c.unplaced.length);
  }

  /// Whether there is anything to keep.
  bool get hasChanges => changedParagraphs > 0 || unplacedParagraphs > 0;

  /// Whether there is anything not in the book yet: what [hasChanges] says,
  /// and what was written in a chapter since the last count, which has not
  /// caught up with it.
  bool get hasUnsavedChanges =>
      hasChanges || _open.values.any((editing) => editing.isChanged);

  /// The chapters that have changed paragraphs, as last counted, in reading
  /// order.
  List<String> get changedChapters => [
    for (final file in chapters)
      if ((_counts[file] ?? 0) > 0) file,
  ];

  /// Where the change after (or, going [forward] false, before) the line
  /// [line] of the chapter [file] is: the next changed paragraph of the
  /// chapter, else the first of the next chapter that has one in the book's
  /// order, round to the start of the book. The line is of the chapter's
  /// text as it is edited. Null when no paragraph of the text is changed —
  /// the changes there are, say, only paragraphs taken out.
  ///
  /// Opens the chapters it looks into; one that cannot be opened is passed
  /// over.
  Future<({String file, int line})?> changeFrom(
    String file,
    int line, {
    required bool forward,
  }) async {
    final here = _open[file];
    if (here != null) {
      final found = forward
          ? here.changes.after(line)
          : here.changes.before(line);
      if (found != null) return (file: file, line: found);
    }
    final at = chapters.indexOf(file);
    final changed = changedChapters.toSet();
    final others = [
      for (var i = 1; i < chapters.length; i++)
        chapters[(forward ? at + i : at - i + chapters.length) %
            chapters.length],
    ];
    for (final other in [...others.where(changed.contains), file]) {
      try {
        final editing = await open(other);
        final found = forward ? editing.changes.first : editing.changes.last;
        if (found != null) return (file: other, line: found);
      } on ChapterOpenException {
        continue;
      }
    }
    return null;
  }

  /// Opens the chapter [file] to be edited, with the draft's changes on it.
  /// The chapter once open is the same one every time it is asked for.
  ///
  /// Throws [ChapterOpenException].
  Future<ChapterEditing> open(String file) async {
    final done = _open[file];
    if (done != null) return done;
    final pending = _opening[file];
    if (pending != null) return await pending;
    final loading = _opening[file] = _load(file);
    try {
      return await loading;
    } finally {
      unawaited(_opening.remove(file));
    }
  }

  Future<ChapterEditing> _load(String file) async {
    final epoch = _epoch;
    final result = await loadChapterToEdit(
      path: path,
      file: file,
      cacheDir: cacheDir,
      expected: _stamp ?? expected,
    );
    switch (result) {
      case ChapterBookChanged():
        throw const ChapterOpenException(ChapterOpenFailure.bookChanged);
      case ChapterUnreadable(:final detail):
        throw ChapterOpenException(ChapterOpenFailure.unreadable, detail);
      case ChapterLoaded(:final chapter):
        _stamp ??= chapter.stamp;
        final saved = draft?.chapters[file];
        var edited = saved?.edited;
        var unplaced = saved?.unplaced ?? const <String>[];
        if (saved != null && saved.original != chapter.markdown) {
          final merged = await _mergeInBackground(
            saved,
            chapter.markdown,
            _lockedLines(chapter),
          );
          edited = merged.text;
          unplaced = [...unplaced, ...merged.unplaced];
        }
        // The changes were thrown away meanwhile: the chapter as it is.
        if (epoch != _epoch) return await _load(file);
        final editing = ChapterEditing.open(
          chapter: chapter,
          edited: edited,
          unplaced: unplaced,
          onEdited: (_) => _edited(),
          onRefused: (lock) => onRefused?.call(lock),
        );
        _open[file] = editing;
        _counts[file] = await changedParagraphsInBackground(
          chapter.markdown,
          editing.text,
        );
        _countedAt[file] = editing.buffer.revision;
        if (editing.restored || unplaced.isNotEmpty) _schedule();
        _notify();
        return editing;
    }
  }

  Future<void> _countDraftChapter(String file, DraftChapter saved) async {
    final count = await changedParagraphsInBackground(
      saved.original,
      saved.edited,
    );
    if (_disposed || _open.containsKey(file)) return;
    _counts[file] = count;
    _notify();
  }

  void _edited() {
    _schedule();
  }

  /// Whether something was changed since the draft was last written: a session
  /// that only shows a draft never writes it, over what another one wrote.
  bool _unwritten = false;

  void _schedule() {
    _unwritten = true;
    _timer?.cancel();
    _timer = Timer(rest, () => unawaited(settle()));
  }

  /// Counts what changed and writes the draft now, rather than after the
  /// rest.
  Future<void> settle() async {
    _timer?.cancel();
    _timer = null;
    if (_disposed) return;
    final epoch = _epoch;
    for (final entry in [..._open.entries]) {
      final editing = entry.value;
      if (_countedAt[entry.key] == editing.buffer.revision) continue;
      _countedAt[entry.key] = editing.buffer.revision;
      final count = await changedParagraphsInBackground(
        editing.chapter.markdown,
        editing.text,
      );
      if (epoch != _epoch) return;
      _counts[entry.key] = count;
    }
    _notify();
    if (_unwritten) await _keep();
  }

  /// Writes the draft the chapters stand for.
  Future<void> _keep() {
    _unwritten = false;
    final stamp = _stamp;
    final chaptersNow = <String, DraftChapter>{
      ...?draft?.chapters,
      for (final entry in _open.entries)
        entry.key: DraftChapter(
          original: entry.value.chapter.markdown,
          edited: entry.value.text,
          unplaced: entry.value.unplaced,
        ),
    };
    final base =
        draft ??
        EpubDraft(
          root: root,
          path: relativePath,
          size: stamp?.size ?? 0,
          modifiedMs: stamp?.modified.millisecondsSinceEpoch ?? 0,
          chapters: const {},
          savedAt: DateTime.now(),
        );
    final kept = base.withChapters(chaptersNow);
    final next =
        stamp != null &&
            (stamp.size != base.size ||
                stamp.modified.millisecondsSinceEpoch != base.modifiedMs)
        ? base.forBook(
            size: stamp.size,
            modifiedMs: stamp.modified.millisecondsSinceEpoch,
            chapters: kept.chapters,
          )
        : kept;
    draft = next.isEmpty ? null : next;
    return _writing = _writing.then((_) async {
      revision = await drafts.write(next);
    });
  }

  /// The Markdown of every chapter that has changes, by its file in the zip,
  /// in reading order: the chapters open, and the draft's that were not
  /// opened yet — opened now, which puts the draft on the book as it is.
  ///
  /// Throws [ChapterOpenException].
  Future<Map<String, String>> editedChapters() async {
    for (final entry in [...?draft?.chapters.entries]) {
      if (_open.containsKey(entry.key) || entry.value.isEmpty) continue;
      if (!chapters.contains(entry.key)) {
        await _orphaned(entry.key, entry.value, 'it is not in the book');
        continue;
      }
      try {
        await open(entry.key);
      } on ChapterOpenException catch (error) {
        if (error.failure == ChapterOpenFailure.bookChanged) rethrow;
        await _orphaned(entry.key, entry.value, error.detail);
      }
    }
    return {
      for (final file in chapters)
        if (_open[file] case final editing? when editing.isChanged)
          file: editing.text,
    };
  }

  /// A chapter of the draft that the book no longer has, or cannot read: its
  /// changed paragraphs are kept as paragraphs waiting for a place, and the
  /// rest of the draft goes on.
  Future<void> _orphaned(String file, DraftChapter saved, String why) async {
    _log.warning('draft chapter $file is kept as unplaced: $why');
    final texts = await runApart(
      () => changedParagraphTexts(saved.original, saved.edited),
    );
    final kept = DraftChapter(
      original: saved.original,
      edited: saved.original,
      unplaced: [...saved.unplaced, ...texts],
    );
    draft = draft?.withChapters({...draft!.chapters, file: kept});
    _counts[file] = 0;
    _notify();
    await _keep();
  }

  /// The paragraphs waiting for a place, by chapter: in the chapters open and
  /// in the draft's that were not opened.
  Map<String, List<String>> get unplacedByChapter => {
    for (final entry
        in (draft?.chapters ?? const <String, DraftChapter>{}).entries)
      if (!_open.containsKey(entry.key) && entry.value.unplaced.isNotEmpty)
        entry.key: [...entry.value.unplaced],
    for (final entry in _open.entries)
      if (entry.value.unplaced.isNotEmpty) entry.key: [...entry.value.unplaced],
  };

  /// Undoes [change] of the chapter [file]: the block as it was, or none
  /// where it was added. The editor, the counts and the draft follow, as for
  /// any edit.
  Future<void> revert(String file, ChapterChange change) async {
    final editing = await open(file);
    final text = revertChange(editing.text, change);
    final at = editing.surface.selection.extent;
    editing.surface.applyEdit(
      text,
      TextSelection.collapsed(offset: at.clamp(0, text.length)),
    );
    _schedule();
  }

  /// Lets go of every change made so far, in memory: a save took them into
  /// the book, or they were thrown away. Nothing is written for them, and
  /// nothing written is touched.
  void forget() {
    _timer?.cancel();
    _timer = null;
    _epoch++;
    _unwritten = false;
    _open.clear();
    _opening.clear();
    _counts.clear();
    _countedAt.clear();
    draft = null;
    _notify();
  }

  /// Dismisses the paragraph at [index] of the chapter [file]'s unplaced
  /// ones: the user put it where it belongs, or does not want it.
  void dismissUnplaced(String file, int index) {
    final editing = _open[file];
    if (editing == null || index < 0 || index >= editing.unplaced.length) {
      return;
    }
    editing.unplaced.removeAt(index);
    _schedule();
    _notify();
  }

  /// Throws every change away: the draft goes, and the chapters are read again
  /// from the book when they are next opened.
  Future<void> discard() {
    forget();
    return _writing = _writing.then((_) async {
      revision = await drafts.delete(root, relativePath);
    });
  }

  /// Lets go of every change, and keeps [left] as the book's draft: what a
  /// save had no place for.
  Future<void> replaceWith(EpubDraft left) {
    forget();
    return _writing = _writing.then((_) async {
      revision = await drafts.write(left);
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    editing = false;
    _timer?.cancel();
    _timer = null;
    // What was changed since the last write is not lost with the pane. It is
    // handed over now, also when a [settle] is still counting: that one finds
    // nothing left to write, and [kept] knows of the last write.
    if (_unwritten) unawaited(_keepOnClose());
    super.dispose();
  }

  Future<void> _keepOnClose() async {
    try {
      await _keep();
    } on Object catch (error) {
      _log.warning('could not keep the draft on close: $error');
    }
  }
}

Set<int> _lockedLines(ChapterToEdit chapter) {
  if (chapter.lock != null) {
    return {for (var i = 0; i <= chapter.markdown.split('\n').length; i++) i};
  }
  return {
    for (final block in chapter.blocks)
      if (block.lock != null)
        for (var i = block.firstLine; i <= block.lastLine; i++) i,
  };
}

/// The merge of the draft of a chapter onto [current], on an isolate: a
/// top-level function, so that the closure carries the arguments and nothing
/// of a session.
Future<DraftMerged> _mergeInBackground(
  DraftChapter saved,
  String current,
  Set<int> locked,
) => runApart(
  () => mergeDraftChapter(
    base: saved.original,
    user: saved.edited,
    current: current,
    isLocked: locked.contains,
  ),
);
