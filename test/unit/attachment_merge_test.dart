// *Keep one* of some identical files (#1582), through a library's real
// operations: every use of a copy names the file kept, and only then the copy
// goes to the trash; an undo brings both back.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

/// A link to a copy, and what is written of it.
typedef _Case = ({
  String what,
  String copy,
  String kept,
  String note,
  String text,
  String after,
});

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late FileHolds holds;
  late LibraryConfigRepo config;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.current.createTemp('niman_merge_');
    dbDir = await Directory.current.createTemp('niman_merge_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    holds = FileHolds();
    config = LibraryConfigRepo(root.path);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: Indexer(db),
      config: config,
      holds: holds,
    );
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  File file(String path) => File(p.joinAll([root.path, ...path.split('/')]));

  Future<void> write(String path, String text) async {
    final target = file(path);
    await target.parent.create(recursive: true);
    await target.writeAsString(text);
  }

  Future<void> seed(Map<String, String> files) async {
    for (final MapEntry(key: path, value: text) in files.entries) {
      await write(path, text);
    }
    await Indexer(db).fullScan(root.path);
    await ensureAttachments(db);
  }

  Future<DuplicateGroup> groupOf(List<String> paths) async =>
      DuplicateGroup((await AttachmentQueries(db).byPaths(paths)).values);

  Future<List<String>> usersOf(String path) async {
    await ops.writer.indexed;
    final dao = NoteDao(db);
    return await dao.referrers.pathsOf([(await dao.find(path))!.id]);
  }

  const cases = <_Case>[
    (
      what: 'a bare name both have, kept at the root',
      copy: 'A/photo.png',
      kept: 'photo.png',
      note: 'A/n.md',
      text: '![[A/photo.png]]',
      after: '![[photo.png]]',
    ),
    (
      what: 'a bare name both have, the copy at the root',
      copy: 'photo.png',
      kept: 'A/photo.png',
      note: 'A/n.md',
      text: '![[photo.png]]',
      after: '![[A/photo.png]]',
    ),
    (
      what: 'a bare name both have, kept beside the note',
      copy: 'B/photo.png',
      kept: 'A/photo.png',
      note: 'A/n.md',
      text: '![[B/photo.png]]',
      after: '![[A/photo.png]]',
    ),
    (
      what: 'a bare name both have, kept elsewhere',
      copy: 'A/photo.png',
      kept: 'B/photo.png',
      note: 'A/n.md',
      text: 'x ![[photo.png|200]] y',
      after: 'x ![[B/photo.png|200]] y',
    ),
    (
      what: 'a bare name of its own',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'n.md',
      text: '![[one.png]] and [[one.png|the picture]]',
      after: '![[two.png]] and [[two.png|the picture]]',
    ),
    (
      what: 'a wiki path',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'n.md',
      text: '![[A/one.png|200x100]]',
      after: '![[B/two.png|200x100]]',
    ),
    (
      what: 'the tail of a path both end with',
      copy: 'A/Img/x.png',
      kept: 'B/Img/x.png',
      note: 'A/n.md',
      text: '![](Img/x.png)',
      after: '![](../B/Img/x.png)',
    ),
    (
      what: 'a Markdown path beside the note',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'A/n.md',
      text: '![alt](one.png "title") [file](one.png)',
      after: '![alt](../B/two.png "title") [file](../B/two.png)',
    ),
    (
      what: 'a Markdown path up the tree',
      copy: 'one.png',
      kept: 'A/Sub/two.png',
      note: 'A/Sub/n.md',
      text: '![](../../one.png)',
      after: '![](two.png)',
    ),
    (
      what: 'a rooted path',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'C/n.md',
      text: '![](/A/one.png)',
      after: '![](/B/two.png)',
    ),
    (
      what: 'an encoded path and one between angle brackets',
      copy: 'A/my one.png',
      kept: 'B/my two.png',
      note: 'n.md',
      text: '![](A/my%20one.png) ![](<A/my one.png>)',
      after: '![](B/my%20two.png) ![](<B/my%20two.png>)',
    ),
    (
      what: 'a page of a PDF',
      copy: 'A/one.pdf',
      kept: 'B/two.pdf',
      note: 'n.md',
      text: '[[one.pdf#page=3|p. 3]] [p](A/one.pdf#page=4)',
      after: '[[two.pdf#page=3|p. 3]] [p](B/two.pdf#page=4)',
    ),
    (
      what: 'an <img>',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'A/n.md',
      text: '<img src="one.png" width="200">',
      after: '<img src="../B/two.png" width="200">',
    ),
    (
      what: 'a definition',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'n.md',
      text: '![pic][r]\n\n[r]: A/one.png',
      after: '![pic][r]\n\n[r]: B/two.png',
    ),
    (
      what: 'the properties, plain, wiki and many at once',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'n.md',
      text:
          '---\n'
          'cover: A/one.png\n'
          'image: "[[one.png]]"\n'
          'related: ["[[A/one.png]]", "[[Other]]"]\n'
          '---\n\nText.\n',
      after:
          '---\n'
          'cover: B/two.png\n'
          'image: "[[two.png]]"\n'
          'related: ["[[B/two.png]]", "[[Other]]"]\n'
          '---\n\nText.\n',
    ),
    (
      what: 'the file a note annotates',
      copy: 'A/one.pdf',
      kept: 'B/two.pdf',
      note: 'n.md',
      text: '---\nannotates: "[[A/one.pdf]]"\n---\n\nText.\n',
      after: '---\nannotates: "[[B/two.pdf]]"\n---\n\nText.\n',
    ),
    (
      what: 'a pipe escaped in a table',
      copy: 'A/photo.png',
      kept: 'B/photo.png',
      note: 'A/n.md',
      text: '| a | b |\n|---|---|\n| ![[photo.png\\|200]] | x |\n',
      after: '| a | b |\n|---|---|\n| ![[B/photo.png\\|200]] | x |\n',
    ),
    (
      what: 'a name a note has too',
      copy: 'A/one.png',
      kept: 'B/Other.png',
      note: 'n.md',
      text: '![[one.png]]',
      after: '![[Other.png]]',
    ),
    (
      what: 'code, which names nothing',
      copy: 'A/one.png',
      kept: 'B/two.png',
      note: 'n.md',
      text: '![[one.png]] `![[one.png]]`',
      after: '![[two.png]] `![[one.png]]`',
    ),
  ];

  for (final (:what, :copy, :kept, :note, :text, :after) in cases) {
    test('rewritten: $what', () async {
      await seed({
        copy: 'same',
        kept: 'same',
        'Other.md': 'Other.\n',
        note: text,
      });
      expect(await usersOf(copy), [note], reason: 'the link names the copy');
      final report = await ops.mergeDuplicates(
        await groupOf([copy, kept]),
        kept,
      );
      expect(report.stayed, isEmpty);
      expect(report.trashed, [copy]);
      expect(await ops.readNote(note), after);
      // The copy gone, the text names the file kept: what the index makes of
      // it from nothing.
      await Indexer(db).fullScan(root.path);
      expect(await usersOf(kept), [note]);
      expect(await file(copy).exists(), isFalse);

      final undone = await report.undo();
      expect(undone.restored, [copy]);
      expect(undone.left, isEmpty);
      expect(await ops.readNote(note), text);
      expect(await file(copy).readAsString(), 'same');
      expect(await usersOf(copy), [note]);
    });
  }

  group('on a whiteboard (#1612)', () {
    // Every way a whiteboard names a file, in a layout of its own: a merge
    // changes the names and not a byte more.
    const text =
        '{"nodes":[\n'
        '  {"id":"a","type":"file","file":"A/one.png","x":0,"y":0,'
        '"width":10,"height":10,"mine":[1, 2]},\n'
        '  {"id":"b","type":"group","background":"A/one.png","x":0,"y":0,'
        '"width":90,"height":90},\n'
        r'  {"id":"c","type":"text","text":"a \"pic\"\n![[one.png]]","x":0,'
        '"y":0,"width":10,"height":10},\n'
        '  {"id":"d","type":"file","file":"Other.md","x":0,"y":0,"width":10,'
        '"height":10}\n'
        '],"edges":[]}\n';
    final after = text
        .replaceAll('"A/one.png"', '"B/two.png"')
        .replaceAll('[[one.png]]', '[[two.png]]');

    Future<void> seedWith(String whiteboard) => seed({
      'A/one.png': 'same',
      'B/two.png': 'same',
      'Other.md': 'Other.\n',
      'Plan.canvas': whiteboard,
    });

    test('its cards, a background and the links of its text follow, and come '
        'back', () async {
      await seedWith(text);
      expect(await usersOf('A/one.png'), ['Plan.canvas']);
      final report = await ops.mergeDuplicates(
        await groupOf(['A/one.png', 'B/two.png']),
        'B/two.png',
      );
      expect(report.stayed, isEmpty);
      expect(report.trashed, ['A/one.png']);
      expect(report.rewritten, ['Plan.canvas']);
      expect(await file('Plan.canvas').readAsString(), after);
      expect(await usersOf('B/two.png'), ['Plan.canvas']);

      final undone = await report.undo();
      expect(undone.restored, ['A/one.png']);
      expect(undone.left, isEmpty);
      expect(await file('Plan.canvas').readAsString(), text);
      expect(await usersOf('A/one.png'), ['Plan.canvas']);
    });

    test('a card that cannot be told from another keeps the copy', () async {
      final twice = text.replaceAll('"id":"b"', '"id":"a"');
      await seedWith(twice);
      final report = await ops.mergeDuplicates(
        await groupOf(['A/one.png', 'B/two.png']),
        'B/two.png',
      );
      expect(report.stayed, {'A/one.png': MergeStay.linkNotRewritten});
      expect(await file('Plan.canvas').readAsString(), twice);
      expect(await file('A/one.png').exists(), isTrue);
    });
  });

  test('two copies in one note, and a third file of the same name', () async {
    await seed({
      'A/x.png': 'same',
      'B/x.png': 'same',
      'C/x.png': 'same',
      'D/x.png': 'other',
      'A/n.md': '![[x.png]] ![](../B/x.png) ![](../D/x.png)\n',
    });
    final report = await ops.mergeDuplicates(
      await groupOf(['A/x.png', 'B/x.png', 'C/x.png']),
      'C/x.png',
    );
    expect(report.trashed.toSet(), {'A/x.png', 'B/x.png'});
    expect(report.rewritten, ['A/n.md']);
    expect(
      await ops.readNote('A/n.md'),
      '![[C/x.png]] ![](../C/x.png) ![](../D/x.png)\n',
    );
    expect(await usersOf('C/x.png'), ['A/n.md']);
    expect(await usersOf('D/x.png'), ['A/n.md']);
    final history = await ops.noteHistory('A/n.md');
    expect(
      history.versions.map((version) => version.reason),
      contains(HistoryReason.replace),
    );
  });

  test('a note that cannot be written keeps its copy, the others go', () async {
    await seed({
      'A/one.png': 'same',
      'B/two.png': 'same',
      'C/kept.png': 'same',
      'bad.md': '![[one.png]]\n',
      'good.md': '![[two.png]]\n',
    });
    // A folder in its place, which neither reads nor takes a note.
    await file('bad.md').delete();
    await Directory(file('bad.md').path).create();
    final report = await ops.mergeDuplicates(
      await groupOf(['A/one.png', 'B/two.png', 'C/kept.png']),
      'C/kept.png',
    );
    expect(report.trashed, ['B/two.png']);
    expect(report.stayed, {'A/one.png': MergeStay.linkNotRewritten});
    expect(await file('A/one.png').exists(), isTrue);
    expect(await ops.readNote('good.md'), '![[kept.png]]\n');
  });

  test('a link the kept name cannot be written in keeps its copy', () async {
    await seed({
      'A/one.png': 'same',
      'B/two #1.png': 'same',
      'n.md': '![[one.png]]\n',
    });
    final report = await ops.mergeDuplicates(
      await groupOf(['A/one.png', 'B/two #1.png']),
      'B/two #1.png',
    );
    expect(report.stayed, {'A/one.png': MergeStay.linkNotRewritten});
    expect(report.trashed, isEmpty);
    expect(await ops.readNote('n.md'), '![[one.png]]\n');
    expect(report.canUndo, isFalse);
  });

  test('a copy changed since the search stays, untouched', () async {
    await seed({
      'a.png': 'same',
      'b.png': 'same',
      'kept.png': 'same',
      'n.md': '![[a.png]] ![[b.png]]\n',
    });
    final found = await groupOf(['a.png', 'b.png', 'kept.png']);
    await write('a.png', 'edit');
    await file('b.png').delete();
    final report = await ops.mergeDuplicates(found, 'kept.png');
    expect(report.stayed, {
      'a.png': MergeStay.changed,
      'b.png': MergeStay.changed,
    });
    expect(await ops.readNote('n.md'), '![[a.png]] ![[b.png]]\n');
  });

  test('a copy changed while the links were rewritten stays', () async {
    await seed({'a.png': 'same', 'kept.png': 'same', 'n.md': '![[a.png]]\n'});
    final report = await ops.mergeDuplicates(
      await groupOf(['a.png', 'kept.png']),
      'kept.png',
      stillNamed: (path) async {
        await write(path, 'longer than it was');
        return false;
      },
    );
    expect(report.stayed, {'a.png': MergeStay.changed});
    expect(await file('a.png').readAsString(), 'longer than it was');
    // The links name the file kept, which has what they showed.
    expect(await ops.readNote('n.md'), '![[kept.png]]\n');
    final undone = await report.undo();
    expect(undone.restored, isEmpty);
    expect(await ops.readNote('n.md'), '![[a.png]]\n');
  });

  test('a copy named by what is no link stays, and one nobody could look '
      'for', () async {
    await seed({'a.png': 'same', 'b.png': 'same', 'kept.png': 'same'});
    final report = await ops.mergeDuplicates(
      await groupOf(['a.png', 'b.png', 'kept.png']),
      'kept.png',
      stillNamed: (path) async =>
          path == 'a.png' || (throw StateError('no search')),
    );
    expect(report.stayed, {
      'a.png': MergeStay.stillNamed,
      'b.png': MergeStay.stillNamed,
    });
  });

  test('a link written while the merge runs keeps its copy', () async {
    await seed({'a.png': 'same', 'kept.png': 'same', 'n.md': 'Text.\n'});
    final report = await ops.mergeDuplicates(
      await groupOf(['a.png', 'kept.png']),
      'kept.png',
      stillNamed: (path) async {
        await ops.saveNote('n.md', 'Now ![[a.png]].\n');
        return false;
      },
    );
    expect(report.stayed, {'a.png': MergeStay.linkNotRewritten});
  });

  test('an open note is saved first; when it will not be, nothing is '
      'done', () async {
    await seed({'a.png': 'same', 'kept.png': 'same', 'n.md': 'Text.\n'});
    final found = await groupOf(['a.png', 'kept.png']);
    await expectLater(
      ops.mergeDuplicates(
        found,
        'kept.png',
        flushOpen: () async => throw StateError('disk full'),
      ),
      throwsStateError,
    );
    expect(await file('a.png').exists(), isTrue);

    var typed = true;
    final report = await ops.mergeDuplicates(
      found,
      'kept.png',
      flushOpen: () async {
        if (!typed) return;
        typed = false;
        await ops.saveNote('n.md', 'Typed ![[a.png]].\n');
      },
    );
    expect(report.trashed, ['a.png']);
    expect(await ops.readNote('n.md'), 'Typed ![[kept.png]].\n');
  });

  test('a file the view holds is let go of before it goes', () async {
    await seed({'a.png': 'same', 'kept.png': 'same'});
    var released = 0;
    final hold = holds.hold(
      file('a.png').path,
      release: () async => released++,
    );
    addTearDown(hold.drop);
    final report = await ops.mergeDuplicates(
      await groupOf(['a.png', 'kept.png']),
      'kept.png',
    );
    expect(report.trashed, ['a.png']);
    expect(released, 1);
  });

  test('a view that does not let go keeps its file, the others go', () async {
    await seed({'a.png': 'same', 'b.png': 'same', 'kept.png': 'same'});
    final hold = holds.hold(
      file('a.png').path,
      release: () async => throw StateError('stuck'),
    );
    addTearDown(hold.drop);
    final report = await ops.mergeDuplicates(
      await groupOf(['a.png', 'b.png', 'kept.png']),
      'kept.png',
    );
    expect(report.stayed, {'a.png': MergeStay.notTrashed});
    expect(report.trashed, ['b.png']);
  });

  test('with the trash off nothing is done unless it is for good', () async {
    await seed({'a.png': 'same', 'kept.png': 'same', 'n.md': '![[a.png]]\n'});
    await ops.setTrashEnabled(enabled: false);
    final found = await groupOf(['a.png', 'kept.png']);
    final asked = await ops.mergeDuplicates(found, 'kept.png');
    expect(asked.stayed, {'a.png': MergeStay.trashOff});
    expect(await ops.readNote('n.md'), '![[a.png]]\n');

    final report = await ops.mergeDuplicates(found, 'kept.png', forGood: true);
    expect(report.trashed, ['a.png']);
    expect(report.canUndo, isFalse);
    expect(report.undo, throwsStateError);
    expect(await file('a.png').exists(), isFalse);
    expect(await ops.trashItems(), isEmpty);
    expect(await ops.readNote('n.md'), '![[kept.png]]\n');
  });

  test('a file that is not of the group is refused', () async {
    await seed({'a.png': 'same', 'kept.png': 'same'});
    await expectLater(
      ops.mergeDuplicates(await groupOf(['a.png', 'kept.png']), 'else.png'),
      throwsArgumentError,
    );
  });

  test('the tasks and the calendar follow, their other lines as they '
      'were', () async {
    await seed({'A/a.pdf': 'same', 'B/kept.pdf': 'same'});
    await file(
      'todo.txt',
    ).writeAsString('(A) Read [[a.pdf]] +home\r\nPlain [x](A/a.pdf)\nNo link');
    await file('done.txt').writeAsString('x 2026-01-02 [[A/a.pdf]]\n');
    await file('calendar.txt').writeAsString('2026-01-03 Exam [[a.pdf]]\n');
    final report = await ops.mergeDuplicates(
      await groupOf(['A/a.pdf', 'B/kept.pdf']),
      'B/kept.pdf',
    );
    expect(report.trashed, ['A/a.pdf']);
    expect(report.rewritten.toSet(), {'todo.txt', 'done.txt', 'calendar.txt'});
    expect(
      await file('todo.txt').readAsString(),
      '(A) Read [[kept.pdf]] +home\r\nPlain [x](B/kept.pdf)\nNo link',
    );
    expect(
      await file('done.txt').readAsString(),
      'x 2026-01-02 [[B/kept.pdf]]\n',
    );
    expect(
      await file('calendar.txt').readAsString(),
      '2026-01-03 Exam [[kept.pdf]]\n',
    );
    // One line edited, one above it added: the others come back.
    await file('todo.txt').writeAsString(
      'New\n(A) Read [[kept.pdf]] +home\r\nPlain, edited [x](B/kept.pdf)\n',
    );
    final undone = await report.undo();
    expect(undone.left, ['todo.txt']);
    expect(
      await file('todo.txt').readAsString(),
      'New\n(A) Read [[a.pdf]] +home\r\nPlain, edited [x](B/kept.pdf)\n',
    );
    expect(await file('done.txt').readAsString(), 'x 2026-01-02 [[A/a.pdf]]\n');
  });

  test('a todo.txt that is not UTF-8 is not written, and keeps the '
      'copy', () async {
    await seed({'a.pdf': 'same', 'kept.pdf': 'same'});
    final bytes = [...'Caff'.codeUnits, 0xe8, ...' [[a.pdf]]\n'.codeUnits];
    await file('todo.txt').writeAsBytes(bytes);
    final report = await ops.mergeDuplicates(
      await groupOf(['a.pdf', 'kept.pdf']),
      'kept.pdf',
    );
    expect(report.stayed, {'a.pdf': MergeStay.linkNotRewritten});
    expect(await file('todo.txt').readAsBytes(), bytes);
  });

  test('the Home, the device one too, and the quick note follow, and come '
      'back', () async {
    await seed({'a.pdf': 'same', 'kept.pdf': 'same'});
    HomeTile tile(String id, String path) => HomeTile(
      id: id,
      kind: HomeTileKind.values.first,
      cell: (x: 0, y: 0, w: 2, h: 2),
      at: 0,
      actions: [
        HomeAction(
          id: id,
          label: id,
          kind: HomeActionKind.openNote,
          path: path,
        ),
      ],
    );
    String? pathOf(HomeLayout? home, String id) =>
        home?[id]?.actions.single.path;
    final home = HomeFile(root.path);
    await home.write(HomeLayout([tile('one', 'a.pdf'), tile('two', 'a.pdf')]));
    await config.update(
      (c) => c.copyWith(
        deviceHome: HomeLayout([tile('mine', 'a.pdf')]).toJson(),
        quickNotePath: 'a.pdf',
      ),
    );
    Future<HomeLayout?> device() async =>
        HomeLayout.fromJson((await config.config).deviceHome);
    final report = await ops.mergeDuplicates(
      await groupOf(['a.pdf', 'kept.pdf']),
      'kept.pdf',
    );
    expect(report.trashed, ['a.pdf']);
    expect(pathOf(await home.read(), 'one'), 'kept.pdf');
    expect(pathOf(await device(), 'mine'), 'kept.pdf');
    expect((await config.config).quickNotePath, 'kept.pdf');

    // A tile edited since is the user's.
    await home.update((now) => now.put(tile('two', 'other.pdf')));
    final undone = await report.undo();
    expect(undone.left, [HomeFile.filePath]);
    expect(pathOf(await home.read(), 'one'), 'a.pdf');
    expect(pathOf(await home.read(), 'two'), 'other.pdf');
    expect(pathOf(await device(), 'mine'), 'a.pdf');
    expect((await config.config).quickNotePath, 'a.pdf');
  });

  group('what is kept of a book by its path', () {
    final origin = BookOrigin(
      catalogId: 'cat',
      entryId: 'id',
      url: 'https://example.com/a.epub',
      at: DateTime.utc(2026),
    );
    late ReadingPositions places;
    late BookOrigins origins;

    setUp(() async {
      await seed({'a.epub': 'same', 'kept.epub': 'same'});
      places = ReadingPositions(root.path);
      origins = BookOrigins(root.path);
      await places.write('a.epub', const PdfLocation(page: 3));
      await origins.record('a.epub', origin);
    });

    test('goes to the file kept, which had none, and comes back', () async {
      final report = await ops.mergeDuplicates(
        await groupOf(['a.epub', 'kept.epub']),
        'kept.epub',
      );
      expect(report.trashed, ['a.epub']);
      expect(await places.read('kept.epub'), const PdfLocation(page: 3));
      expect(await origins.originOf('kept.epub'), origin);
      expect(await places.read('a.epub'), isNull);
      await report.undo();
      expect(await places.read('a.epub'), const PdfLocation(page: 3));
      expect(await places.read('kept.epub'), isNull);
      expect(await origins.originOf('a.epub'), origin);
      expect(await origins.originOf('kept.epub'), isNull);
    });

    test('is not put over what the file kept has', () async {
      await places.write('kept.epub', const PdfLocation(page: 7));
      final report = await ops.mergeDuplicates(
        await groupOf(['a.epub', 'kept.epub']),
        'kept.epub',
      );
      expect(await places.read('kept.epub'), const PdfLocation(page: 7));
      // The library forgets a file that went, as its session does.
      await places.removed(['a.epub']);
      await report.undo();
      expect(await places.read('a.epub'), const PdfLocation(page: 3));
      expect(await places.read('kept.epub'), const PdfLocation(page: 7));
    });
  });

  group('the same book in two files that differ', () {
    Future<MergeReport> keep(String copy, String kept) async =>
        await ops.mergeDuplicates(
          await groupOf([copy, kept]),
          kept,
          evenIfDifferent: true,
        );

    test('stays, unless it was asked for', () async {
      await seed({'a.epub': 'one', 'b.epub': 'another'});
      final report = await ops.mergeDuplicates(
        await groupOf(['a.epub', 'b.epub']),
        'b.epub',
      );
      expect(report.stayed, {'a.epub': MergeStay.changed});
      expect(file('a.epub').existsSync(), isTrue);
    });

    test('goes: its links and its place are of the one kept, and come '
        'back', () async {
      await seed({
        'a.epub': 'one',
        'b.epub': 'another',
        'n.md': '---\nannotates: "[[a.epub]]"\n---\n[[a.epub#page=3|x]]\n',
      });
      final places = ReadingPositions(root.path);
      await places.write('a.epub', const PdfLocation(page: 3));
      final report = await keep('a.epub', 'b.epub');
      expect(report.trashed, ['a.epub']);
      expect(
        await file('n.md').readAsString(),
        '---\nannotates: "[[b.epub]]"\n---\n[[b.epub#page=3|x]]\n',
      );
      expect(await places.read('b.epub'), const PdfLocation(page: 3));
      await report.undo();
      expect(await file('a.epub').readAsString(), 'one');
      expect(
        await file('n.md').readAsString(),
        contains('[[a.epub#page=3|x]]'),
      );
      expect(await places.read('a.epub'), const PdfLocation(page: 3));
      expect(await places.read('b.epub'), isNull);
    });

    test('a place says nothing of a book of another kind, and comes back with '
        'its own', () async {
      await seed({'a.pdf': 'one', 'b.epub': 'another'});
      final places = ReadingPositions(root.path);
      await places.write('a.pdf', const PdfLocation(page: 3));
      final report = await keep('a.pdf', 'b.epub');
      expect(report.trashed, ['a.pdf']);
      expect(await places.read('b.epub'), isNull);
      await places.removed(['a.pdf']);
      await report.undo();
      expect(await places.read('a.pdf'), const PdfLocation(page: 3));
    });
  });

  group('an undo', () {
    test('leaves a note edited since as it is, and says so', () async {
      await seed({
        'a.png': 'same',
        'kept.png': 'same',
        'one.md': '![[a.png]]\n',
        'two.md': '![[a.png]]\n',
      });
      final report = await ops.mergeDuplicates(
        await groupOf(['a.png', 'kept.png']),
        'kept.png',
      );
      await ops.saveNote('one.md', '![[kept.png]]\n\nWritten since.\n');
      final undone = await report.undo();
      expect(undone.restored, ['a.png']);
      expect(undone.left, ['one.md']);
      expect(await ops.readNote('one.md'), '![[kept.png]]\n\nWritten since.\n');
      expect(await ops.readNote('two.md'), '![[a.png]]\n');
      expect(identical(await report.undo(), undone), isTrue);
    });

    test('saves the open notes first, so that an edit not on the disk yet '
        'stands', () async {
      await seed({
        'a.png': 'same',
        'kept.png': 'same',
        'one.md': '![[a.png]]\n',
      });
      String? typed;
      final report = await ops.mergeDuplicates(
        await groupOf(['a.png', 'kept.png']),
        'kept.png',
        flushOpen: () async {
          if (typed case final text?) await ops.saveNote('one.md', text);
        },
      );
      typed = '![[kept.png]] typed\n';
      final undone = await report.undo();
      expect(undone.left, ['one.md']);
      expect(await ops.readNote('one.md'), '![[kept.png]] typed\n');
    });

    test('names no copy that did not come back', () async {
      await seed({
        'a.png': 'same',
        'b.png': 'same',
        'kept.png': 'same',
        'a.md': '![[a.png]]\n',
        'b.md': '![[b.png]]\n',
      });
      final report = await ops.mergeDuplicates(
        await groupOf(['a.png', 'b.png', 'kept.png']),
        'kept.png',
      );
      final trashed = (await ops.trashItems()).firstWhere(
        (item) => item.originalPath == 'a.png',
      );
      await ops.deleteTrashPermanently(trashed.name);
      final undone = await report.undo();
      expect(undone.lost, ['a.png']);
      expect(undone.restored, ['b.png']);
      expect(undone.left, ['a.md']);
      expect(await ops.readNote('a.md'), '![[kept.png]]\n');
      expect(await ops.readNote('b.md'), '![[b.png]]\n');
    });

    test('puts a copy beside a file that took its place', () async {
      await seed({
        'a.png': 'same',
        'kept.png': 'same',
        'n.md': '![[kept.png]]\n',
      });
      final report = await ops.mergeDuplicates(
        await groupOf(['a.png', 'kept.png']),
        'kept.png',
      );
      await write('a.png', 'another');
      final undone = await report.undo();
      expect(undone.restored.single, isNot('a.png'));
      expect(await file('a.png').readAsString(), 'another');
      expect(await file(undone.restored.single).readAsString(), 'same');
    });

    test(
      'of two merges, the last one first, brings a note back whole',
      () async {
        await seed({
          'a.png': 'one',
          'b.png': 'one',
          'c.jpg': 'other',
          'd.jpg': 'other',
          'n.md': '![[a.png]] ![[c.jpg]]\n',
        });
        final first = await ops.mergeDuplicates(
          await groupOf(['a.png', 'b.png']),
          'b.png',
        );
        final second = await ops.mergeDuplicates(
          await groupOf(['c.jpg', 'd.jpg']),
          'd.jpg',
        );
        expect(await ops.readNote('n.md'), '![[b.png]] ![[d.jpg]]\n');
        expect((await second.undo()).left, isEmpty);
        expect((await first.undo()).left, isEmpty);
        expect(await ops.readNote('n.md'), '![[a.png]] ![[c.jpg]]\n');
      },
    );
  });
}
