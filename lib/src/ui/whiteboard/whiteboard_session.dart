/// The text and save history of an open whiteboard (#1608, #1609): loading
/// it off the UI isolate, the undo and redo texts, and the file under it,
/// which other devices and other programs change too (#1613).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/markdown/note_framing.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_disk.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_notice.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_steps.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_merge.dart';
import 'package:niman/src/whiteboard/whiteboard_merges.dart';
import 'package:niman/src/whiteboard/whiteboard_twice.dart';
import 'package:path/path.dart' as p;

/// The open whiteboard's text, document, undo history and save state.
final class WhiteboardSession extends ChangeNotifier {
  /// The session for the whiteboard at absolute [path], saving through
  /// [services].
  new({required this._path, required this.services, this.onNotice}) {
    services.unsavedTracker?.register(_unsaved);
    _changes = services.unsavedTracker?.diskChanges.listen((paths) {
      if (paths.isEmpty || paths.any((changed) => p.equals(changed, _path))) {
        unawaited(reload());
      }
    });
    _saves.failure.addListener(_onFailure);
  }

  static const AppLogger _log = AppLogger(name: 'whiteboard');

  /// Absolute path of the `.canvas` file.
  String get path => _path;
  String _path;

  /// The library services the save goes through; the pane gives the ones it
  /// has now.
  NoteServices services;

  /// Hears of what the user has to know about the file.
  void Function(WhiteboardNotice notice)? onNotice;

  WhiteboardDocument? _document;
  WhiteboardUnreadable? _unread;
  String? _text;
  final WhiteboardSteps _steps = WhiteboardSteps();
  bool _closed = false;

  late final _WhiteboardUnsaved _unsaved = _WhiteboardUnsaved(this);
  StreamSubscription<Set<String>>? _changes;

  late final WhiteboardDisk _disk = WhiteboardDisk(
    services: () => services,
    text: () => _text ?? '',
    rebase: _rebase,
    onNotice: _notice,
  );

  /// When a write happens, one at a time, and tried again when it fails: as a
  /// note's.
  late final NoteSavePipeline _saves = NoteSavePipeline(
    notePath: () => _path,
    ready: () => _document != null,
    text: () => _text ?? '',
    buffer: () => null,
    references: () => null,
    framing: () => NoteFraming.plain,
    // The text is the session's when the write is made and not the one handed
    // over: a write before it may have merged the disk into it.
    saveNote: () =>
        (path, _, {required editSession, expected}) =>
            _disk.save(path, editSession: editSession, create: false),
    createNote: () =>
        (path, _, {required editSession, expected}) =>
            _disk.save(path, editSession: editSession, create: true),
    writeNote: () => null,
    saveNoteStream: () => null,
    diskStamp: () => _disk.stamp,
    onSaved: (_, _) => _unsaved.changed(),
    onSettled: _onSettled,
    onExternalKept: (_) => _notice(WhiteboardNotice.otherVersionKept),
    hold: _hold,
  );

  /// The document read, or null before loading or when unreadable.
  WhiteboardDocument? get document => _document;

  /// Why the file is not JSON Canvas, when it is not.
  WhiteboardUnreadable? get unread => _unread;

  /// The file's text as it stands, or null before loading.
  String? get text => _text;

  /// Whether the buffer holds edits the disk does not have yet.
  bool get dirty => _saves.dirty;

  /// Why the last save failed, or null.
  ValueListenable<SaveFailure?> get failure => _saves.failure;

  /// Whether there is an edit to undo.
  bool get canUndo => _steps.canUndo;

  /// Whether an undone edit can be redone.
  bool get canRedo => _steps.canRedo;

  /// Whether the file is no longer there to be written, and only [retry]
  /// makes it again.
  bool get gone => failure.value?.error is NoteGoneException;

  /// Whether the first read ended.
  final Completer<void> _loaded = Completer<void>();

  /// Reads the file with [seam], or off the UI isolate when null, and takes
  /// back the text the app still owed it: a write that failed as the
  /// whiteboard was left.
  Future<void> load(Future<WhiteboardRead> Function()? seam) async {
    if (seam != null) _disk.read = (_) => seam();
    try {
      final read = await _readSettled();
      if (_closed) return;
      final tracker = services.unsavedTracker;
      // A restore made before this whiteboard was open is not its next
      // reload's to show.
      tracker?.takeRestored(_path);
      final owed = tracker?.takeOver(_path);
      if (owed == null) {
        _show(read);
        _saves.markClean();
      } else {
        await _takeOwed(owed, _held.remove(p.canonicalize(_path)), read);
      }
      _saves.newSession();
      notifyListeners();
    } finally {
      _loaded.complete();
    }
  }

  /// Reads the file with nothing the app still owes it in flight: a read that
  /// a held write landed during is made again (#1360).
  Future<WhiteboardRead> _readSettled() async {
    final tracker = services.unsavedTracker;
    while (true) {
      await tracker?.writesSettled(_path);
      final before = tracker?.landings(_path);
      final read = await _read();
      if (tracker?.landings(_path) == before) return read;
    }
  }

  Future<WhiteboardRead> _read() async {
    try {
      return await _disk.read(_path);
    } on Object catch (error) {
      _log.error('whiteboard not read: $_path ($error)');
      return WhiteboardRead.failed('$error', onDisk: false);
    }
  }

  /// What the file holds, on screen.
  void _show(WhiteboardRead read) {
    _disk.adopt(read);
    switch (read) {
      case WhiteboardLoaded(:final document):
        if (_text case final before?) _steps.changedUnder(before);
        _document = document;
        _unread = null;
      case WhiteboardUnreadable():
        _steps.clear();
        _document = null;
        _unread = read;
    }
    _text = read.text;
  }

  /// [owed] is the text of an earlier visit the disk would not take, written
  /// over what [before] knew of the file, which now holds [read].
  Future<void> _takeOwed(
    String owed,
    WhiteboardDisk? before,
    WhiteboardRead read,
  ) async {
    _log.info('whiteboard opened with its unsaved text back: $_path');
    _show(read);
    if (before != null) {
      _disk
        ..base = before.base
        ..stamp = before.stamp;
    }
    _put(owed);
    _saves.edited();
    await _mergeWith(read);
  }

  /// Applies [next] as the new text; [remember] adds the old text to undo.
  void edit(String next, {bool remember = true}) {
    if (_closed || _document == null || _text == next) return;
    if (remember) {
      _steps.add(_text!);
    }
    _put(next);
    _changed();
    notifyListeners();
  }

  void _put(String text) {
    _document = WhiteboardDocument.parse(text);
    _unread = null;
    _text = text;
  }

  /// The text is another: it is owed to the disk, unless it is back to what
  /// the disk has.
  void _changed() {
    _saves.edited();
    if (!_saves.busy && _text == _disk.base) _saves.markClean();
    _unsaved.changed();
  }

  /// Takes back the last edit.
  void undo() {
    if (_closed || _document == null) return;
    if (_steps.undo(_text!) case final previous?) {
      edit(previous, remember: false);
    } else {
      notifyListeners();
    }
  }

  /// Repeats the edit taken back last.
  void redo() {
    if (_closed || _document == null) return;
    if (_steps.redo(_text!) case final next?) {
      edit(next, remember: false);
    } else {
      notifyListeners();
    }
  }

  /// Writes the text to disk through the library's save path; completes when
  /// the disk has it, or with the write's error.
  Future<void> saveNow() => _saves.saveForClose();

  /// [saveNow] for a caller with nobody to tell: the app leaving the
  /// foreground. A failure is in [failure], and tried again.
  void saveInBackground() => _saves.saveInBackground();

  /// The user asks for the save again: a file that is gone is made again.
  void retry() => _saves.retry();

  /// The file moved to [to], with this whiteboard open: what is on screen
  /// stays, and is saved there from here on.
  void moved(String to) {
    _path = to;
    _saves.newSession();
    if (dirty) _saves.saveInBackground();
  }

  bool _lookAgain = false;
  Future<void>? _looking;

  /// Looks at the file again: something may have changed it. Completes when
  /// the whiteboard shows what the file has, or has it merged with the edits
  /// not saved yet.
  Future<void> reload() {
    _lookAgain = true;
    return _looking ??= _reload().whenComplete(() => _looking = null);
  }

  Future<void> _reload() async {
    await _loaded.future;
    while (_lookAgain && !_closed) {
      _lookAgain = false;
      try {
        await _look();
      } on Object catch (error, stack) {
        _log.error('reload failed: $_path ($error)\n$stack');
      }
    }
  }

  Completer<void>? _settling;

  void _onSettled() {
    _settling?.complete();
    _settling = null;
    if (!_closed) notifyListeners();
  }

  Future<void> _look() async {
    // A save in flight looks at the file by itself, and leaves it known.
    while (_saves.busy) {
      await (_settling ??= Completer<void>()).future;
    }
    if (_closed || _saves.discarded) return;
    final restored = services.unsavedTracker?.takeRestored(_path) ?? false;
    final path = _path;
    if (!restored && await _disk.unchanged(path)) return;
    final read = await _read();
    if (_closed || _saves.discarded) return;
    if (_saves.busy || path != _path) {
      // The file read may be the one from before the save.
      if (restored) services.unsavedTracker?.restored(_path);
      _lookAgain = true;
      return;
    }
    switch (read) {
      case WhiteboardUnreadable(onDisk: false) when _document != null:
        // Gone, or held by another program: what is on screen stays, and a
        // save says what became of the file.
        return;
      case WhiteboardLoaded(:final document) when document.text == _disk.base:
        _disk.stamp = read.stamp;
        return;
      case WhiteboardLoaded(:final document) when restored && _text != null:
        // The user's own act, on this whiteboard: undo takes it back.
        if (_document != null) {
          _steps.add(_text!);
        }
        _disk.adopt(read);
        _put(document.text);
      case _ when dirty:
        await _mergeWith(read);
        notifyListeners();
        return;
      case _:
        _show(read);
    }
    _saves
      ..markClean()
      ..newSession();
    _unsaved.changed();
    _log.info('whiteboard reloaded: $_path');
    notifyListeners();
  }

  /// Merges the edits not saved yet with [read], what the file has now.
  Future<void> _mergeWith(WhiteboardRead read) async {
    if (read case WhiteboardLoaded(:final document)) {
      while (!_closed) {
        final mine = _text!;
        final merge = await mergeWhiteboardsAside(
          base: _disk.base,
          local: mine,
          remote: document.text,
        );
        // An edit came meanwhile: once more, with it.
        if (!identical(_text, mine)) continue;
        final both = merge.text;
        // A save that started meanwhile merges by itself, and one that cannot
        // be merged is the save's to tell: it leaves the other version in the
        // history.
        if (both == null || _saves.saving) return;
        WhiteboardMerges.keep(
          _path,
          merge,
          base: _disk.base,
          ours: mine,
          theirs: document.text,
        );
        _disk.adopt(read);
        if (both != mine) _replace(both);
        _changed();
        if (merge.duplicated.isNotEmpty) {
          _notice(WhiteboardNotice.textKeptTwice);
        }
        return;
      }
    }
  }

  /// The file holds [to], which is [from] merged with what was there; the
  /// edits made since [from] stay over it.
  Future<void> _rebase(String from, String to) async {
    while (true) {
      final mine = _text!;
      if (mine == from) return _replace(to);
      final merge = await mergeWhiteboardsAside(
        base: from,
        local: mine,
        remote: to,
      );
      if (!identical(_text, mine)) continue;
      if (merge.text case final both?) _replace(both);
      return;
    }
  }

  /// [text] in the place of this one, with another's changes in it.
  void _replace(String text) {
    _steps.changedUnder(_text!);
    _put(text);
    if (!_closed) notifyListeners();
  }

  void _notice(WhiteboardNotice notice) {
    if (!_closed) onNotice?.call(notice);
  }

  /// The first failure of a run of them is told; [failure] has the others.
  void _onFailure() {
    final failure = _saves.failure.value;
    _unsaved.changed();
    // The head says a file that is gone, and stops when it is back.
    if (!_closed) notifyListeners();
    if (failure == null || failure.attempts != 1) return;
    _notice(
      failure.error is NoteGoneException
          ? WhiteboardNotice.fileGone
          : WhiteboardNotice.saveFailed,
    );
  }

  /// What the held writes know of their files, by path: the text of a write
  /// that failed is merged, when the whiteboard is opened again, over the
  /// version it was made from.
  static final Map<String, WhiteboardDisk> _held = {};

  Future<void> _hold(
    String path,
    String Function() text,
    Future<void> Function() write,
  ) async {
    final tracker = services.unsavedTracker;
    if (tracker == null) return await write();
    final key = p.canonicalize(path);
    _held[key] = _disk;
    await tracker.hold(path, () => _text ?? '', () async {
      await write();
      if (identical(_held[key], _disk)) _held.remove(key);
    });
  }

  /// Closes the session: unsaved edits are held for the library to finish.
  void close() {
    if (_closed) return;
    _closed = true;
    unawaited(_changes?.cancel());
    // Settled by hand, or on another device: nothing is listed for it.
    if (_document case final document?
        when whiteboardTextsTwice(document).isEmpty) {
      WhiteboardMerges.forget(_path);
    }
    final tracker = services.unsavedTracker;
    try {
      // The write, or its failure, is the tracker's from here on.
      _saves.close().ignore();
      tracker?.unregister(_unsaved);
    } on Object catch (error) {
      // A tracker disposed with the app has no listener left to tell.
      _log.debug('closed after its tracker: $error');
    }
    _saves.failure.removeListener(_onFailure);
  }
}

final class _WhiteboardUnsaved implements UnsavedNote, UnsavedNoteDiscard {
  new(this._session);

  final WhiteboardSession _session;

  void changed() {
    if (_session._closed) return;
    _session.services.unsavedTracker?.noteChanged();
  }

  @override
  String get path => _session.path;

  @override
  bool get unsaved => _session.dirty;

  @override
  String get text => _session.text ?? '';

  @override
  Future<void> save() => _session.saveNow();

  @override
  Future<void> discard() => _session._saves.discard();

  @override
  void restore() => _session._saves.undiscard();
}
