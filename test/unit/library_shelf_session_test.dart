// The Shelf through a real session (#1522): a book written to the library
// shows up in the index with what it says about itself, and the library
// closing, mid-read or not, leaves nothing running.
// The XML is written in pieces.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/epub_builder.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory root;

  setUp(() async {
    tmp = await Directory.current.createTemp('niman_shelf_session_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    writeTestEpub(
      p.join(root.path, 'zeno.epub'),
      chapters: [(path: 'c1.xhtml', body: '<p>Trieste.</p>')],
      title: 'La coscienza di Zeno',
      metadata: '<dc:creator>Italo Svevo</dc:creator>',
    );
    writeTestComic(p.join(root.path, 'saga.cbz'), {
      'ComicInfo.xml': testComicInfo(
        '<Series>Saga</Series><Number>1</Number><Writer>Vaughan</Writer>',
      ),
      'p1.png': testPng(4, 4),
    });
    File(p.join(root.path, 'broken.epub')).writeAsStringSync('not a book');
  });

  tearDown(() => tmp.delete(recursive: true));

  LibraryController makeController() => LibraryController(
    () async => AppDatabase(NativeDatabase(File(p.join(tmp.path, 'niman.db')))),
    indexDbFactory: (libraryPath) async => IndexDatabase(
      NativeDatabase(File(p.join(tmp.path, '${p.basename(libraryPath)}.db'))),
    ),
    indexFileOf: (libraryPath) async =>
        File(p.join(tmp.path, '${p.basename(libraryPath)}.db')),
    rescanInterval: const Duration(hours: 1),
  );

  /// The titles the Shelf has, `null` for a book not read or with none.
  Future<List<String?>> titles(LibraryShelf shelf) async => [
    for (final book in (await shelf.queries.page(
      order: ShelfBookOrder.title,
    )).books)
      book.title,
  ];

  test('has no shelf while no library is open, and one for each', () async {
    final controller = makeController();
    expect(controller.librarySettings.shelf, isNull);
    await controller.open(root.path, create: false);
    final first = controller.librarySettings.shelf!;
    expect(first.root, root.path);
    expect(controller.librarySettings.shelf, same(first));
    await controller.close();
    expect(first.isDisposed, isTrue);
    expect(controller.librarySettings.shelf, isNull);
    await controller.open(root.path, create: false);
    expect(controller.librarySettings.shelf, isNot(same(first)));
    await controller.close();
    await controller.dispose();
  });

  test('reads the books of the library into the index when asked', () async {
    final controller = makeController();
    await controller.open(root.path, create: false);
    final shelf = controller.librarySettings.shelf!;
    // The rows are there from the start, and nothing is read before it is
    // asked.
    expect(await titles(shelf), [null, null, null]);
    final changed = shelf.changes.listen((_) {});
    await shelf.want();
    // Every signal is the rows having moved: until the two readable books
    // have what they say, and the broken one is settled.
    await for (final _ in shelf.changes.timeout(const Duration(minutes: 2))) {
      final all = await titles(shelf);
      if (all.whereType<String>().length == 2) break;
    }
    await changed.cancel();
    // The broken one keeps its file name to sort by, and has no title.
    expect(await titles(shelf), [null, 'La coscienza di Zeno', 'Saga 1']);
    final books = await shelf.queries.byPaths(['zeno.epub', 'saga.cbz']);
    expect(books['zeno.epub']!.authors, ['Italo Svevo']);
    expect(books['zeno.epub']!.fingerprint, isNotNull);
    expect(books['saga.cbz']!.authors, ['Vaughan']);
    expect(books['saga.cbz']!.series, 'Saga');
    await controller.close();
    await controller.dispose();
  });

  test('a book written while the library is open is found', () async {
    final controller = makeController();
    await controller.open(root.path, create: false);
    final shelf = controller.librarySettings.shelf!;
    await shelf.want();
    final file = writeTestEpub(
      p.join(root.path, 'later.epub'),
      chapters: [(path: 'c1.xhtml', body: '<p>Later.</p>')],
      title: 'Arrived Later',
    );
    await controller.wrote(root: root.path, files: [file.path]);
    await for (final _ in shelf.changes.timeout(const Duration(minutes: 2))) {
      if ((await titles(shelf)).contains('Arrived Later')) break;
    }
    expect(await titles(shelf), contains('Arrived Later'));
    await controller.close();
    await controller.dispose();
  });

  test('closing the library at once after asking is clean', () async {
    final controller = makeController();
    await controller.open(root.path, create: false);
    final shelf = controller.librarySettings.shelf!;
    final asked = shelf.want();
    await controller.close();
    await asked.then<void>((_) {}, onError: (Object _) {});
    expect(shelf.isDisposed, isTrue);
    await controller.dispose();
  });
}
