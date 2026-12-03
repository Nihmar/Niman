/// A note view's side of the closed notes' undo (#1406): what it hands the
/// session-wide store when its editor goes, and what it takes back when the
/// note is opened again.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';

/// Hands an editor's undo history to a [ClosedNoteHistories] as the editor
/// goes, and back to the note when it is opened with the text the history
/// ends at.
final class NoteHistoryKeeper {
  /// A keeper over the [store] and the library [root] the view is given;
  /// either null (no library, most widget tests) keeps nothing.
  ///
  /// [fingerprintOf] reads a file's fingerprint off the UI isolate: the
  /// default is [NoteFingerprint.ofFile], and a test gives its own.
  new({
    required this.store,
    required this.root,
    Future<NoteFingerprint?> Function(String path)? fingerprintOf,
  }) : _fingerprintOf = fingerprintOf ?? NoteFingerprint.ofFile;

  /// The store the closed notes' histories are kept in.
  final ClosedNoteHistories? Function() store;

  /// The library the notes are in.
  final String? Function() root;

  final Future<NoteFingerprint?> Function(String path) _fingerprintOf;

  /// Whether the note at [path] has a history kept: asked before it is read,
  /// so only such a note is fingerprinted as it loads.
  bool holds(String path) {
    final kept = store();
    final root = this.root();
    if (kept == null || root == null) return false;
    final rel = pathInLibrary(root, path);
    return rel != null && kept.has(root, rel);
  }

  /// Keeps [history], the undo of the note at [path], whose editor is going:
  /// [saved] is its last save, and what the history ends at is the file once
  /// it has landed.
  ///
  /// [unchanged] is the file's stamp when nothing was owed to it and no save
  /// was running as the editor went (a clean note): the file must still be
  /// that, or it was changed from outside and the buffer is not what it
  /// holds. Null when a write is on its way, which leaves the file as the
  /// buffer is, or when there is no stamp to compare (a test's reader).
  void park(
    String path,
    EditHistory? history,
    Future<void> saved, {
    DiskStamp? unchanged,
  }) {
    final kept = store();
    final root = this.root();
    if (kept == null || root == null || history == null) return;
    if (!history.canUndo && !history.canRedo) return;
    final rel = pathInLibrary(root, path);
    if (rel == null) return;
    kept.park(root, rel, history, _endsAt(path, saved, unchanged));
  }

  Future<NoteFingerprint?> _endsAt(
    String path,
    Future<void> saved,
    DiskStamp? unchanged,
  ) async {
    try {
      await saved;
      if (unchanged != null) {
        if (!unchanged.sameAs(await DiskStamp.ofAsync(path))) return null;
      }
    } on Object {
      return null;
    }
    return await _fingerprintOf(path);
  }

  /// The history the note at [path] had when it was closed, when the file
  /// just read, whose fingerprint is [read], is the one it ended at; else
  /// null. What was kept for the note goes either way.
  Future<EditHistory?> restore(String path, NoteFingerprint? read) async {
    final kept = store();
    final root = this.root();
    final rel = root == null ? null : pathInLibrary(root, path);
    if (kept == null || root == null || rel == null) return null;
    // A reader that hashed nothing (a test's) is asked of the file.
    return await kept.take(root, rel, read ?? await _fingerprintOf(path));
  }
}
