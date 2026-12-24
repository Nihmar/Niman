// #1580: the index keeps a row for every file that is not a note, with how
// many notes use it, through triggers on `notes` and `note_links`; and the
// manager's filters, orders and name box are read off it a page at a time.
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';

void main() {
  late IndexDatabase db;
  late AttachmentQueries queries;

  DateTime at(int second) => DateTime.fromMillisecondsSinceEpoch(second * 1000);

  Future<int> addFile(
    String path, {
    int size = 1,
    int modified = 0,
    bool isDir = false,
  }) => db
      .into(db.notes)
      .insert(
        NotesCompanion.insert(
          path: path,
          parent: 0,
          name: path.split('/').last,
          nameKey: nameSortKey(path.split('/').last),
          isDir: isDir,
          size: size,
          modified: at(modified),
          created: at(0),
        ),
      );

  Future<void> change(int id, NotesCompanion to) =>
      (db.update(db.notes)..where((t) => t.id.equals(id))).write(to);

  Future<void> rename(int id, String path) => change(
    id,
    NotesCompanion(
      path: Value(path),
      name: Value(path.split('/').last),
      nameKey: Value(nameSortKey(path.split('/').last)),
    ),
  );

  Future<void> link(int from, int to, [String kind = 'wiki']) => db
      .into(db.noteLinks)
      .insert(
        NoteLinksCompanion.insert(fromNote: from, toNote: to, kind: kind),
      );

  Future<void> unlink(int from, {String? kind}) =>
      (db.delete(db.noteLinks)..where(
            (l) => kind == null
                ? l.fromNote.equals(from)
                : l.fromNote.equals(from) & l.kind.equals(kind),
          ))
          .go();

  Future<List<Attachment>> all({
    AttachmentFilter filter = AttachmentFilter.all,
    AttachmentOrder order = AttachmentOrder.name,
    String text = '',
    Set<int> except = const {},
  }) async => (await queries.page(
    order: order,
    filter: filter,
    text: text,
    except: except,
  )).files;

  Future<List<String>> paths({
    AttachmentFilter filter = AttachmentFilter.all,
    AttachmentOrder order = AttachmentOrder.name,
    String text = '',
  }) async => [
    for (final file in await all(filter: filter, order: order, text: text))
      file.path,
  ];

  Future<int> usesOf(String path) async =>
      (await queries.byPaths([path]))[path]!.uses;

  setUp(() {
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    queries = AttachmentQueries(db);
  });

  group('the rows', () {
    test('are the files that are no notes and no whiteboards, and not the '
        'app’s own', () async {
      await addFile('note.md');
      await addFile('Other.MD');
      await addFile('Plan.canvas');
      await addFile('a/Old.CANVAS');
      await addFile('folder.png', isDir: true);
      await addFile('todo.txt');
      await addFile('done.txt');
      await addFile('calendar.txt');
      await addFile('a/todo.txt');
      await addFile('a/photo.png');
      await addFile('paper.pdf');
      expect(await paths(), ['paper.pdf', 'a/photo.png', 'a/todo.txt']);
    });

    test('are of the kind their extension says, in SQL as in Dart', () async {
      final names = [
        for (final kind in AttachmentKind.values)
          for (final extension in kind.extensions) ...[
            'x$extension',
            'x${extension.toUpperCase()}',
          ],
        'x.zip',
        'x.mp4',
        'x.dart',
        'x',
        'x.jpgx',
      ];
      for (final (index, name) in names.indexed) {
        await addFile('$index/$name');
      }
      for (final filter in AttachmentFilter.values) {
        final kind = filter.kind;
        if (kind == null) continue;
        for (final file in await all(filter: filter)) {
          expect(file.kind, kind, reason: file.path);
          expect(AttachmentKind.of(file.path), kind, reason: file.path);
          expect(file.isBook, BookKind.of(file.path) != null);
        }
      }
      expect((await queries.total()).files, names.length);
    });

    test('agree with the icon the file has in the tree', () {
      for (final kind in AttachmentKind.values) {
        for (final extension in kind.extensions) {
          final family = fileFamilyOf('x$extension');
          expect(
            switch (family) {
              FileFamily.image => AttachmentKind.image,
              FileFamily.audio => AttachmentKind.audio,
              FileFamily.video ||
              FileFamily.archive ||
              FileFamily.code ||
              FileFamily.other => AttachmentKind.other,
              _ => AttachmentKind.document,
            },
            kind,
            reason: extension,
          );
        }
      }
    });

    test('follow their file: changed, renamed, gone', () async {
      final note = await addFile('n.md');
      final id = await addFile('a.png', size: 5, modified: 10);
      await link(note, id);
      await change(id, const NotesCompanion(size: Value(9)));
      expect((await all()).single.size, 9);
      await rename(id, 'b/c.mp3');
      final file = (await all()).single;
      expect(file.path, 'b/c.mp3');
      expect(file.kind, AttachmentKind.audio);
      expect(file.uses, 1);
      expect(file.modified, at(10));
      await rename(id, 'b/c.md');
      expect(await all(), isEmpty);
      await rename(id, 'b/c.png');
      expect((await all()).single.uses, 1);
      await rename(id, 'todo.txt');
      expect(await all(), isEmpty);
      await rename(id, 'c.png');
      await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
      expect(await all(), isEmpty);
    });

    test('count the notes that use the file, each once', () async {
      final a = await addFile('a.md');
      final b = await addFile('b.md');
      final file = await addFile('p.png');
      expect(await usesOf('p.png'), 0);
      await link(a, file);
      await link(a, file, 'prop');
      await link(b, file, 'html');
      await link(b, a);
      expect(await usesOf('p.png'), 2);
      await unlink(a, kind: 'wiki');
      expect(await usesOf('p.png'), 2);
      await unlink(a);
      expect(await usesOf('p.png'), 1);
      await unlink(b);
      expect(await usesOf('p.png'), 0);
    });

    test(
      'name the notes that use the file, each once, as many as asked for',
      () async {
        final b = await addFile('b.md');
        final a = await addFile('a.md');
        final file = await addFile('p.png');
        await link(b, file);
        await link(b, file, 'prop');
        await link(a, file, 'html');
        expect(await queries.usersOf(file), ['a.md', 'b.md']);
        expect(await queries.usersOf(file, limit: 1), ['a.md']);
        expect(await queries.usersOf(a), isEmpty);
      },
    );

    test('of an index from before them are made from what it holds', () async {
      final a = await addFile('a.md');
      final file = await addFile('p.png');
      await link(a, file);
      await link(a, file, 'prop');
      await addFile('todo.txt');
      for (final what in [
        'TRIGGER attachments_add',
        'TRIGGER attachments_drop',
        'TRIGGER attachments_change',
        'TRIGGER attachments_use',
        'TRIGGER attachments_unuse',
        'TABLE $attachmentsTable',
      ]) {
        await db.customStatement('DROP $what');
      }
      await addFile('q.png');
      await db.ensureAttachments();
      await db.ensureAttachments();
      expect(await paths(), ['p.png', 'q.png']);
      expect(await usesOf('p.png'), 1);
      await unlink(a);
      expect(await usesOf('p.png'), 0);
    });
  });

  group('the queries', () {
    test('filter by kind, and by nothing using the file', () async {
      final note = await addFile('n.md');
      final used = await addFile('used.png', size: 10);
      await addFile('free.png', size: 20);
      await addFile('sound.mp3', size: 30);
      await addFile('book.epub', size: 40);
      await addFile('sheet.csv', size: 50);
      await addFile('film.mp4', size: 60);
      await link(note, used);
      expect(await paths(filter: AttachmentFilter.images), [
        'free.png',
        'used.png',
      ]);
      expect(await paths(filter: AttachmentFilter.audio), ['sound.mp3']);
      expect(await paths(filter: AttachmentFilter.documents), [
        'book.epub',
        'sheet.csv',
      ]);
      expect(await paths(filter: AttachmentFilter.other), ['film.mp4']);
      expect(await paths(filter: AttachmentFilter.unused), [
        'film.mp4',
        'free.png',
        'sheet.csv',
        'sound.mp3',
      ], reason: 'a book is read, not used');
      expect(await queries.total(), (files: 6, bytes: 210));
      expect(await queries.total(filter: AttachmentFilter.unused), (
        files: 4,
        bytes: 160,
      ));
      expect(await queries.total(filter: AttachmentFilter.audio), (
        files: 1,
        bytes: 30,
      ));
    });

    test('leave out the files they are told to', () async {
      await addFile('a.png');
      final b = await addFile('b.png', size: 2);
      expect(await all(except: {b}), hasLength(1));
      expect(await queries.total(except: {b}), (files: 1, bytes: 1));
      expect(await queries.everyOne(except: {b}), [(path: 'a.png', size: 1)]);
    });

    test('page every order to its end, ties and kinds mixed', () async {
      const extensions = ['png', 'mp3', 'pdf', 'zip'];
      for (var i = 0; i < 41; i++) {
        await addFile(
          'f${i ~/ 2}/x${i ~/ 3}.${extensions[i % 4]}',
          size: i % 5,
          modified: i % 7,
        );
      }
      for (final order in AttachmentOrder.values) {
        final whole = [for (final file in await all(order: order)) file.path];
        expect(whole, hasLength(41));
        final read = <String>[];
        AttachmentCursor? after;
        do {
          final page = await queries.page(order: order, after: after, limit: 4);
          read.addAll(page.files.map((file) => file.path));
          after = page.next;
        } while (after != null);
        expect(read, whole, reason: order.name);
      }
      final sizes = [
        for (final file in await all(order: AttachmentOrder.size)) file.size,
      ];
      expect(sizes, [...sizes]..sort((a, b) => b - a));
      final times = [
        for (final file in await all(order: AttachmentOrder.modified))
          file.modified,
      ];
      expect(times, [...times]..sort((a, b) => b.compareTo(a)));
    });

    test('find a name by any part of it', () async {
      for (final name in [
        'Città 2024.png',
        'IMG_20240115.jpg',
        'photo 007.png',
        'photo 17.png',
        '100%.png',
      ]) {
        await addFile('a/$name');
      }
      Future<List<String>> found(String text) async => [
        for (final path in await paths(text: text)) path.split('/').last,
      ];
      expect(await found('citta'), ['Città 2024.png']);
      expect(await found('2024 PNG'), ['Città 2024.png']);
      expect(await found('img_2024'), ['IMG_20240115.jpg']);
      expect(await found('0115'), ['IMG_20240115.jpg']);
      expect(await found('007'), ['photo 007.png']);
      expect(await found('photo 7'), ['photo 007.png', 'photo 17.png']);
      expect(await found('8'), isEmpty, reason: 'a run of digits is 8 long');
      expect(await found('0%'), ['100%.png']);
      expect(await found('g_2'), ['IMG_20240115.jpg']);
      expect(await found('a/'), isEmpty, reason: 'the folder is not the name');
      expect((await queries.total(text: 'photo')).files, 2);
      expect(await queries.everyOne(text: '007'), [
        (path: 'a/photo 007.png', size: 1),
      ]);
    });
  });
}
