// The undo histories of the notes closed in this session (#1406).
//
// An editor is let go when its tab closes, when it is pushed out of the few
// tabs kept alive, when a very long note is not on screen and when the
// library is switched; its undo went with it. Here it is kept instead, in
// memory only, for the rest of the session — and handed back when the note is
// opened again with the text the history ends at, which is what makes it
// safe: an undo steps back over edits, so it is only meaningful over the text
// they made.
//
// "The same text" is the note's file: a [NoteFingerprint] of what the last
// save left on the disk, worked out off the UI isolate. The buffer is never
// hashed here — a novel-length note would cost its O(note) at the moment a
// tab closes — and the text of the note is never kept.
import 'dart:async';
import 'dart:collection';

import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/note_fingerprint.dart';

/// The histories of the closed notes: a bounded, in-memory store keyed by the
/// note's library and its path in it.
final class ClosedNoteHistories {
  /// A store that keeps at most [capUnits] code units of undo text over all
  /// the notes in it, the oldest closed going first.
  new({this.capUnits = defaultCapUnits});

  /// The store the app keeps its closed notes in, for the whole session.
  static final ClosedNoteHistories shared = ClosedNoteHistories();

  /// What all the closed histories may hold together, in code units: 64 MB of
  /// UTF-16. Each one is held to [EditHistory.budget] by itself.
  static const int defaultCapUnits = 32 * 1024 * 1024;

  /// How many code units of undo text the closed notes may hold together.
  final int capUnits;

  final LinkedHashMap<(String, String), _Parked> _parked =
      LinkedHashMap<(String, String), _Parked>();

  int _units = 0;

  /// How many notes have a history here.
  int get length => _parked.length;

  /// How many code units of undo text the closed notes hold.
  int get units => _units;

  /// Whether the note at [path] of the library at [root] has a history here.
  bool has(String root, String path) => _parked.containsKey((root, path));

  /// Keeps [history], which the editor of the note at [path] of the library
  /// at [root] is letting go of.
  ///
  /// [fingerprint] is the file as the note's last save left it, which may
  /// still be on its way; a history it ends up not knowing is dropped. A
  /// history with nothing to undo or redo is not kept.
  void park(
    String root,
    String path,
    EditHistory history,
    Future<NoteFingerprint?> fingerprint,
  ) {
    if (!history.canUndo && !history.canRedo) return;
    // What was being typed is over: typing on after a reopen is a new step.
    history.seal();
    _drop((root, path));
    final parked = _Parked(history, fingerprint);
    final key = (root, path);
    _parked[key] = parked;
    _units += parked.units;
    unawaited(
      fingerprint.then<void>((print) {
        if (print == null) _dropIf(key, parked);
      }, onError: (Object _) => _dropIf(key, parked)),
    );
    _evict();
  }

  /// Takes the history of the note at [path] of the library at [root] out of
  /// the store, for the note that was just read with [current] as its file's
  /// fingerprint: the history when the file is the one it ended at, null when
  /// there is none or the note changed since (on the disk, by a sync).
  ///
  /// The history goes either way: it is the note's to use, or nobody's.
  Future<EditHistory?> take(
    String root,
    String path,
    NoteFingerprint? current,
  ) async {
    final key = (root, path);
    final parked = _parked[key];
    if (parked == null) return null;
    _drop(key);
    if (current == null) return null;
    try {
      return await parked.fingerprint == current ? parked.history : null;
    } on Object {
      return null;
    }
  }

  /// [from] is now at [to]: a note, or a folder with notes under it. What was
  /// kept for a note under it follows.
  void moved(String root, String from, String to) {
    final carried = <(String, String), _Parked>{};
    for (final key in [..._parked.keys]) {
      if (key.$1 != root) continue;
      final path = key.$2;
      if (path != from && !path.startsWith('$from/')) continue;
      carried[(root, to + path.substring(from.length))] = _parked.remove(key)!;
    }
    for (final entry in carried.entries) {
      // Whatever the new name already had is another note's, gone.
      _drop(entry.key);
      _parked[entry.key] = entry.value;
    }
  }

  /// [path] is gone: a note, or a folder with notes under it.
  void deleted(String root, String path) {
    for (final key in [..._parked.keys]) {
      if (key.$1 != root) continue;
      if (key.$2 == path || key.$2.startsWith('$path/')) _drop(key);
    }
  }

  /// Forgets every history.
  void clear() {
    _parked.clear();
    _units = 0;
  }

  void _drop((String, String) key) {
    final parked = _parked.remove(key);
    if (parked != null) _units -= parked.units;
  }

  void _dropIf((String, String) key, _Parked parked) {
    if (identical(_parked[key], parked)) _drop(key);
  }

  /// The oldest closed notes go until what is left fits.
  void _evict() {
    while (_units > capUnits && _parked.isNotEmpty) {
      _drop(_parked.keys.first);
    }
  }
}

/// A history kept, with the file it ends at.
final class _Parked {
  new(this.history, this.fingerprint) : units = history.units;

  final EditHistory history;
  final Future<NoteFingerprint?> fingerprint;

  /// What it held when it was kept, which it holds still.
  final int units;
}
