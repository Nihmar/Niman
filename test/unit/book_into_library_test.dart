// A book brought into the library keeps its name, is made a free one when
// another file has it, is used as it is when it is the same book already
// there, and is never seen half written (#281).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/book_into_library.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late Directory library;
  late File source;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_book_into_');
    library = Directory(p.join(dir.path, 'library'))..createSync();
    source = File(p.join(dir.path, 'cache', '17-Dune.epub'))
      ..createSync(recursive: true)
      ..writeAsStringSync('the book');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<BookAdded> add(String folder, [String fileName = 'Dune.epub']) =>
      addBookToLibrary(
        libraryRoot: library.path,
        folder: folder,
        source: source.path,
        fileName: fileName,
      );

  group('bookFileName', () {
    test('is the name a share came with, else the file’s', () {
      expect(bookFileName('/cache/17-Dune.epub', 'Dune.epub'), 'Dune.epub');
      expect(bookFileName('/cache/17-Dune.epub', null), '17-Dune.epub');
      expect(bookFileName('/cache/17-Dune.epub', '  '), '17-Dune.epub');
      expect(bookFileName(r'C:\books\Dune.epub', null), 'Dune.epub');
    });

    test('always ends in .epub, however the name is spelt', () {
      expect(bookFileName('/cache/x', 'Dune.EPUB'), 'Dune.epub');
      expect(bookFileName('/cache/x', 'msf:1234'), 'msf1234.epub');
      expect(bookFileName('/cache/x', 'Dune v1.2'), 'Dune v1.2.epub');
    });

    test('keeps a comic’s own extension, lower-cased (#1420)', () {
      expect(bookFileName('/cache/x', 'Orion 01.CBZ'), 'Orion 01.cbz');
      expect(bookFileName('/cache/x', 'a.cbr'), 'a.cbr');
      expect(bookFileName('/cache/17-b.cb7', null), '17-b.cb7');
      expect(bookFileName(r'C:\comics\c.cbt', null), 'c.cbt');
      expect(bookFileName('/cache/x', 'msf:12.cbz'), 'msf12.cbz');
      expect(bookFileName('/cache/x', '???.cbz'), 'Book.cbz');
    });

    test('is a name the library can hold', () {
      expect(bookFileName('/cache/x', r'a/b\c?.epub'), 'c.epub');
      expect(bookFileName('/cache/x', '???.epub'), 'Book.epub');
    });
  });

  group('addBookToLibrary', () {
    test('copies the book under its name, making the folder', () async {
      final added = await add('Books/Sci-fi');
      expect(added, (path: 'Books/Sci-fi/Dune.epub', reused: false));
      final copy = File(p.join(library.path, 'Books', 'Sci-fi', 'Dune.epub'));
      expect(copy.readAsStringSync(), 'the book');
      expect(source.existsSync(), isTrue, reason: 'the source is not moved');
    });

    test(
      'keeps a comic under its extension, free names and reuse alike',
      () async {
        final comic = File(p.join(dir.path, 'cache', '9-Orion.cbz'))
          ..writeAsStringSync('the comic');
        Future<BookAdded> addComic() => addBookToLibrary(
          libraryRoot: library.path,
          folder: 'Comics',
          source: comic.path,
          fileName: bookFileName(comic.path, 'Orion 01.CBZ'),
        );
        expect(await addComic(), (path: 'Comics/Orion 01.cbz', reused: false));
        expect(await addComic(), (path: 'Comics/Orion 01.cbz', reused: true));
        expect(
          File(p.join(library.path, 'Comics', 'Orion 01.cbz'))
              .readAsStringSync(),
          'the comic',
        );
      },
    );

    test('puts it at the top for the empty folder', () async {
      expect(await add(''), (path: 'Dune.epub', reused: false));
      expect(File(p.join(library.path, 'Dune.epub')).existsSync(), isTrue);
    });

    test('finds a free name when another file holds it', () async {
      File(p.join(library.path, 'Dune.epub')).writeAsStringSync('another');
      expect(await add(''), (path: 'Dune_1.epub', reused: false));
      expect(
        File(p.join(library.path, 'Dune.epub')).readAsStringSync(),
        'another',
      );
    });

    test('uses the same book under a name it was given before', () async {
      File(p.join(library.path, 'Dune.epub')).writeAsStringSync('another');
      await add('');
      expect(await add(''), (path: 'Dune_1.epub', reused: true));
      expect(library.listSync(), hasLength(2));
    });

    test('uses the same book when it is already at that name', () async {
      await add('Books');
      final held = File(p.join(library.path, 'Books', 'Dune.epub'));
      final stamp = DateTime(2020);
      held.setLastModifiedSync(stamp);
      expect(await add('Books'), (path: 'Books/Dune.epub', reused: true));
      expect(held.lastModifiedSync(), stamp, reason: 'not written again');
      expect(Directory(p.join(library.path, 'Books')).listSync(), hasLength(1));
    });

    test('leaves nothing hidden behind', () async {
      await add('Books');
      expect(
        [
          for (final file in Directory(
            p.join(library.path, 'Books'),
          ).listSync())
            p.basename(file.path),
        ],
        ['Dune.epub'],
      );
    });

    test('throws, and leaves nothing, when the source is gone', () async {
      source.deleteSync();
      await expectLater(add('Books'), throwsA(isA<FileSystemException>()));
      expect(
        Directory(p.join(library.path, 'Books')).listSync(),
        isEmpty,
        reason: 'no file, no temp',
      );
    });
  });

  group('placeBookFile', () {
    late Directory books;

    setUp(() => books = Directory(p.join(library.path, 'Books'))..createSync());

    File written(String content, [String name = '.Dune.epub.niman-tmp-1']) =>
        File(p.join(books.path, name))..writeAsStringSync(content);

    Future<BookAdded> place(File temp, [String fileName = 'Dune.epub']) =>
        placeBookFile(
          directory: books,
          folder: 'Books',
          fileName: fileName,
          temp: temp,
        );

    List<String> names() =>
        [for (final file in books.listSync()) p.basename(file.path)]..sort();

    test('renames the finished file in, under its name', () async {
      expect(await place(written('the book')), (
        path: 'Books/Dune.epub',
        reused: false,
      ));
      expect(names(), ['Dune.epub']);
      expect(
        File(p.join(books.path, 'Dune.epub')).readAsStringSync(),
        'the book',
      );
    });

    test('takes a free name when another book has it', () async {
      File(p.join(books.path, 'Dune.epub')).writeAsStringSync('another');
      expect((await place(written('the book'))).path, 'Books/Dune_1.epub');
      expect(names(), ['Dune.epub', 'Dune_1.epub']);
    });

    test('uses the same book already there, and drops the temp', () async {
      File(p.join(books.path, 'Dune.epub')).writeAsStringSync('the book');
      expect(await place(written('the book')), (
        path: 'Books/Dune.epub',
        reused: true,
      ));
      expect(names(), ['Dune.epub']);
    });

    test('finds the same book under a free name it was given before', () async {
      File(p.join(books.path, 'Dune.epub')).writeAsStringSync('another');
      File(p.join(books.path, 'Dune_1.epub')).writeAsStringSync('the book');
      expect((await place(written('the book'))).path, 'Books/Dune_1.epub');
      expect(names(), ['Dune.epub', 'Dune_1.epub']);
    });

    test(
      'puts a book at the top of the library when there is no folder',
      () async {
        final top = File(p.join(library.path, '.Dune.epub.niman-tmp-2'))
          ..writeAsStringSync('the book');
        final placed = await placeBookFile(
          directory: library,
          folder: '',
          fileName: 'Dune.epub',
          temp: top,
        );
        expect(placed.path, 'Dune.epub');
      },
    );
  });
}
