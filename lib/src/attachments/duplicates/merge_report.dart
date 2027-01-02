/// What *Keep one* did with a group of duplicates (#1582).
library;

/// Why a copy stayed in its place.
enum MergeStay {
  /// It is no longer the same as the one kept, or one of the two is gone or
  /// does not read.
  changed,

  /// Something that names it could not be pointed at the one kept: a note, a
  /// task, the Home.
  linkNotRewritten,

  /// Something still names it that is no link: the search of the text found
  /// it, or could not be made.
  stillNamed,

  /// It is a book with changes that are not saved, and no copy of the one
  /// kept: they would be lost.
  unsaved,

  /// Everything was pointed at the one kept, but the file could not be moved
  /// or deleted.
  notTrashed,

  /// The trash is off and nobody agreed to a deletion for good. Nothing was
  /// done.
  trashOff,
}

/// What an undo of a merge brought back.
final class MergeUndone {
  /// An undo that [restored] some copies and not the [lost] ones, and left the
  /// links as they were in [left].
  const new({
    this.restored = const [],
    this.lost = const [],
    this.left = const [],
  });

  /// Where the copies are again, library-relative: their old places, or beside
  /// them under another name when something else is there now.
  final List<String> restored;

  /// The old paths of the copies that did not come back: gone from the trash.
  final List<String> lost;

  /// The notes and the files of Niman (`todo.txt`, the Home) whose links still
  /// name the file kept: they were edited since, or a copy they named is not
  /// where it was.
  final List<String> left;
}

/// The outcome of one *Keep one*.
final class MergeReport {
  /// The report of a merge; [undo] takes it back, null when nothing can.
  new({
    this.trashed = const [],
    this.stayed = const {},
    this.rewritten = const [],
    this._undo,
  });

  /// The copies that are gone, library-relative: to the trash, or for good.
  final List<String> trashed;

  /// The copies that stayed, library-relative, and why.
  final Map<String, MergeStay> stayed;

  /// The notes, and `todo.txt` and its like, whose links were rewritten:
  /// an open one has to read its file again.
  final List<String> rewritten;

  final Future<MergeUndone> Function()? _undo;
  Future<MergeUndone>? _undone;

  /// Whether [undo] has something to bring back. With the trash off nothing
  /// comes back.
  bool get canUndo => _undo != null;

  /// Brings the copies back from the trash and the texts back to what they
  /// were, but for what was edited since. Once: a second call answers what the
  /// first did.
  ///
  /// Of several merges the last is undone first: a note two of them rewrote is
  /// otherwise one edited since.
  Future<MergeUndone> undo() {
    final undo = _undo;
    if (undo == null) throw StateError('There is nothing to undo');
    return _undone ??= undo();
  }
}
