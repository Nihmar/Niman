// The converted book kept in the app's cache (#1481): a book reopened,
// unchanged, is read from there and not out of its zip; a book changed, a
// cache torn or written by another conversion, or a picture gone, is
// converted again.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_document_cache.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const List<int> _png = [0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4, 5, 6];

void main() {
  late Directory dir;
  late String cache;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_doc_cache_');
    cache = p.join(dir.path, 'epub');
    Directory(cache).createSync();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File book({String text = 'It begins.'}) => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    title: 'Novel',
    metadata: '<dc:language>it</dc:language>',
    chapters: [
      (
        path: 'one.xhtml',
        body:
            '<h1 id="a">Chapter one</h1><p>$text</p>'
            '<p><img src="pic.png" alt="P"/></p>'
            '<p><a href="two.xhtml#b">on</a></p>',
      ),
      (path: 'two.xhtml', body: '<h1 id="b">Chapter two</h1><p>The end.</p>'),
    ],
    nav:
        '<ol><li><a href="one.xhtml">One</a></li>'
        '<li><a href="two.xhtml">Two</a></li></ol>',
    files: {'OEBPS/pic.png': _png},
  );

  String folderOf(File file) => pictureDirOf(file.path, cache);

  void expectSame(EpubDocument a, EpubDocument b) {
    expect(b.title, a.title);
    expect(b.markdown, a.markdown);
    expect(b.lineCount, a.lineCount);
    expect(b.contents, a.contents);
    expect(b.links, a.links);
    expect(b.chapters, a.chapters);
    expect(b.language, a.language);
    expect(b.pictures, a.pictures);
    expect(b.counts.lines, a.counts.lines);
    expect(b.counts.chars, a.counts.chars);
  }

  test('a book opened a second time is the one the first read', () async {
    final file = book();
    final first = (await openEpub(file.path, cache)).document;
    expect(File(p.join(folderOf(file), epubDocumentFile)).existsSync(), isTrue);
    final second = (await openEpub(file.path, cache)).document;
    expectSame(first, second);
    expect(second.pictures.values.single, endsWith('0.png'));
    expect(File(second.pictures.values.single).readAsBytesSync(), _png);
  });

  test('the second open does not read the zip', () async {
    final file = book();
    final first = (await openEpub(file.path, cache)).document;
    // Same size, same time, nothing a book can be told apart by but its
    // bytes: it opens from the cache, as the zip is no longer a book.
    final stamp = file.lastModifiedSync();
    final length = file.lengthSync();
    file
      ..writeAsBytesSync(List.filled(length, 0))
      ..setLastModifiedSync(stamp);
    final second = (await openEpub(file.path, cache)).document;
    expectSame(first, second);
  });

  test('a book changed is converted again', () async {
    final file = book();
    final first = (await openEpub(file.path, cache)).document;
    final before = folderOf(file);
    book(text: 'It begins again, and goes on.');
    final second = (await openEpub(file.path, cache)).document;
    expect(first.markdown, contains('It begins.'));
    expect(second.markdown, contains('It begins again, and goes on.'));
    // Another size, another folder: nothing of the old one is read.
    expect(folderOf(file), isNot(before));
  });

  test('a cache that does not read, or is another version, is converted '
      'again and written anew', () async {
    final file = book();
    final first = (await openEpub(file.path, cache)).document;
    final kept = File(p.join(folderOf(file), epubDocumentFile))
      ..writeAsStringSync('{"version": 1, "markdown": ');
    expectSame(first, (await openEpub(file.path, cache)).document);
    expect(jsonDecode(kept.readAsStringSync()), isA<Map<String, Object?>>());

    final other = jsonDecode(kept.readAsStringSync()) as Map<String, Object?>
      ..['version'] = epubConversionVersion + 1
      ..['markdown'] = 'from another conversion';
    kept.writeAsStringSync(jsonEncode(other));
    final again = (await openEpub(file.path, cache)).document;
    expectSame(first, again);
    expect(
      (jsonDecode(kept.readAsStringSync()) as Map)['version'],
      epubConversionVersion,
    );
  });

  test('a picture gone from the folder is extracted again', () async {
    final file = book();
    final first = (await openEpub(file.path, cache)).document;
    File(first.pictures.values.single).deleteSync();
    final second = (await openEpub(file.path, cache)).document;
    expectSame(first, second);
    expect(File(second.pictures.values.single).existsSync(), isTrue);
  });

  test('a book with no picture keeps its text all the same', () async {
    final file = writeTestEpub(
      p.join(dir.path, 'plain.epub'),
      chapters: const [(path: 'one.xhtml', body: '<p>Only words.</p>')],
    );
    final first = (await openEpub(file.path, cache)).document;
    expect(File(p.join(folderOf(file), epubDocumentFile)).existsSync(), isTrue);
    expectSame(first, (await openEpub(file.path, cache)).document);
  });

  test('what a book converts to: change it, and raise epubConversionVersion '
      'so the books kept are converted again', () {
    final file = book();
    final document = readEpub(file.path, folderOf(file));
    expect(
      document.markdown,
      '# Chapter one\n\nIt begins.\n\n![P](epub-picture:0)\n\n'
      '[on](<epub-link:0>)\n\n---\n\n# Chapter two\n\nThe end.\n',
    );
  });
}
