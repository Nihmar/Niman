/// The text and save history of an open whiteboard (#1608, #1609): loading
/// it off the UI isolate, the undo and redo texts, the dirty state and the
/// debounced writes through the library's note writer.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The open whiteboard's text, document, undo history and save state.
final class WhiteboardSession extends ChangeNotifier {
  /// The session for the whiteboard at absolute [path], saving through
  /// [services].
  new({required this.path, required this.services}) {
    _unsaved = _WhiteboardUnsaved(this);
    services.unsavedTracker?.register(_unsaved!);
  }

  /// Absolute path of the `.canvas` file.
  final String path;

  /// The library services the save goes through.
  final NoteServices services;

  WhiteboardDocument? _document;
  WhiteboardUnreadable? _unread;
  String? _text;
  Timer? _saveTimer;
  Future<void>? _saving;
  bool _dirty = false;
  final int _editSession = 1;
  final List<String> _undo = [];
  final List<String> _redo = [];
  _WhiteboardUnsaved? _unsaved;
  bool _closed = false;

  /// The document read, or null before loading or when unreadable.
  WhiteboardDocument? get document => _document;

  /// Why the file is not JSON Canvas, when it is not.
  WhiteboardUnreadable? get unread => _unread;

  /// The file's text as it stands, or null before loading.
  String? get text => _text;

  /// Whether the buffer holds edits the disk does not have yet.
  bool get dirty => _dirty;

  /// Whether there is an edit to undo.
  bool get canUndo => _undo.isNotEmpty;

  /// Whether an undone edit can be redone.
  bool get canRedo => _redo.isNotEmpty;

  /// How many edits are on the undo stack.
  int get undoDepth => _undo.length;

  /// Reads the file with [seam], or off the UI isolate when null.
  Future<void> load(Future<WhiteboardRead> Function()? seam) async {
    final read = seam != null ? await seam() : await readWhiteboard(path);
    if (_closed) return;
    switch (read) {
      case WhiteboardLoaded(:final document):
        _take(document.text);
      case WhiteboardUnreadable():
        _unread = read;
        _text = read.text;
    }
    notifyListeners();
  }

  void _take(String text) {
    _document = WhiteboardDocument.parse(text);
    _unread = null;
    _text = text;
  }

  /// Applies [next] as the new text; [remember] adds the old text to undo.
  void edit(String next, {bool remember = true}) {
    if (_closed || _text == next) return;
    if (remember) {
      _undo.add(_text!);
      if (_undo.length > 100) _undo.removeAt(0);
      _redo.clear();
    }
    _take(next);
    _dirty = true;
    _unsaved?.changed();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(saveNow());
    });
  }

  /// Takes back the last edit.
  void undo() {
    if (_closed || _undo.isEmpty) return;
    final previous = _undo.removeLast();
    _redo.add(_text!);
    edit(previous, remember: false);
  }

  /// Repeats the edit taken back last.
  void redo() {
    if (_closed || _redo.isEmpty) return;
    final next = _redo.removeLast();
    _undo.add(_text!);
    edit(next, remember: false);
  }

  /// Writes the text to disk through the library's save path.
  Future<void> saveNow() async {
    final text = _text;
    if (text == null || _closed) return;
    _saveTimer?.cancel();
    final previous = _saving;
    final next = () async {
      if (previous != null) {
        try {
          await previous;
        } on Object {
          // A failed earlier save does not hold this one.
        }
      }
      final save = services.saveNote;
      if (save != null) {
        await save(path, text, editSession: _editSession);
      } else if (services.writeNote != null) {
        await services.writeNote!(path, text);
      } else {
        await _writeWhiteboardFile(path, text);
      }
      if (_text == text) _dirty = false;
      _unsaved?.changed();
    }();
    _saving = next;
    await next;
  }

  /// Closes the session: unsaved edits are held for the library to finish.
  void close() {
    if (_closed) return;
    _saveTimer?.cancel();
    final text = _text;
    if (_dirty && text != null) {
      final tracker = services.unsavedTracker;
      if (tracker != null) {
        try {
          unawaited(tracker.hold(path, () => text, saveNow));
        } on Object {
          unawaited(saveNow());
        }
      } else {
        unawaited(saveNow());
      }
    } else {
      services.unsavedTracker?.unregister(_unsaved!);
    }
    _closed = true;
  }
}

final class _WhiteboardUnsaved implements UnsavedNote {
  new(this._session);

  final WhiteboardSession _session;

  void changed() {
    try {
      _session.services.unsavedTracker?.noteChanged();
    } on Object {
      // A tracker already disposed at teardown has no listener left to tell.
    }
  }

  @override
  String get path => _session.path;

  @override
  bool get unsaved => _session.dirty;

  @override
  String get text => _session.text ?? '';

  @override
  Future<void> save() => _session.saveNow();
}

/// Writes [text] to the whiteboard at [path] off the UI isolate. A top-level
/// function so the isolate closure carries only the two strings, never the
/// session that holds UI timers.
Future<void> _writeWhiteboardFile(String path, String text) =>
    Isolate.run(() async {
      await File(path).writeAsString(text);
    });
