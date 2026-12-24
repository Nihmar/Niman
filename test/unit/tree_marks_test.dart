// #1549: the marks the tree and the grid share, and the selection mode that
// rides on them — what notifies, what ends it, and what a read of the tree
// lets go of.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/tree_folder_marks.dart';
import 'package:niman/src/ui/tree_marks.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late TreeMarks marks;
  late int told;
  late List<bool> modes;

  setUp(() {
    marks = TreeMarks();
    told = 0;
    modes = [];
    marks.addListener(() => told++);
    marks.selectingListenable.addListener(() => modes.add(marks.selecting));
  });
  tearDown(() => marks.dispose());

  test('start marks the row and starts the selection, once', () {
    marks.start('a.md');
    expect(marks.selecting, isTrue);
    expect(marks.toList(), ['a.md']);
    expect(modes, [true]);

    marks
      ..mark('b.md')
      ..toggle('c.md');
    expect(marks.length, 3);
    // The mode was told of once: only its change is.
    expect(modes, [true]);
  });

  test(
    'startAll starts the selection with every path, anchored at the first',
    () {
      marks.startAll(['a.md', 'b.md', 'c.md'], folder: '');
      expect(marks.selecting, isTrue);
      expect(marks.toList(), ['a.md', 'b.md', 'c.md']);
      expect(marks.anchor, 'a.md');
      expect(modes, [true]);
    },
  );

  test('startAll lets go of the folders that hold the files, and of no other '
      'mark', () {
    marks
      ..start('Zulu')
      ..mark('Zulu/Deep')
      ..mark('Other')
      ..mark('top.md')
      ..startAll(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu');
    expect(marks.toList().toSet(), {
      'Other',
      'top.md',
      'Zulu/Deep/b.md',
      'Zulu/a.md',
    });
  });

  test('the last mark let go ends the selection', () {
    marks
      ..start('a.md')
      ..mark('b.md')
      ..toggle('a.md');
    expect(marks.selecting, isTrue);
    marks.toggle('b.md');
    expect(marks.selecting, isFalse);
    expect(marks.isEmpty, isTrue);
    expect(modes, [true, false]);
  });

  test('the header is asked for by the selection, by a mark with the boxes '
      'shown, and by several without', () {
    marks.toggle('a.md');
    expect(marks.headed, isFalse);
    marks.toggle('b.md');
    expect(marks.headed, isTrue);
    expect(marks.selecting, isFalse);
    marks.toggle('b.md');
    expect(marks.headed, isFalse);

    // The boxes tell nobody: the pane settles it after its frame.
    marks
      ..boxes = true
      ..settle();
    expect(marks.headed, isTrue);
    marks.clear();
    expect(marks.headed, isFalse);
    marks
      ..boxes = false
      ..start('a.md');
    expect(marks.headed, isTrue);
  });

  test('the place is the last row marked, wherever the cursor goes after', () {
    marks
      ..toggle('A/a.md')
      ..moved();
    expect(marks.anchor, isNull);
    expect(marks.place, 'A/a.md');
    marks.clear();
    expect(marks.place, isNull);
  });

  test('only the marks among those kept stay, and none ends it', () {
    marks
      ..start('a.md')
      ..addAll(['b.md', 'c.md']);
    final before = told;
    marks.keepOnly({'b.md', 'a.md', 'z.md'});
    expect(marks.toList(), ['a.md', 'b.md']);
    marks.keepOnly({'b.md', 'a.md'});
    expect(told, before + 1, reason: 'nothing let go of tells nobody');
    marks.keepOnly({});
    expect(marks.selecting, isFalse);
  });

  test('clear lets every mark go, and the selection with them', () {
    marks
      ..start('a.md')
      ..addAll(['b.md', 'c.md'])
      ..clear();
    expect(marks.isEmpty, isTrue);
    expect(marks.selecting, isFalse);
    final before = told;
    marks.clear();
    expect(told, before, reason: 'nothing to let go of tells nobody');
  });

  test('a mark made twice, or a list already marked, tells nobody', () {
    marks.mark('a.md');
    final before = told;
    marks
      ..mark('a.md')
      ..addAll(['a.md']);
    expect(told, before);
  });

  test('without the selection a mark stays plain: no boxes, no mode', () {
    marks.toggle('a.md');
    expect(marks.selecting, isFalse);
    expect(marks.showsBoxes, isFalse);
    marks.boxes = true;
    expect(marks.showsBoxes, isTrue);
    marks
      ..boxes = false
      ..start('b.md');
    expect(marks.showsBoxes, isTrue);
  });

  test('a range takes the place of the marks, or adds to them, and keeps '
      'where it started', () {
    marks
      ..toggle('z.md')
      ..range(['a.md', 'b.md', 'c.md'], from: 'a.md');
    expect(marks.toList(), ['a.md', 'b.md', 'c.md']);
    expect(marks.anchor, 'a.md');
    marks.range(['a.md', 'b.md'], from: 'a.md');
    expect(marks.toList(), ['a.md', 'b.md']);
    marks.range(['y.md'], from: 'y.md', add: true);
    expect(marks.toList(), ['a.md', 'b.md', 'y.md']);
    marks.moved();
    expect(marks.anchor, isNull);
    expect(marks.length, 3);
  });

  test('a mark starts the selection where the bars are the way to it', () {
    marks
      ..startsSelecting = true
      ..range(['a.md', 'b.md'], from: 'a.md');
    expect(marks.selecting, isTrue);
    marks.clear();
    expect(marks.selecting, isFalse);
  });

  test('a key off the marks is theirs until the cursor is moved', () {
    marks.range(['a.md', 'b.md', 'c.md'], from: 'a.md');
    expect(marks.actsFrom('b.md'), isTrue);
    expect(marks.actsFrom(null), isTrue);
    marks.toggle('b.md');
    expect(marks.actsFrom('b.md'), isTrue);
    marks.moved();
    expect(marks.actsFrom('b.md'), isFalse);
    expect(marks.actsFrom('a.md'), isTrue);
    // One mark, and the cursor on it: the row's own.
    marks
      ..clear()
      ..toggle('a.md');
    expect(marks.actsFrom('a.md'), isFalse);
  });

  test('the open note looks selected only while it is, or the boxes tell', () {
    expect(marks.fills('open.md', open: true), isTrue);
    marks.toggle('a.md');
    expect(marks.fills('open.md', open: true), isFalse);
    expect(marks.fills('a.md', open: false), isTrue);
    marks.boxes = true;
    expect(marks.fills('open.md', open: true), isTrue);
  });

  test('several marked rows drag together, one does not', () {
    marks.toggle('a.md');
    expect(marks.dragPaths('a.md'), isNull);
    marks.toggle('b.md');
    expect(marks.dragPaths('a.md'), unorderedEquals(['a.md', 'b.md']));
    expect(marks.dragPaths('c.md'), isNull);
  });

  group('a read of the tree', () {
    late FakeLibrarySession session;

    setUp(() async {
      session = FakeLibrarySession();
      await session.open('/lib', create: false);
      await session.createFolder(parentPath: '', name: 'Zulu');
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await session.createNote(parentPath: '', name: 'alpha');
    });
    tearDown(() => session.dispose());

    test('lets go of a row folded away, outside the selection', () async {
      marks.addAll(['Zulu/inner.md', 'alpha.md']);
      await marks.dropOutside(<String>{}, session);
      expect(marks.toList(), ['alpha.md']);
    });

    test('keeps a row folded away in the selection', () async {
      marks
        ..start('Zulu/inner.md')
        ..mark('alpha.md');
      await marks.dropOutside(<String>{}, session);
      expect(marks.toList(), ['Zulu/inner.md', 'alpha.md']);
    });

    test(
      'under the grid only a row that is gone goes, not one folded',
      () async {
        marks.addAll(['Zulu/inner.md', 'gone.md']);
        await marks.dropOutside(<String>{}, session, folded: false);
        expect(marks.toList(), ['Zulu/inner.md']);
        // The list on screen again: the folded one goes, unless selecting.
        marks.dropFolded(<String>{});
        expect(marks.isEmpty, isTrue);

        marks
          ..start('Zulu/inner.md')
          ..dropFolded(<String>{});
        expect(marks.toList(), ['Zulu/inner.md']);
      },
    );

    test('lets go of a row that is gone, in both', () async {
      marks.addAll(['alpha.md', 'gone.md']);
      await marks.dropOutside(<String>{}, session);
      expect(marks.toList(), ['alpha.md']);

      marks
        ..clear()
        ..start('Zulu/inner.md')
        ..mark('gone.md');
      await marks.dropOutside(<String>{}, session);
      expect(marks.toList(), ['Zulu/inner.md']);
    });

    test('that lost no row asks of the marks made since, once', () async {
      marks.addAll(['Zulu/inner.md', 'alpha.md']);
      await marks.dropOutside({'Zulu'}, session);
      expect(session.missingAsked.single, ['Zulu/inner.md', 'alpha.md']);

      await marks.dropOutside({'Zulu'}, session, mayBeGone: false);
      expect(session.missingAsked, hasLength(1), reason: 'all asked of');

      // Marked from rows on screen that a read had already found gone.
      marks.mark('gone.md');
      await marks.dropOutside({'Zulu'}, session, mayBeGone: false);
      expect(session.missingAsked.last, ['gone.md']);
      expect(marks.toList(), ['Zulu/inner.md', 'alpha.md']);

      await marks.dropOutside({'Zulu'}, session);
      expect(session.missingAsked.last, ['Zulu/inner.md', 'alpha.md']);
    });

    test('ends the selection when what it held is all gone', () async {
      marks.start('gone.md');
      await marks.dropOutside(<String>{}, session);
      expect(marks.selecting, isFalse);
      expect(marks.isEmpty, isTrue);
    });
  });

  test('letting a folder go takes the paths given and no other mark', () {
    marks
      ..startAll(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu')
      ..mark('Zulu/Deep')
      ..mark('top.md');
    expect(marks.under('Zulu').toSet(), {
      'Zulu/Deep/b.md',
      'Zulu/a.md',
      'Zulu/Deep',
    });
    marks.letGo(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu');
    expect(marks.toList(), ['Zulu/Deep', 'top.md']);
    expect(marks.place, 'Zulu');
    expect(marks.selecting, isTrue);

    marks.letGo(['Zulu/Deep', 'top.md'], folder: '');
    expect(marks.selecting, isFalse);
  });

  group('by folder', () {
    late FakeLibrarySession session;
    late TreeFolderMarks folders;
    String? grid;

    setUp(() async {
      grid = null;
      session = FakeLibrarySession();
      await session.open('/lib', create: false);
      await session.createFolder(parentPath: '', name: 'Zulu');
      await session.createFolder(parentPath: 'Zulu', name: 'Deep');
      await session.createNote(parentPath: 'Zulu', name: 'a');
      await session.createNote(parentPath: 'Zulu/Deep', name: 'b');
      await session.createNote(parentPath: '', name: 'top');
      folders = TreeFolderMarks(
        marks: marks,
        session: session,
        gridFolder: () => grid,
      )..attach();
    });
    tearDown(() async {
      folders.dispose();
      await session.close();
      await session.dispose();
    });

    test('a folder is all marked once its last file is, and no longer when '
        'one is let go', () async {
      marks
        ..startAll(['Zulu/a.md'], folder: 'Zulu')
        ..mark('Zulu/Deep');
      await pumpEventQueue();
      expect(await folders.folder(), 'Zulu/Deep');
      expect(folders.value, isFalse, reason: 'Deep is marked, b is not');

      marks.startAll(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu');
      await pumpEventQueue();
      expect(await folders.folder(), 'Zulu', reason: 'not its first file');
      expect(folders.value, isTrue);

      marks.toggle('Zulu/a.md');
      await pumpEventQueue();
      expect(folders.value, isFalse);
      marks.toggle('Zulu/a.md');
      await pumpEventQueue();
      expect(folders.value, isTrue);
      marks.clear();
      await pumpEventQueue();
      expect(folders.value, isFalse);
    });

    test('a file made in the folder is one that is not marked', () async {
      marks.startAll(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu');
      await pumpEventQueue();
      expect(folders.value, isTrue);
      await session.createNote(parentPath: 'Zulu', name: 'c');
      await pumpEventQueue();
      expect(folders.value, isFalse);

      // Marked in its turn: what was read before it does not stand.
      marks.mark('Zulu/c.md');
      await pumpEventQueue();
      expect(folders.value, isTrue);
    });

    test('a file put in the place of a marked one is not marked', () async {
      marks.startAll(['Zulu/Deep/b.md', 'Zulu/a.md'], folder: 'Zulu');
      await pumpEventQueue();
      expect(folders.value, isTrue);
      // As many files as before, and as many marks.
      await session.ops!.rename('Zulu/a.md', 'z.md');
      await pumpEventQueue();
      expect(marks.length, 2);
      expect(folders.value, isFalse);
    });

    test("in the grid it is the folder shown, wherever the marks' last row "
        'is', () async {
      grid = 'Zulu/Deep';
      marks
        ..start('Zulu/Deep/b.md')
        ..mark('top.md');
      await pumpEventQueue();
      expect(folders.value, isTrue);
      grid = '';
      folders.settle();
      await pumpEventQueue();
      expect(folders.value, isFalse);
    });

    test('the paths of a folder are read only when as many are marked, and '
        'once', () async {
      session.pathsReads = 0;
      marks.start('top.md');
      await pumpEventQueue();
      expect(await folders.folder(), '');
      expect(session.pathsReads, 0, reason: 'three files, one mark');

      marks.startAll(['top.md', 'Zulu/a.md', 'Zulu/Deep/b.md'], folder: '');
      await pumpEventQueue();
      expect(folders.value, isTrue);
      expect(session.pathsReads, 1);
      marks
        ..toggle('Zulu/a.md')
        ..startAll(['Zulu/a.md'], folder: '');
      await pumpEventQueue();
      expect(session.pathsReads, 1);
    });

    test('the marked files under a folder leave its marked folders out, and '
        'a folder with none has nothing to let go', () async {
      marks
        ..start('Zulu/Deep')
        ..mark('top.md');
      expect(await folders.holdsFiles('Zulu'), isFalse);
      expect(await folders.filesUnder('Zulu'), isEmpty);
      marks.mark('Zulu/Deep/b.md');
      expect(await folders.holdsFiles('Zulu'), isTrue);
      expect(await folders.filesUnder('Zulu'), ['Zulu/Deep/b.md']);
    });
  });
}
