import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/query_grouping.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/ui/tree_row_tile.dart' show displayNameOf;

/// What a board over a tag query reads and writes (#1489): the notes of the
/// tag with the value of the board's field, and the field of one of them.
abstract interface class KanbanQueryStore {
  /// The notes [query] names, in path order, with their field's value.
  Future<List<QueryNote>> notes(KanbanQuery query);

  /// Writes [value] as the [field] of the note at [path], or takes the field
  /// away when it is null: one note write, the history of the note kept.
  Future<void> setField(String path, String field, String? value);

  /// Fires when the index changed: the notes may have moved.
  Stream<void> get changes;
}

/// The store over the open library's session.
final class SessionQueryStore implements KanbanQueryStore {
  /// Reads and writes through [session].
  new(this.session);

  /// The open library.
  final LibrarySession session;

  /// The edit sessions of the board's writes. Each write is a session of its
  /// own, so the text it replaces is kept as a version (the first save of a
  /// session is); the editor's sessions count from one, these from far
  /// above it, so none is ever taken for one of the editor's.
  static int _editSessions = 1 << 40;

  @override
  Future<List<QueryNote>> notes(KanbanQuery query) async {
    final Object? source = await session.tagSource;
    if (source is! TagFieldSource) return const <QueryNote>[];
    final rows = await source.notesWithTagField(query.tag, query.field);
    return [
      for (final row in rows)
        QueryNote(
          path: row.note.path,
          title: displayNameOf(row.note),
          modified: row.note.modified,
          value: row.value,
        ),
    ];
  }

  @override
  Future<void> setField(String path, String field, String? value) async {
    final ops = session.ops;
    if (ops == null) return;
    final text = await ops.readNote(path);
    final next = withQueryField(text, field, value);
    if (next == text) return;
    await ops.saveNote(path, next, editSession: ++_editSessions);
  }

  @override
  Stream<void> get changes => session.events;
}

/// The store of the open library, or null where there is none (a view with
/// no library session): the board then says it has no notes.
final kanbanQueryStoreProvider = Provider<KanbanQueryStore?>((ref) {
  try {
    return SessionQueryStore(ref.watch(librarySessionProvider));
  } on Object {
    return null;
  }
});
