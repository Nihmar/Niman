/// What a review that is being edited owes its note (#1524).
library;

import 'dart:async';

import 'package:niman/src/annotations/review_block.dart';

/// The review a reader types, and what of it the note has.
///
/// It writes only text the note does not have. A write that is under way
/// does not hold the typing back: what was typed meanwhile is written when
/// it ends. A write that fails keeps the text and waits for the next
/// occasion to try again; the one that follows a failure is not made here.
final class LocalBookReviewSaver {
  /// A saver of `write`, the note having `synced` now, and the reader having
  /// typed `text` (the note's, when not given); `onChanged` is told when what
  /// it says of itself changes.
  new({
    required this._write,
    required String synced,
    String? text,
    this.onChanged,
  }) : _synced = synced,
       text = text ?? synced;

  final Future<void> Function(String review) _write;

  /// Told when [failed], [isSaving] or [isUnsaved] change.
  final void Function()? onChanged;

  String _synced;
  Future<void>? _running;
  bool _failed = false;
  bool _discarded = false;

  /// What is typed.
  String text;

  /// Whether the last write failed and nothing has been written since.
  bool get failed => _failed;

  /// Whether what is typed is not what the note has. The space around it is
  /// not kept there: a new line just begun is no change.
  bool get isDirty => reviewText(text) != reviewText(_synced);

  /// Whether a write is under way.
  bool get isSaving => _running != null;

  /// Whether the reader is in the middle of an edit of their own: text not
  /// written yet, or being written.
  bool get isEditing => isDirty || isSaving;

  /// Whether the disk does not have what is typed yet. A saver that was
  /// discarded owes nothing.
  bool get isUnsaved => !_discarded && isEditing;

  /// What the note says now. True when the field is to show it: the reader
  /// has nothing of their own in it, and it is not what the field holds.
  /// Otherwise the typed text stays, and is written over the note's.
  bool receive(String saved) {
    final mine = isEditing;
    final show = !mine && reviewText(saved) != reviewText(text);
    _synced = saved;
    if (show) text = saved;
    if (!mine && _failed) {
      _failed = false;
      onChanged?.call();
    }
    return show;
  }

  /// Writes what is typed when it is not what the note has; completes when it
  /// is written or failed, never with an error. Run again while a write is
  /// under way, it waits for it: what was typed meanwhile is written at its
  /// end.
  Future<void> save() {
    if (_running case final running?) return running;
    if (_discarded || !isDirty) return Future.value();
    final done = Completer<void>();
    _running = done.future;
    onChanged?.call();
    unawaited(
      _run().whenComplete(() {
        _running = null;
        onChanged?.call();
        done.complete();
      }),
    );
    return done.future;
  }

  /// Like [save], and throws when what is typed could not be written.
  Future<void> flush() async {
    await save();
    if (_discarded) return;
    if (isDirty) throw StateError("The book's note could not be written");
  }

  /// Stops writing: nothing is written from here on, and what is typed is not
  /// owed. Completes when a write that was under way has ended.
  Future<void> discard() {
    _discarded = true;
    return _running ?? Future.value();
  }

  /// Writes again, and writes what is typed if it is not written.
  void restore() {
    _discarded = false;
    unawaited(save());
  }

  Future<void> _run() async {
    while (!_discarded && isDirty) {
      final sent = text;
      try {
        await _write(sent);
      } on Object {
        _failed = true;
        return;
      }
      _synced = sent;
      _failed = false;
    }
  }
}
