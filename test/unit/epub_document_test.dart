// An EPUB, read into one Markdown text: its chapters in spine order, its
// table of contents and its own links as lines of that text, its pictures
// extracted to the cache.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_book.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_contents_book.dart';

void main() {
  late Directory dir;
  late String pictures;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_');
    pictures = p.join(dir.path, 'pictures');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  String book(String name) => p.join(dir.path, name);

  group('an EPUB 3, its contents in the nav', () {
    late EpubDocument document;
    const png = [0x89, 0x50, 0x4E, 0x47, 1, 2, 3];
    setUp(() {
      final file = writeTestEpub(
        book('three.epub'),
        title: 'Three',
        chapters: [
          (
            path: 'text/ch1.xhtml',
            body:
                '<h1 id="c1">One</h1>'
                '<p>Go to <a href="ch2.xhtml#deep">two</a>.</p>'
                '<p><img src="../images/pic.png" alt="P"/></p>',
          ),
          (
            path: 'text/ch2.xhtml',
            body:
                '<h1>Two</h1><p>a</p><p id="deep">deep</p>'
                '<p><a href="ch1.xhtml">back</a> '
                '<a href="https://example.com">out</a> '
                '<a href="#deep">here</a></p>',
          ),
        ],
        nav:
            '<ol><li><a href="text/ch1.xhtml">One</a>'
            '<ol><li><a href="text/ch2.xhtml#deep">Deep</a></li></ol></li>'
            '<li><a href="text/ch2.xhtml">Two</a></li></ol>',
        files: {'OEBPS/images/pic.png': png},
      );
      document = readEpub(file.path, pictures);
    });

    test('its chapters are one text, a rule between them', () {
      expect(document.title, 'Three');
      expect(
        document.markdown,
        '# One\n\nGo to [two](<epub-link:0>).\n\n![P](epub-picture:0)'
        '\n\n---\n\n'
        '# Two\n\na\n\ndeep\n\n'
        '[back](<epub-link:1>) [out](<https://example.com>) '
        '[here](<epub-link:2>)\n',
      );
    });

    test('its contents are lines of the text, nested', () {
      expect(document.contents, [
        (title: 'One', line: 0, depth: 0),
        (title: 'Deep', line: 12, depth: 1),
        (title: 'Two', line: 8, depth: 0),
      ]);
      final lines = document.markdown.split('\n');
      expect(lines[8], '# Two');
      expect(lines[12], 'deep');
    });

    test('a line is a place in its chapter, and back (#281)', () {
      expect(document.chapters, [
        (file: 'OEBPS/text/ch1.xhtml', line: 0),
        (file: 'OEBPS/text/ch2.xhtml', line: 8),
      ]);
      const deep = EpubLocation(
        chapter: 'OEBPS/text/ch2.xhtml',
        line: 4,
        fraction: 0.5,
      );
      expect(document.locationAt(12, 0.5), deep);
      expect(document.lineOfLocation(deep), 12);
    });

    test('a line is in the lines of its chapter, the last to the end', () {
      expect(document.chapterLinesAt(0), (start: 0, end: 8));
      expect(document.chapterLinesAt(7), (start: 0, end: 8));
      expect(document.chapterLinesAt(8), (start: 8, end: document.lineCount));
      expect(document.chapterLinesAt(12), (start: 8, end: document.lineCount));
    });

    test('it knows its line count, the breaks of its text (#1306)', () {
      expect(document.lineCount, '\n'.allMatches(document.markdown).length);
    });

    test('a place past its chapter stays in it; a lost chapter is none', () {
      const past = EpubLocation(chapter: 'OEBPS/text/ch1.xhtml', line: 50);
      expect(document.lineOfLocation(past), 7);
      const last = EpubLocation(chapter: 'OEBPS/text/ch2.xhtml', line: 50);
      expect(document.lineOfLocation(last), 14);
      const gone = EpubLocation(chapter: 'OEBPS/text/ch9.xhtml', line: 1);
      expect(document.lineOfLocation(gone), isNull);
    });

    test('a chapter is found whatever its case, or by its name (#282)', () {
      for (final chapter in [
        'oebps/TEXT/ch2.xhtml',
        'ch2.xhtml',
        'CH2.XHTML',
      ]) {
        expect(
          document.lineOfLocation(EpubLocation(chapter: chapter, line: 4)),
          12,
          reason: chapter,
        );
      }
      // A name is a whole file name, not the end of one.
      expect(
        document.lineOfLocation(
          const EpubLocation(chapter: 'h2.xhtml', line: 0),
        ),
        isNull,
      );
    });

    test('its links go to lines; the ones leaving it do not', () {
      expect(document.lineOfLink('epub-link:0'), 12);
      expect(document.lineOfLink('epub-link:1'), 0);
      expect(document.lineOfLink('epub-link:2'), 12);
      expect(document.lineOfLink('https://example.com'), isNull);
      expect(document.lineOfLink('epub-link:9'), isNull);
    });

    test('its pictures are on disk, once', () {
      final path = document.pictures['epub-picture:0'];
      expect(path, p.join(pictures, '0.png'));
      expect(File(path!).readAsBytesSync(), png);
      final modified = File(path).lastModifiedSync();
      final again = readEpub(book('three.epub'), pictures);
      expect(again.pictures, document.pictures);
      expect(File(path).lastModifiedSync(), modified);
    });
  });

  test('chapters read several at a time make the same book', () async {
    const png = [0x89, 0x50, 0x4E, 0x47, 1];
    final file = writeTestEpub(
      book('many.epub'),
      chapters: [
        for (var c = 0; c < 9; c++)
          (
            path: 'text/c$c.xhtml',
            // The same picture in more than one, links to the ones around,
            // and one chapter with no text.
            body: c == 4
                ? '<p> </p>'
                : '<h1 id="t">Chapter $c</h1><p>${'words * ' * (c * 40)}</p>'
                      '<p><img src="../images/p${c % 3}.png" alt="p$c"/> '
                      '<a href="c${(c + 1) % 9}.xhtml#t">next</a> '
                      '<a href="https://example.com/$c">out</a> '
                      '<a href="#t">up</a></p>',
          ),
      ],
      nav: '<ol><li><a href="text/c4.xhtml#t">Four</a></li></ol>',
      omit: {'text/c6.xhtml'},
      files: {for (var i = 0; i < 3; i++) 'OEBPS/images/p$i.png': png},
    );
    final input = InputFileStream(file.path);
    addTearDown(input.closeSync);
    final archive = EpubArchive.open(input);
    final one = parseEpub(archive);
    expect(one.chapters, hasLength(7));
    expect(one.pictures, hasLength(3));
    for (final workers in [1, 2, 3, 20]) {
      final many = await parseEpubParallel(
        file.path,
        archive,
        workers: workers,
        alone: 0,
      );
      final reason = '$workers workers';
      expect(many.pictures, one.pictures, reason: reason);
      expect(many.links, one.links, reason: reason);
      expect(many.contents, one.contents, reason: reason);
      for (final (index, chapter) in one.chapters.indexed) {
        expect(many.chapters[index].file, chapter.file, reason: reason);
        expect(many.chapters[index].markdown, chapter.markdown, reason: reason);
        expect(many.chapters[index].anchors, chapter.anchors, reason: reason);
      }
    }
  });

  test('a book opened to be read comes with its lines scanned', () async {
    final file = writeTestEpub(
      book('scan.epub'),
      chapters: [(path: 'c.xhtml', body: '<h1>One</h1><p>words</p>')],
    );
    final read = await openEpub(file.path, p.join(dir.path, 'cache'));
    expect(read.buffer.text, read.document.markdown);
    expect(read.scan!.revision, read.buffer.revision);
    expect(read.scan!.scope.source, same(read.buffer));
    expect(
      read.scan!.blocks.map((block) => '$block'),
      DocumentScan.of(read.buffer).blocks.map((block) => '$block'),
    );
  });

  test('an EPUB 2: its NCX, a prefixed OPF, a chapter missing', () {
    final file = writeTestEpub(
      book('two.epub'),
      title: 'Two',
      prefix: true,
      chapters: [
        (path: 'a.xhtml', body: '<h2>A</h2>'),
        (path: 'missing.xhtml', body: '<p>gone</p>'),
        (path: 'b.xhtml', body: '<p>B</p>'),
      ],
      omit: {'missing.xhtml'},
      ncx:
          ncxPoint('A', 'a.xhtml', ncxPoint('B', 'b.xhtml')) +
          ncxPoint('Missing', 'missing.xhtml'),
    );
    final document = readEpub(file.path, pictures);
    expect(document.title, 'Two');
    expect(document.markdown, '## A\n\n---\n\nB\n');
    expect(document.contents, [
      (title: 'A', line: 0, depth: 0),
      (title: 'B', line: 4, depth: 1),
      // The page the spine names and the zip lacks has no text: its entry
      // opens at the next chapter, as the conversion's does (#1314).
      (title: 'Missing', line: 4, depth: 0),
    ]);
    expect(document.pictures, isEmpty);
    expect(Directory(pictures).existsSync(), isFalse);
  });

  test('a book with no title is named by its file', () {
    final file = writeTestEpub(
      book('Nameless.epub'),
      title: ' ',
      chapters: [(path: 'a.xhtml', body: '<p>a</p>')],
    );
    expect(readEpub(file.path, pictures).title, 'Nameless');
  });

  test('a file that is not an EPUB it can read is a FormatException', () {
    final text = File(book('text.epub'))..writeAsStringSync('not a zip');
    expect(() => readEpub(text.path, pictures), throwsFormatException);
    final empty = writeTestEpub(book('empty.epub'), chapters: []);
    expect(() => readEpub(empty.path, pictures), throwsFormatException);
  });

  test('a book whose chapters are all missing is a FormatException (#377)', () {
    // The spine names files the archive does not hold, as a malformed or
    // DRM-stripped book does: nothing is left to read.
    final file = writeTestEpub(
      book('hollow.epub'),
      chapters: [
        (path: 'a.xhtml', body: '<p>a</p>'),
        (path: 'b.xhtml', body: '<p>b</p>'),
      ],
      omit: {'a.xhtml', 'b.xhtml'},
    );
    expect(() => readEpub(file.path, pictures), throwsFormatException);
  });

  test('a book with a chapter left opens, its missing ones aside (#377)', () {
    final file = writeTestEpub(
      book('part.epub'),
      chapters: [
        (path: 'gone.xhtml', body: '<p>gone</p>'),
        (path: 'here.xhtml', body: '<p>Here.</p>'),
      ],
      omit: {'gone.xhtml'},
    );
    final document = readEpub(file.path, pictures);
    expect(document.markdown, 'Here.\n');
    expect(document.chapters, [(file: 'OEBPS/here.xhtml', line: 0)]);
  });

  test("a book's pictures have a folder of their own, per version", () {
    final file = writeTestEpub(
      book('v.epub'),
      chapters: [(path: 'a.xhtml', body: '<p>a</p>')],
    );
    final first = pictureDirOf(file.path, dir.path);
    expect(p.dirname(first), dir.path);
    expect(pictureDirOf(file.path, dir.path), first);
    file.writeAsStringSync('changed');
    expect(pictureDirOf(file.path, dir.path), isNot(first));
  });

  test('a nav that is also in the spine still gives the contents (#1303)', () {
    // Sigil, InDesign and Pages list the navigation document in the spine:
    // it is read as a chapter first, and read again for the contents.
    final file = writeTestEpub(
      book('navspine.epub'),
      chapters: [
        (path: 'a.xhtml', body: '<h1>A</h1><p>a</p>'),
        (path: 'b.xhtml', body: '<h1>B</h1><p>b</p>'),
      ],
      nav:
          '<ol><li><a href="a.xhtml">First</a></li>'
          '<li><a href="b.xhtml">Second</a></li></ol>',
      navInSpine: true,
    );
    final document = readEpub(file.path, pictures);
    expect(document.contents.map((entry) => entry.title), ['First', 'Second']);
    expect(document.chapters.map((chapter) => chapter.file), [
      'OEBPS/a.xhtml',
      'OEBPS/b.xhtml',
      'OEBPS/nav.xhtml',
    ]);
  });

  test('the landmarks and the pages are no contents (#1539)', () {
    // A navigation document with no list of its contents: the NCX has it.
    final page = navFile(
      '',
    ).replaceFirst(RegExp('<nav epub:type="toc".*?</nav>', dotAll: true), '');
    final file = writeBook(
      book('landmarks.epub'),
      contentsBook(nav: page, ncx: ncxFile(ncxPoint('Two', 'two.xhtml'))),
    );
    final document = readEpub(file.path, pictures);
    expect(document.contents.map((entry) => entry.title), ['Two']);
  });

  test('a title in a CDATA section is one (#1539)', () {
    final file = writeBook(
      book('cdata.epub'),
      contentsBook(
        nav: navFile(
          '<ol><li><a href="one.xhtml"><![CDATA[Salt & sand]]></a></li></ol>',
        ),
      ),
    );
    final document = readEpub(file.path, pictures);
    expect(document.contents.map((entry) => entry.title), ['Salt & sand']);
  });

  test('a file the spine lists twice is read twice (#1303)', () {
    final file = writeTestEpub(
      book('twice.epub'),
      chapters: [
        (path: 'a.xhtml', body: '<p>Alpha.</p>'),
        (path: 'b.xhtml', body: '<p>Beta.</p>'),
      ],
      again: ['a.xhtml'],
    );
    expect(
      readEpub(file.path, pictures).markdown,
      'Alpha.\n\n---\n\nBeta.\n\n---\n\nAlpha.\n',
    );
  });

  test(
    'a self-closed <title/> swallows neither a chapter nor the nav (#1304)',
    () {
      // XML: an empty title. Read as HTML it would hold the rest of the page,
      // and a book of such chapters would be refused as having none.
      final file = writeTestEpub(
        book('emptytitle.epub'),
        head: '<title/>',
        chapters: [
          (path: 'a.xhtml', body: '<a id="p1"/><h1>A</h1><p>Alpha.</p>'),
          (path: 'b.xhtml', body: '<h1>B</h1><p>Beta.</p>'),
        ],
        nav:
            '<ol><li><a href="a.xhtml">First</a></li>'
            '<li><a href="b.xhtml">Second</a></li></ol>',
      );
      final document = readEpub(file.path, pictures);
      expect(document.markdown, '# A\n\nAlpha.\n\n---\n\n# B\n\nBeta.\n');
      expect(document.contents.map((entry) => entry.title), [
        'First',
        'Second',
      ]);
    },
  );

  test(
    'a contents entry or a link on a page with no text opens the next (#1314)',
    () {
      // A part's title page has no text of its own: what points at it opens
      // where the next chapter does, as the conversion makes it a folder there.
      final file = writeTestEpub(
        book('parts.epub'),
        chapters: [
          (path: 'part.xhtml', body: '<div class="part"></div>'),
          (
            path: 'ch1.xhtml',
            body: '<h1>First</h1><p>one <a href="part.xhtml">back</a></p>',
          ),
          (path: 'ch2.xhtml', body: '<h1>Second</h1>'),
        ],
        nav:
            '<ol><li><a href="part.xhtml">Part One</a><ol>'
            '<li><a href="ch1.xhtml">First</a></li>'
            '<li><a href="ch2.xhtml">Second</a></li></ol></li></ol>',
      );
      final document = readEpub(file.path, pictures);
      expect(
        document.markdown,
        '# First\n\none [back](<epub-link:0>)\n\n---\n\n# Second\n',
      );
      expect(document.contents, [
        (title: 'Part One', line: 0, depth: 0),
        (title: 'First', line: 0, depth: 1),
        (title: 'Second', line: 6, depth: 1),
      ]);
      expect(document.links, [0]);
      expect(document.chapters, [
        (file: 'OEBPS/ch1.xhtml', line: 0),
        (file: 'OEBPS/ch2.xhtml', line: 6),
      ]);
    },
  );
}
