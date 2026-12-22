// The key an EPUB opened from outside any library is known by: the book's
// own identifier and title when its package names an identifier, else the
// hash of its bytes, and never its path, which changes with every copy a
// share makes.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/reading/outside_book_key.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/epub_builder.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_book_key_'));
  tearDown(() => dir.deleteSync(recursive: true));

  const chapters = [(path: 'one.xhtml', body: '<p>It begins.</p>')];

  String book(
    String name, {
    String title = 'A Test Book',
    String metadata = '',
    String? unique,
  }) => writeTestEpub(
    p.join(dir.path, name),
    chapters: chapters,
    title: title,
    metadata: metadata,
    unique: unique,
  ).path;

  test('is the identifier the package names as unique', () async {
    final path = book(
      'a.epub',
      unique: 'uid',
      metadata:
          '<dc:identifier id="other">urn:other</dc:identifier>'
          '<dc:identifier id="uid">urn:uuid:1234</dc:identifier>',
    );
    expect(await outsideBookKey(path), 'id:urn:uuid:1234|A Test Book');
  });

  test('is the first identifier when none is named unique', () async {
    final path = book(
      'a.epub',
      metadata:
          '<dc:identifier>first-one</dc:identifier>'
          '<dc:identifier>second</dc:identifier>',
    );
    expect(await outsideBookKey(path), 'id:first-one|A Test Book');
  });

  test('is the ISBN when that is what the book is known by', () async {
    final path = book(
      'a.epub',
      metadata: '<dc:identifier>urn:isbn:978-3-16-148410-0</dc:identifier>',
    );
    expect(await outsideBookKey(path), 'id:9783161484100|A Test Book');
  });

  test('goes by the first title, whichever is the main one', () async {
    final path = book(
      'a.epub',
      metadata:
          '<dc:identifier>one</dc:identifier>'
          '<dc:title id="m">Main</dc:title>'
          '<meta refines="#m" property="title-type">main</meta>',
    );
    expect(await outsideBookKey(path), 'id:one|A Test Book');
  });

  test('is the same for the same book at another path', () async {
    const metadata = '<dc:identifier>urn:uuid:1234</dc:identifier>';
    final first = book('a.epub', metadata: metadata);
    final copy = book('cache-7731.epub', metadata: metadata);
    expect(await outsideBookKey(copy), await outsideBookKey(first));
  });

  test('is the hash of the file when it names no identifier', () async {
    final path = book('a.epub');
    final digest = sha256.convert(File(path).readAsBytesSync());
    expect(await outsideBookKey(path), 'sha256:$digest');
  });

  test('is the hash of the file when it is not a book that reads', () async {
    final file = File(p.join(dir.path, 'not-a-book.epub'))
      ..writeAsStringSync('plain text');
    final digest = sha256.convert(file.readAsBytesSync());
    expect(await outsideBookKey(file.path), 'sha256:$digest');
  });

  test('differs between two books sharing a trivial identifier', () async {
    const metadata = '<dc:identifier>1</dc:identifier>';
    final one = book('one.epub', metadata: metadata);
    final two = writeTestEpub(
      p.join(dir.path, 'two.epub'),
      chapters: chapters,
      title: 'Another Book',
      metadata: metadata,
    ).path;
    expect(await outsideBookKey(one), 'id:1|A Test Book');
    expect(await outsideBookKey(two), 'id:1|Another Book');
  });

  test('is the identifier alone when the package names no title', () async {
    final path = book(
      'a.epub',
      title: '',
      metadata: '<dc:identifier>7</dc:identifier>',
    );
    expect(await outsideBookKey(path), 'id:7');
  });

  test('differs between two books of no identifier', () async {
    final one = writeTestEpub(
      p.join(dir.path, 'one.epub'),
      chapters: chapters,
    ).path;
    final two = writeTestEpub(
      p.join(dir.path, 'two.epub'),
      chapters: [(path: 'one.xhtml', body: '<p>Another book.</p>')],
    ).path;
    expect(await outsideBookKey(one), isNot(await outsideBookKey(two)));
  });

  group('of a comic (#1420)', () {
    String comic(String name, Map<String, Object> pages) =>
        writeTestComic(p.join(dir.path, name), pages).path;

    final pages = {'p1.png': testPng(4, 6), 'p2.png': testPng(5, 6)};

    test('is the hash of its pages, not of its file', () async {
      final key = await outsideBookKey(comic('a.cbz', pages));
      expect(key, matches(RegExp(r'^sha256:[0-9a-f]{64}$')));
      final file = File(p.join(dir.path, 'a.cbz')).readAsBytesSync();
      expect(key, isNot('sha256:${sha256.convert(file)}'));
    });

    test('is the same for the same pages at another path and name', () async {
      final first = await outsideBookKey(comic('a.cbz', pages));
      final copy = await outsideBookKey(comic('cache-7731.cbz', pages));
      expect(copy, first);
    });

    test('differs when a page differs', () async {
      final first = await outsideBookKey(comic('a.cbz', pages));
      final other = await outsideBookKey(
        comic('b.cbz', {...pages, 'p2.png': testPng(7, 6)}),
      );
      expect(other, isNot(first));
    });

    test('is refused for a file that is no comic', () async {
      final file = File(p.join(dir.path, 'not.cbz'))
        ..writeAsStringSync('plain text');
      await expectLater(
        outsideBookKey(file.path),
        throwsA(isA<ComicRefused>()),
      );
    });
  });
}
