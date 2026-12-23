// #1549: the grid's tiles answer a menu and `Delete` as the tree's rows do —
// the marked ones' when the tile is one of several marked, its own otherwise,
// the marks let go unless the boxes are shown.
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/folder_grid_marked.dart';
import 'package:niman/src/ui/tree_marks.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late Note alpha;
  late TreeMarks marks;
  late List<String> calls;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'alpha');
    alpha = (await session.find('alpha.md'))!;
    marks = TreeMarks();
    calls = [];
  });
  tearDown(() async {
    marks.dispose();
    await session.dispose();
  });

  FolderGridMarked rules() => FolderGridMarked(
    marks: marks,
    onMarkedMenu: (paths, _) => calls.add('marked menu ${paths.length}'),
    onDeleteMarked: (paths) => calls.add('marked delete ${paths.length}'),
    onMenu: (note, _) => calls.add('menu ${note.path}'),
    onDelete: (path) => calls.add('delete $path'),
  );

  test('one of several marked: their menu and their delete', () {
    marks.addAll(['alpha.md', 'b.md']);
    expect(rules().menu(alpha, Rect.zero), isTrue);
    rules().secondaryTap(
      alpha,
      TapDownDetails(),
      (note, _) => calls.add('own'),
    );
    rules().delete('alpha.md');
    expect(calls, ['marked menu 2', 'marked menu 2', 'marked delete 2']);
    expect(marks.isEmpty, isTrue, reason: 'the delete lets them go');
  });

  test('a tile just let go of, or none under the cursor: the marked ones', () {
    marks
      ..range(['alpha.md', 'b.md'], from: 'alpha.md')
      ..toggle('alpha.md');
    expect(rules().menu(alpha, Rect.zero), isTrue);
    expect(rules().delete('alpha.md'), isTrue);
    expect(calls, ['marked menu 1', 'marked delete 1']);

    marks.range(['alpha.md', 'b.md'], from: 'alpha.md');
    expect(rules().delete(null), isTrue);
    expect(calls.last, 'marked delete 2');
    expect(rules().delete(null), isFalse, reason: 'nothing to delete');
  });

  test('any other tile: its own, the marks let go', () {
    marks.addAll(['b.md', 'c.md']);
    rules().menu(alpha, Rect.zero);
    expect(calls, ['menu alpha.md']);
    expect(marks.isEmpty, isTrue);

    marks.addAll(['b.md', 'c.md']);
    rules().delete('alpha.md');
    expect(calls.last, 'delete alpha.md');
    expect(marks.isEmpty, isTrue);
  });

  test('with the boxes shown a menu on another tile leaves the marks', () {
    marks
      ..boxes = true
      ..addAll(['b.md', 'c.md']);
    rules().secondaryTap(
      alpha,
      TapDownDetails(),
      (note, _) => calls.add('own'),
    );
    expect(calls, ['own']);
    expect(marks.length, 2);
    // Delete is that tile's alone, and lets them go.
    rules().delete('alpha.md');
    expect(marks.isEmpty, isTrue);
  });

  test('with no menu to open the key says so', () {
    final none = FolderGridMarked(marks: marks);
    expect(none.menu(alpha, Rect.zero), isFalse);
  });
}
