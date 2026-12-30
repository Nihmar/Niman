import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/library/note_write_stream.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_encoding.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Saves [content] as the note at absolute [path]; [editSession] is the
/// editor session the save belongs to (one opening of the note). Answers what
/// the write left on the disk, when the writer can say ([NoteSaveResult]).
///
/// [expected] is the file as the editor last saw it (#1055): the writer keeps
/// another version found there in the history before it overwrites it.
typedef NoteSaver = Future<NoteSaveResult?> Function(
  String path,
  String content, {
  required int editSession,
  DiskStamp? expected,
});

/// Saves a note whose text the editor never joins: [content] makes the
/// bytes a slice at a time, and the save answers when the disk holds them.
/// See `NoteView.saveNoteStream`.
///
/// [references] are the note's tags and links as of the text saved, when
/// the editor keeps them (a long note): the index takes them rather than
/// reading the note for them.
typedef NoteStreamSaver = Future<NoteSaveResult?> Function(
  String path,
  NoteContentProducer content, {
  required int editSession,
  NoteReferences? references,
  DiskStamp? expected,
});

/// The history, its place and the note's length at a moment the disk took the
/// note's text.
typedef _SavedMark = (EditHistory, HistoryPosition, int);

/// How an open note reaches the disk: the revision the editor is at and the
/// one the disk holds, the debounce after an edit, one save at a time with a
/// trailing one for the edits that land meanwhile, and the streaming save
/// that hands a long note over in slices rather than joining it.
///
/// No UI: the note view tells it of each edit, of a note taken from disk
/// ([markClean], [newSession]) and of a note leaving ([saveOutgoing],
/// [close]); it reads the note through the callbacks it is given.
final class NoteSavePipeline {
  /// A pipeline for the note the callbacks read.
  ///
  /// [notePath] is the note on screen, [ready] whether its text is loaded,
  /// [text] the note joined, [buffer] the editor's buffer (null without
  /// one) and [references] the note's tags and links as the editor keeps
  /// them, and [framing] what the note's file wrapped its text in when it was
  /// read, which every save writes back. [saveNote], [writeNote] and
  /// [saveNoteStream] are the writers, read
  /// at each save. [onSaved] hears of a save of the note on screen that
  /// reached the disk; [onSettled] of every save that ended, however it did.
  new({
    required this.notePath,
    required this.ready,
    required this.text,
    required this.buffer,
    required this.references,
    required this.framing,
    required this.saveNote,
    required this.writeNote,
    required this.saveNoteStream,
    required this.onSaved,
    required this.onSettled,
    this.diskStamp,
    this.beforeSave,
    this.createNote,
    this.createNoteStream,
    this.onExternalKept,
    this.hold,
    this.history,
    this.retryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 15),
    ],
  });

  static const AppLogger _log = AppLogger(name: 'editor');

  /// The note on screen's absolute path.
  final String Function() notePath;

  /// Whether the note at [notePath] is loaded: until it is, the buffer is
  /// not its text.
  final bool Function() ready;

  /// The note's text, joined.
  final String Function() text;

  /// The editor's buffer, or null when there is none.
  final SourceBuffer? Function() buffer;

  /// The note's tags and links as of [buffer], when the editor keeps them.
  final NoteReferences? Function() references;

  /// The line ending and byte order mark the note's file had when it was
  /// read (#1056). The buffer holds `\n` lines and no mark whatever the file
  /// had; every save writes the file's own back, so a CRLF note stays CRLF.
  final NoteFraming Function() framing;

  /// The library's write path (`NoteView.saveNote`).
  final NoteSaver? Function() saveNote;

  /// The test seam's write (`NoteView.writeNote`).
  final Future<void> Function(String path, String content)? Function()
  writeNote;

  /// The library's streaming write (`NoteView.saveNoteStream`).
  final NoteStreamSaver? Function() saveNoteStream;

  /// The note at the path given reached the disk at the revision the
  /// pipeline now calls saved, leaving the file as `stamp` says (null when
  /// the writer could not say).
  final void Function(String path, DiskStamp? stamp) onSaved;

  /// A save ended, written or failed.
  final VoidCallback onSettled;

  /// The file as the editor last read or wrote it (#1055), which every save
  /// hands its writer as what it expects to find: another file there was
  /// written by somebody else, and the writer keeps that version first.
  final DiskStamp? Function()? diskStamp;

  /// [saveNote] for a write that creates the note's file when it is gone
  /// (#1321). The writer [saveNote] returns refuses to bring back a note that
  /// was deleted or moved away (`NoteGoneException`), which is right for the
  /// editor's own saves; the write of a note that has left the editor, and the
  /// save the user asks for again ([retry]), must leave the text on disk
  /// whatever became of the file, and go through this. Null falls back to
  /// [saveNote].
  final NoteSaver? Function()? createNote;

  /// [createNote] for the streaming write.
  final NoteStreamSaver? Function()? createNoteStream;

  /// A save of the note on screen found another program's version of the file
  /// and kept it in the note's history before overwriting it (#1055).
  final void Function(String path)? onExternalKept;

  /// The editor's undo history, when there is one: it knows where in the
  /// edits the disk is, so a note undone back to the saved text is clean
  /// (#1358).
  final EditHistory? Function()? history;

  /// Looks at the file at a path before a save of the note on screen goes over
  /// it: what another program or device wrote there meanwhile enters the note
  /// first, where it can (`NoteSession.mergeDisk`).
  final Future<void> Function(String path)? beforeSave;

  /// The note's text as it and the file last agreed on: what a merge of the
  /// two starts from. Null when it is not known, or too long to merge
  /// ([mergeLimit]).
  SourceBuffer? agreed;
  SourceBuffer? _inFlightText;

  /// The longest note a change on the disk is merged into while it has edits,
  /// in code units.
  // ponytail: compared on the UI isolate; past this it would be a frame lost,
  // and the note keeps its edits as before. An isolate if long notes need it.
  static const int mergeLimit = 1 << 20;

  SourceBuffer? _textNow() {
    final lines = buffer();
    return lines == null || lines.length > mergeLimit ? null : lines.snapshot();
  }

  /// Holds a write for a note that is leaving the editor, with the text it
  /// writes, in the app-wide registry of unsaved notes
  /// (`UnsavedTracker.hold`): the close guard then waits for the write, and
  /// a failed one keeps the text. Null where nothing tracks.
  final Future<void> Function(
    String path,
    String Function() text,
    Future<void> Function() write,
  )?
  hold;

  /// The waits before the automatic retries of a save that failed (#1054).
  final List<Duration> retryDelays;

  /// Why the last save of the note on screen failed, or null while the last
  /// one landed (or none was tried). The status row reads it.
  final ValueNotifier<SaveFailure?> failure = ValueNotifier<SaveFailure?>(null);

  Timer? _retryTimer;
  int _failures = 0;

  /// Text-edit counter; the disk matches [lastSavedRevision]. A saved note
  /// is a revision, not a text copy.
  int get revision => _revision;
  int _revision = 0;

  /// The revision the disk holds.
  int get lastSavedRevision => _lastSavedRevision;
  int _lastSavedRevision = 0;

  /// Whether the editor holds edits the disk does not. Never while the note
  /// is being deleted ([discard]): its text goes with the file.
  bool get dirty => !_discarded && _revision != _lastSavedRevision;

  /// Whether the note's pending writes were dropped for a delete.
  bool get discarded => _discarded;
  bool _discarded = false;

  /// Whether the next save may create the note's file again: the user asked
  /// for it after a save found the file gone ([retry]).
  bool _recreate = false;

  /// The note is about to be deleted (#1321): its pending saves are dropped
  /// — the text goes to the trash with the file — and none is made from here
  /// on, since a save after the delete would write the note back. Completes
  /// when the save already running has ended.
  Future<void> discard() {
    _discarded = true;
    _cancelTimers();
    _pending = false;
    final running = _activeSave;
    return running == null
        ? Future<void>.value()
        : running.then<void>((_) {}, onError: (_) {});
  }

  /// The delete did not happen: the note is the editor's again, and its
  /// edits are saved.
  void undiscard() {
    if (!_discarded) return;
    _discarded = false;
    if (dirty) saveInBackground();
  }

  /// Where the history and the note stood when the disk last took the note's
  /// text, and when the save in flight took it (#1358); null when there is
  /// no history, or the disk has text the history does not know.
  _SavedMark? _savedMark;
  _SavedMark? _inFlightMark;

  /// The history's place and the note's length now.
  _SavedMark? _markNow() {
    final history = this.history?.call();
    final length = buffer()?.length;
    if (history == null || length == null) return null;
    return (history, history.position, length);
  }

  /// The note was just undone or redone — or edited — and may be back on
  /// the text the disk holds: when the history stands where it did when the
  /// disk took the text, nothing is owed (#1358). The revision moved all the
  /// same, so [dirty] alone would call it unsaved and write the same bytes
  /// again after the debounce.
  void cleanIfSaved() {
    final mark = _savedMark;
    // A save in flight leaves the disk with the text it took, not the one the
    // mark says: the note is then settled by the save that follows it.
    if (mark == null || _saving || _pending || mark != _markNow()) return;
    _lastSavedRevision = _revision;
    _cancelTimers();
    _forgetFailure();
  }

  /// The note was edited though the history did not see it (the unsaved text
  /// a crash left, taken back): the disk is not at any place of it.
  void editedBehindHistory() {
    edited();
    _savedMark = null;
  }

  /// Whether a save is in flight.
  bool get saving => _saving;
  bool _saving = false;

  /// The revision the save in flight took.
  int _inFlightRevision = -1;

  /// Whether a save is in flight or one is owed once it ends.
  bool get busy => _saving || _pending;
  bool _pending = false;

  /// Process-wide source of [editSession] ids.
  static int _editSessions = 0;

  /// The editor session: a new id each time a note's text is taken from
  /// disk (opened, or adopted after an outside change). History keys its
  /// "state before this session's edits" snapshot on it.
  int get editSession => _editSession;
  int _editSession = 0;

  /// The save in flight, if any: a call while one runs ([save]) joins it —
  /// and the trailing save behind it when the text has moved on — so a
  /// caller that must know the disk holds *its* revision ([saveForClose],
  /// `saveAll` before a sync, #723) awaits the write, not the pending flag.
  Future<void>? _activeSave;

  /// The debounce: restarted by every edit, so it fires once the writer
  /// pauses.
  Timer? _timer;

  /// The ceiling on the debounce (#1057): started by the first edit after a
  /// save, never restarted, so a writer who never pauses long enough for the
  /// debounce still gets a save every [_maxWait]. Null while nothing is owed.
  Timer? _ceiling;

  /// The note was edited: a new revision, saved after [_saveDelay] of quiet
  /// — or [_maxWait] after the first edit not yet saved, whichever is first.
  void edited() {
    _revision++;
    _timer?.cancel();
    _timer = Timer(_saveDelay, saveInBackground);
    _ceiling ??= Timer(_maxWait, saveInBackground);
  }

  /// The disk holds what the editor does: the note was just taken from it.
  void markClean() {
    _lastSavedRevision = _revision;
    _savedMark = _markNow();
    agreed = _textNow();
    _cancelTimers();
    _forgetFailure();
  }

  /// Drops the debounce, the ceiling and the retry: no save is owed by the
  /// clock.
  void _cancelTimers() {
    _timer?.cancel();
    _ceiling?.cancel();
    _ceiling = null;
    _retryTimer?.cancel();
  }

  /// The last save landed, or its note is gone: nothing is failing.
  void _forgetFailure() {
    _failures = 0;
    _retryTimer?.cancel();
    if (failure.value != null) failure.value = null;
  }

  /// A save of the note on screen failed with [error]: the failure is kept
  /// for the status row, and the save tried again after a growing wait while
  /// the note is still unsaved (#1054).
  void _failed(Object error) {
    _failures++;
    failure.value = SaveFailure(error, _failures);
    _retryTimer?.cancel();
    // A note that is gone does not come back by trying again: the user is
    // told and decides ([retry]).
    if (error is! NoteGoneException && _failures <= retryDelays.length) {
      _retryTimer = Timer(retryDelays[_failures - 1], saveInBackground);
    }
  }

  /// [save] for a caller with nobody to tell: the timers, a blur, the app
  /// leaving the foreground. A failure is recorded in [failure] and retried;
  /// it does not escape as an uncaught async error.
  void saveInBackground() {
    unawaited(save().then<void>((_) {}, onError: (Object _) {}));
  }

  /// The user asks for the save again — the status row's retry. When the
  /// failure was a note gone from disk, this is the one save that creates
  /// its file again (#1321).
  void retry() {
    if (failure.value?.error is NoteGoneException) _recreate = true;
    saveInBackground();
  }

  /// Starts a new editor session, and returns its id.
  int newSession() => _editSession = freshEditSession();

  /// An id no other editor session has, for a save that is made without an
  /// editor (a card turned into a note).
  static int freshEditSession() => ++_editSessions;

  /// Drops the save an edit scheduled.
  void cancel() => _cancelTimers();

  /// How long after the last edit the note is saved.
  ///
  /// Half a second, or a second while a save is in flight (typing fast: one
  /// trailing save, not a queue). A note that size waits for a real pause, as
  /// the statistics do: the save no longer stalls the frames — it goes over
  /// in slices (see [_performSave]) — but it is still a write of hundreds of
  /// megabytes, and there is no reason to make one for every breath between
  /// words.
  Duration get _saveDelay {
    final length = buffer()?.length ?? 0;
    if (length > 16 << 20) return const Duration(seconds: 5);
    if (length > 2 << 20) return const Duration(seconds: 2);
    return _saving
        ? const Duration(seconds: 1)
        : const Duration(milliseconds: 500);
  }

  /// The longest the first unsaved edit waits for a save, however the typing
  /// goes after it (#1057).
  ///
  /// The debounce restarts on every edit, so a writer whose gaps are shorter
  /// than it — typing, correcting, scrolling and fixing in a 20 MB novel,
  /// where the debounce is 5 s — never triggered a save for the whole session,
  /// and a crash or a dead battery took all of it. The streaming save keeps
  /// the frames smooth, so a periodic one is affordable; a big note waits
  /// longer between them, as it does for the debounce.
  Duration get _maxWait {
    final length = buffer()?.length ?? 0;
    if (length > 16 << 20) return const Duration(seconds: 30);
    if (length > 2 << 20) return const Duration(seconds: 20);
    return const Duration(seconds: 5);
  }

  /// Saves the buffer at most once: a request that finds a save in flight
  /// coalesces into one trailing save (the text is re-read from the buffer
  /// at that point, so nothing is lost) and **completes only once the disk
  /// holds the revision this call found** — the write already running
  /// covers the revision it started with, the trailing save the edits that
  /// landed since (#723). A caller that acts on the disk afterwards (the
  /// sync's `saveAll`, the close guard) is told of its own text, not of
  /// the write that happened to be in flight.
  Future<void> save({String? path}) {
    // Until the note at notePath is loaded, the buffer is not its text:
    // it is the previous note's, or nothing — and when the load failed,
    // notePath may be a picture. Only a save with its own path (the
    // outgoing note's) may write then (#156).
    if (path == null && !ready()) return Future<void>.value();
    if (path == null && _discarded) return Future<void>.value();
    final revision = _revision;
    if (revision == _lastSavedRevision) {
      return Future<void>.value(); // nothing new on disk
    }
    if (path == null && _saving) {
      _pending = true;
      return _covering(revision);
    }
    // Every edit up to this revision is on its way: the ceiling starts again
    // with the next one.
    _ceiling?.cancel();
    _ceiling = null;
    _saving = true;
    final target = path ?? notePath();
    final Future<void> future;
    if (path == null && beforeSave != null && diskStamp?.call() != null) {
      future = _mergeAndSave(target);
    } else {
      _take(revision);
      future = _performSave(revision, target);
    }
    _activeSave = future;
    return future;
  }

  /// The save in flight writes the text at [revision].
  void _take(int revision) {
    _inFlightRevision = revision;
    _inFlightMark = _markNow();
    _inFlightText = _textNow();
  }

  /// A save that takes in what changed in the file at [target] first. The text
  /// is read after that: a note that left the editor meanwhile was written by
  /// its own [_detach], and nothing is written here.
  Future<void> _mergeAndSave(String target) async {
    _inFlightRevision = -1;
    try {
      await beforeSave!(target);
    } on Object catch (error) {
      _log.warning('merge before the save failed: $target ($error)');
    }
    if (_discarded || !ready() || notePath() != target) return _finishSave();
    if (!dirty) return _finishSave();
    final revision = _revision;
    _take(revision);
    return await _performSave(revision, target);
  }

  /// A save asked while one is in flight: completes when the disk holds
  /// [revision] or a later one.
  ///
  /// The write in flight covers the revision it started with; the trailing
  /// save [_finishSave] leaves behind covers the revision this call found.
  /// Awaiting it — and, if the text moved on again meanwhile, the next one —
  /// is what makes the future mean what `UnsavedNote.save` promises the
  /// sync: the disk holds the latest edit, not the one before it (#723).
  Future<void> _covering(int revision) async {
    while (_lastSavedRevision < revision) {
      final active = _activeSave;
      if (active == null) return;
      await active;
    }
  }

  /// The note at [path] is leaving the editor for another one: its edits
  /// are saved under its own path, before the buffer becomes the incoming
  /// note's. Completes once they are on disk.
  ///
  /// Its text is read synchronously at the start of a save, before the
  /// load that follows resets the buffer. A save in flight holds an *older*
  /// revision of it, so the newest one is taken here and its write chained
  /// behind that save — switching during a save dropped every edit made
  /// since it started (#334).
  Future<void> saveOutgoing(String path) {
    _cancelTimers();
    _pending = false;
    if (!dirty) return _activeSave ?? Future<void>.value();
    return _detach(path);
  }

  /// The editor is going away: whatever it holds is saved, and the returned
  /// future completes when the disk has the note's last edit.
  Future<void> close() {
    _cancelTimers();
    return dirty ? _detach(notePath()) : _activeSave ?? Future<void>.value();
  }

  /// Saves the note at [target] as it stands *now* on its own, after the save
  /// already running for it, so one note never has two writes racing for the
  /// same path — and hands the write to the app-wide registry of unsaved
  /// notes ([hold]), which is what keeps it from being forgotten (#1061):
  /// the buffer is about to be the incoming note's, or gone, and the note
  /// reads as saved from here on, while the write may be seconds from
  /// landing, or may fail. Until it lands the registry holds the text, and
  /// the close guard waits for it and retries it.
  ///
  /// The text, or the streaming save's buffer snapshot, is taken before the
  /// first await: the note switch that calls this replaces the buffer with
  /// the incoming note's, and an edit made during a save would otherwise be
  /// the one nobody writes (#334).
  Future<void> _detach(String target) {
    final session = _editSession;
    final revision = _revision;
    final running = _saving ? _activeSave : null;
    // Nothing was typed since the save in flight took its text: when it lands
    // there is nothing to write again.
    final covered = _saving && _inFlightRevision == _revision;
    // The file as the editor last saw it; unknown when a save of this very
    // note is still running, which is about to change it.
    final expected = running == null ? diskStamp?.call() : null;
    final stream = _takeStreamSave();
    final plain = stream == null ? text() : null;
    final joined = plain == null ? null : framing().apply(plain);
    final encoding = framing().encoding;
    var first = true;

    Future<void> write() async {
      if (first) {
        first = false;
        if (running != null) {
          try {
            await running;
            if (covered) {
              _landed(target, revision);
              return;
            }
          } on Object {
            // The save that was already running reports its own failure;
            // this one still has to try.
          }
        }
      }
      final clock = Stopwatch()..start();
      try {
        if (stream != null) {
          await _streamSaver(create: true)(
            target,
            (index) => _nextSlice(stream, index),
            editSession: session,
            references: stream.references,
            expected: expected,
          );
        } else {
          await _write(
            target,
            joined!,
            session,
            expected,
            create: true,
            encoding: encoding,
          );
        }
        _landed(target, revision);
        _log.info(
          'note saved: $target (outgoing, ${clock.elapsedMilliseconds} ms)',
        );
      } on Object catch (error) {
        _log.error('note save failed: $target ($error)');
        rethrow;
      }
    }

    final holder = hold;
    if (holder == null) return write();
    return holder(target, () => stream?.buffer.text ?? plain!, write);
  }

  /// The actual write for [save]; a write error reaches every caller
  /// awaiting the returned future.
  ///
  /// On the unified surface the note is handed over in slices and never
  /// joined whole: the join and the encode of a 246 MB note cost the UI
  /// isolate 300–530 ms in one go (see `docs/records/huge-notes.md`), and both
  /// are cut here into turns of a few milliseconds that leave the frames
  /// their gaps. A note with no streaming writer (a note outside a library, a
  /// test) is joined and saved whole.
  Future<void> _performSave(int revision, String target) async {
    final clock = Stopwatch()..start();
    final stream = _takeStreamSave();
    if (stream != null) {
      // Awaited, not handed over: `_activeSave` must be the write itself, or
      // a caller that awaits a save — the close guard, a note switch (#334) —
      // believes the disk moved while the slices are still going out.
      return await _saveStreamed(stream, revision, target, clock);
    }
    // The full-text join (O(n)) happens here only — the save path, never
    // the keystroke path.
    final joinClock = Stopwatch()..start();
    final note = framing();
    final joined = note.apply(text());
    final expected = diskStamp?.call();
    final joinMs = joinClock.elapsedMilliseconds;
    // Read with the text, before the first await: a note switch that
    // saves the outgoing note is followed by a load that starts the next
    // session, and this save belongs to the one it came from.
    final session = _editSession;
    final create = _takeRecreate();
    _log.info(
      'save start: $target (${joined.length} chars, join $joinMs ms, '
      'session $session)',
    );
    try {
      final saved = await _write(
        target,
        joined,
        session,
        expected,
        create: create,
        encoding: note.encoding,
      );
      _saved(target, revision, saved);
      _log.info(
        'note saved: $target (${joined.length} chars, '
        '${clock.elapsedMilliseconds} ms)',
      );
    } on Object catch (error) {
      _log.error('note save failed: $target ($error)');
      if (target == notePath()) _failed(error);
      rethrow;
    } finally {
      _finishSave();
    }
  }

  /// Whether this save is the one that may create the note's file again, and
  /// only the one ([retry]).
  bool _takeRecreate() {
    final recreate = _recreate;
    _recreate = false;
    return recreate;
  }

  /// The streaming writer: the one that creates the file when [create], else
  /// the one that refuses to bring a deleted note back.
  NoteStreamSaver _streamSaver({required bool create}) =>
      (create ? createNoteStream?.call() : null) ?? saveNoteStream()!;

  /// Saves with the note handed over in slices, off the join.
  ///
  /// The write is away from this isolate, so this only awaits it — after
  /// reading the trailing-save flag the write's own edits may have set,
  /// which is what keeps an edit that landed mid-save from being the one
  /// nobody writes.
  Future<void> _saveStreamed(
    _StreamSave stream,
    int revision,
    String target,
    Stopwatch clock,
  ) async {
    final lines = stream.buffer;
    // Read with the buffer, before the first await: a note switch that
    // saves the outgoing note is followed by a load that starts the next
    // session, and this save belongs to the one it came from.
    final session = _editSession;
    final expected = diskStamp?.call();
    final create = _takeRecreate();
    _log.info(
      'save start: $target (${lines.length} chars in '
      '${stream.slices} slices, session $session)',
    );
    try {
      final saved = await _streamSaver(create: create)(
        target,
        (index) => _nextSlice(stream, index),
        editSession: session,
        references: stream.references,
        expected: expected,
      );
      _saved(target, revision, saved);
      _log.info(
        'note saved: $target (${lines.length} chars, '
        '${clock.elapsedMilliseconds} ms)',
      );
    } on Object catch (error) {
      _log.error('note save failed: $target ($error)');
      if (target == notePath()) _failed(error);
      rethrow;
    } finally {
      _finishSave();
    }
  }

  /// A detached write of [target] landed: when the note is still the one on
  /// screen (its editor is closing), the disk holds what the editor does.
  void _landed(String target, int revision) {
    if (target == notePath() && _lastSavedRevision < revision) {
      _lastSavedRevision = revision;
    }
  }

  /// [target] holds [revision] now: when it is the note on screen, that is
  /// the revision the disk has.
  void _saved(String target, int revision, NoteSaveResult? saved) {
    if (target != notePath()) return;
    _lastSavedRevision = revision;
    _savedMark = _inFlightMark;
    agreed = _inFlightText;
    _forgetFailure();
    onSaved(target, saved?.stamp);
    if (saved?.keptExternal ?? false) onExternalKept?.call(target);
  }

  /// The save is over, however it ended: the flag goes, the owner is told,
  /// and a save that arrived meanwhile runs its own turn.
  void _finishSave() {
    _saving = false;
    final trailing = _pending;
    _pending = false;
    onSettled();
    if (trailing) saveInBackground();
  }

  /// The note as this save will write it, or null when there is nothing to
  /// stream (no seam, no buffer, an empty note).
  ///
  /// The buffer is taken whole — a copy of the two line lists, O(lines) of
  /// pointers, the strings themselves shared — so an edit that lands
  /// between two slices cannot make the note it writes a different note
  /// from the one it started. It is what a save of a note being typed in
  /// has to be: the writer's own text at one moment, never half of one and
  /// half of another.
  _StreamSave? _takeStreamSave() {
    if (saveNoteStream() == null) return null;
    final lines = buffer();
    if (lines == null || lines.lineCount == 0) return null;
    // The references with the lines, of the same revision: the source
    // pane's scan follows this very buffer.
    return _StreamSave(
      lines.snapshot(),
      references: references(),
      framing: framing(),
    );
  }

  /// The next slice of [stream]'s buffer, or null when the note is out.
  ///
  /// Each slice is built and encoded here, on the UI isolate, because that
  /// is where the note's strings are — a string is copied between
  /// isolates, never shared, and one copy of the whole note is what this
  /// exists to avoid. Each is small enough that the frame after it is on
  /// time.
  Future<NoteBytes?> _nextSlice(_StreamSave stream, int index) async {
    final taken = stream.take(index);
    if (taken == null) return null;
    final slice = stream.framing.applyToSlice(taken, first: index == 0);
    // Building the first slice is what starts the save; the gap the frames
    // need is the one after it, not before it.
    if (index > 0) await Future<void>.delayed(Duration.zero);
    // Encoded once, here: the writers take bytes (#1332).
    return stream.framing.encode(slice);
  }

  /// Lines one slice of a streaming save asks for, and the character count
  /// that cuts it short. A slice is joined and encoded on the UI isolate, at
  /// every save of a note being typed in, so it is a part of a frame on a
  /// phone too: two milliseconds here for half a million characters, twelve
  /// for the four millions it once was.
  static const int kSaveSliceLines = 16384;

  /// The character count that cuts a slice short (see [kSaveSliceLines]).
  static const int kSaveSliceChars = 512 << 10;

  /// The close guard's save (T-PP-11): writes until the disk holds the
  /// latest revision — waiting out a save that was already in flight — and
  /// completes with the write's error when one fails. The caller keeps the
  /// window open on a failure: the edits are still only in the buffer.
  Future<void> saveForClose() async {
    while (dirty) {
      await save();
    }
  }

  /// Writes the whole text of the note at [path]: [content] is what
  /// [NoteFraming.apply] made, and it is turned into bytes **once**, here, in
  /// the note's [encoding] (#1332). The library's joined writer takes UTF-8
  /// text, so a note in another encoding goes to the library as the bytes —
  /// through the writer of slices, as one — and keeps its history and its
  /// index entry; a writer that takes text takes UTF-8 notes alone.
  Future<NoteSaveResult?> _write(
    String path,
    String content,
    int editSession,
    DiskStamp? expected, {
    required bool create,
    required NoteEncoding encoding,
  }) async {
    if (encoding != NoteEncoding.utf8) {
      final streamer =
          (create ? createNoteStream?.call() : null) ?? saveNoteStream();
      if (streamer != null) {
        final bytes = encoding.encode(content);
        return await streamer(
          path,
          (index) async => index == 0 ? bytes : null,
          editSession: editSession,
          expected: expected,
        );
      }
      return await _writeText(path, content, encoding);
    }
    final saver = (create ? createNote?.call() : null) ?? saveNote();
    if (saver != null) {
      return await saver(
        path,
        content,
        editSession: editSession,
        expected: expected,
      );
    }
    final seam = writeNote();
    if (seam != null) {
      await seam(path, content);
      return null;
    }
    // Encode + atomic write off the UI isolate: the encode is an O(n) string
    // pass and the write the FUSE round trips — neither may touch the UI
    // frame.
    return await _writeText(path, content, encoding);
  }

  /// The atomic write of a file with no library behind it: [content]
  /// encoded as [encoding], off the UI isolate.
  Future<NoteSaveResult?> _writeText(
    String path,
    String content,
    NoteEncoding encoding,
  ) async {
    final (size, encodeMs, writeMs, stamp) = await runApart(() async {
      final encodeClock = Stopwatch()..start();
      final encoded = encoding.encode(content);
      final encodeMs = encodeClock.elapsedMilliseconds;
      final writeClock = Stopwatch()..start();
      await writeFileAtomically(File(path), encoded);
      final writeMs = writeClock.elapsedMilliseconds;
      return (encoded.length, encodeMs, writeMs, DiskStamp.of(path));
    });
    _log.debug(
      'save write: $size bytes (encode $encodeMs ms, write $writeMs ms, '
      'off-isolate)',
    );
    return NoteSaveResult(stamp: stamp);
  }
}

/// What a streaming save holds of the note while it runs: the lines as they
/// were when the save started, which no later edit reaches.
final class _StreamSave {
  /// Saves [buffer]'s lines, slice by slice.
  new(this.buffer, {this.references, this.framing = NoteFraming.plain});

  /// The note's lines, at the moment the save began.
  final SourceBuffer buffer;

  /// What the lines are written in, as of the moment the save began: a note
  /// switch replaces the editor's with the incoming note's.
  final NoteFraming framing;

  /// The note's tags and links as of [buffer], when the editor keeps them.
  final NoteReferences? references;

  /// How many slices the save will hand over at least; for the log only (a
  /// slice cut short by its character limit makes the real count higher).
  int get slices =>
      (buffer.lineCount + NoteSavePipeline.kSaveSliceLines - 1) ~/
      NoteSavePipeline.kSaveSliceLines;

  /// The line the next slice starts at: where the last one stopped, which is
  /// before its asked-for end when the character limit cut it short (#1320).
  int _cursor = 0;

  /// The slice the writer is to ask for next.
  int _index = 0;

  /// The text of slice [index] — the lines from where the previous slice
  /// stopped — or null when the note is out.
  ///
  /// The slices are asked for in order, from `0`; asking for `0` again (a
  /// held write retried with the same snapshot) starts the note over. At the
  /// end the cursor has to be at the last line: a save that ends short of it
  /// fails instead of writing a shorter note than the editor holds.
  String? take(int index) {
    if (index == 0) {
      _cursor = 0;
      _index = 0;
    }
    if (index != _index) {
      throw StateError('slice $index asked for, $_index was next');
    }
    final lines = buffer.lineCount;
    if (_cursor >= lines) {
      if (_cursor != lines) {
        throw StateError('the save stopped at line $_cursor of $lines');
      }
      return null;
    }
    final taken = buffer.takeSlice(
      _cursor,
      _cursor + NoteSavePipeline.kSaveSliceLines,
      NoteSavePipeline.kSaveSliceChars,
    );
    _cursor = taken.next;
    _index++;
    return taken.text;
  }
}

/// Why a save of the note on screen failed, and how many tries in a row have
/// (#1054).
final class SaveFailure {
  /// A failure of [error], the [attempts]th since a save last landed.
  const new(this.error, this.attempts);

  /// What the writer threw.
  final Object error;

  /// How many saves in a row have failed.
  final int attempts;
}
