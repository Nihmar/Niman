import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/query_grouping.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/ui/tree_row_tile.dart' show displayNameOf;
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// The cards of a query board and how many notes carry the tag in all: more
/// than the cards when the list was cut.
typedef QueryNotes = ({List<QueryNote> notes, int total});

/// What a board over a tag query reads and writes (#1489): the notes of the
/// tag with the value of the board's field, and the field of one of them.
abstract interface class KanbanQueryStore {
  /// The notes [query] names, in path order, with their field's value, and
  /// how many there are in all.
  Future<QueryNotes> notes(KanbanQuery query);

  /// Writes [value] as the [field] of the note at [path], or takes the field
  /// away when it is null: one note write, the history of the note kept. Of a
  /// field with several values only the one written [from] changes.
  Future<void> setField(
    String path,
    String field,
    String? value, {
    String? from,
  });

  /// Fires when the index changed: the notes may have moved.
  Stream<void> get changes;
}

/// The store over the open library's session.
final class SessionQueryStore implements KanbanQueryStore {
  /// Reads and writes through [session]; a move first saves the open notes
  /// that hold edits through [tracker], as a replace does, and has the open
  /// editors take what it wrote.
  new(this.session, {this.tracker});

  /// The open library.
  final LibrarySession session;

  /// The open notes' unsaved edits, or null where there are none to see.
  final UnsavedTracker? tracker;

  /// The edit sessions of the board's writes. Each write is a session of its
  /// own, so the text it replaces is kept as a version (the first save of a
  /// session is); the editor's sessions count from one, these from far
  /// above it, so none is ever taken for one of the editor's.
  static int _editSessions = 1 << 40;

  @override
  Future<QueryNotes> notes(KanbanQuery query) async {
    final Object? source = await session.tagSource;
    if (source is! TagFieldSource) {
      return (notes: const <QueryNote>[], total: 0);
    }
    final found = await source.notesWithTagField(query.tag, query.field);
    return (
      notes: [
        for (final row in found.notes)
          QueryNote(
            path: row.note.path,
            title: displayNameOf(row.note),
            modified: row.note.modified,
            value: row.value,
          ),
      ],
      total: found.total,
    );
  }

  @override
  Future<void> setField(
    String path,
    String field,
    String? value, {
    String? from,
  }) async {
    final ops = session.ops;
    final root = session.root;
    if (ops == null || root == null) return;
    final absolute = p.join(root, path);
    // The note may be open with edits the disk does not have: they are saved
    // first, or the editor's next save would write the old field over the
    // move (#1042's rule for a replace). A save that fails stops the move
    // before it touches the note.
    await tracker?.saveUnder(absolute);
    final moved = await ops.editNote(
      path,
      (text) => withQueryField(text, field, value, from: from),
      editSession: ++_editSessions,
    );
    if (!moved) return;
    // The open editor of the note takes the text the move wrote; it holds
    // nothing the file does not, since it was saved above.
    tracker?.notifyDiskChanged({absolute});
  }

  @override
  Stream<void> get changes => session.events;
}

/// The store of the open library, or null where there is none (a view with
/// no library session): the board then says it has no notes.
final kanbanQueryStoreProvider = Provider<KanbanQueryStore?>((ref) {
  try {
    return SessionQueryStore(
      ref.watch(librarySessionProvider),
      tracker: ref.watch(unsavedTrackerProvider),
    );
  } on Object {
    return null;
  }
});
