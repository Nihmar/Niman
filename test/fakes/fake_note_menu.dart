// A [NoteMenuSource] a widget test drives by hand (#1454): the entries the
// tree row's menu would have for a note at the path, and a record of what
// was chosen.
import 'package:flutter/material.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/shell_row_menu.dart';

/// The shared entries over canned notes, and what was run.
final class FakeNoteMenu implements NoteMenuSource {
  /// Offers the entries of [noteMenuGroups] for any path; [pinned] says which
  /// notes are pinned.
  new({this.pinned = const <String>{}});

  /// The paths of the pinned notes.
  final Set<String> pinned;

  /// Every `(path, value)` run, in order.
  final List<(String, String)> ran = [];

  /// The row of [path], as the index would hold it.
  Note noteAt(String path) => Note(
    id: path.hashCode & 0x7fffffff,
    path: path,
    parent: 0,
    name: path.split('/').last,
    nameKey: nameSortKey(path.split('/').last),
    isDir: false,
    size: 0,
    modified: DateTime.fromMillisecondsSinceEpoch(0),
    created: DateTime.fromMillisecondsSinceEpoch(0),
    pinned: pinned.contains(path),
  );

  @override
  Future<List<List<RowMenuEntry>>> groups(String path) async =>
      noteMenuGroups(noteAt(path), isQuickNote: false);

  @override
  Future<void> run(
    BuildContext context,
    String path,
    String value,
    Rect anchor,
  ) async => ran.add((path, value));
}
