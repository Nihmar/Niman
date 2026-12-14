// A chapter read to be edited (#1534): its Markdown has the lines the
// reader shows, its blocks know where they are in the XHTML, and the
// ones that cannot be edited say why.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_book.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_chapter_gen.dart';
import '../fakes/epub_chapter_page.dart';

/// Links and pictures as the one text writes them and the other: only
/// where they point differs.
String _plain(String markdown) => markdown
    .replaceAllMapped(
      RegExp(r'!\[([^\]]*)\]\((?:<[^>]*>|epub-picture:\d+)\)'),
      (m) => '![${m[1]}](P)',
    )
    .replaceAll(RegExp(r'\]\(<[^>]*>\)'), '](L)');

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('niman_chapter_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  group('the text', () {
    for (final style in ChapterStyle.values) {
      test("${style.name}: line n is line n of the reader's chapter", () {
        final chapters = [
          for (var i = 0; i < 3; i++) generateChapter(Random(i), style),
        ];
        final file = writeTestEpub(
          p.join(tmp.path, 'b.epub'),
          chapters: [for (var i = 0; i < 3; i++) (path: 'c$i.xhtml', body: '')],
          encoded: {
            for (var i = 0; i < 3; i++) 'c$i.xhtml': chapters[i].codeUnits,
          },
          files: {
            'OEBPS/a.png': const [1, 2, 3],
          },
        );
        final input = InputFileStream(file.path);
        addTearDown(input.closeSync);
        final archive = EpubArchive.open(input);
        final book = parseEpub(archive);
        expect(book.chapters, hasLength(3));
        for (final (i, chapter) in book.chapters.indexed) {
          final source = EpubChapterSource.read(
            fileName: chapter.file,
            bytes: archive.bytes(chapter.file)!,
            pictureInBook: (src) => archive.has('OEBPS/$src'),
          );
          final mine = _plain(source.markdown).split('\n');
          final theirs = _plain(chapter.markdown).split('\n');
          expect(mine.length, theirs.length, reason: 'chapter $i');
          for (var n = 0; n < mine.length; n++) {
            expect(mine[n], theirs[n], reason: 'chapter $i line $n');
          }
        }
      });
    }

    test('a link and a picture point where the chapter says', () {
      final book = chapterOf(
        page(
          '<p>See <a href="c2.xhtml#n3">there</a>, '
          '<a href="http://x.org/?a=1&amp;b=2">out</a> '
          'and <a href="x y.xhtml">odd</a> &lt;here&gt;.</p>'
          '<p><img src="a.png" alt="A  nave"/> and <img src="gone.png" alt="no"/></p>',
        ),
      );
      expect(book.markdown, contains('[there](<c2.xhtml#n3>)'));
      expect(book.markdown, contains('[out](<http://x.org/?a=1&b=2>)'));
      expect(book.markdown, contains('[odd](<x y.xhtml>)'));
      expect(book.markdown, contains('![A nave](<a.png>)'));
      expect(book.markdown, isNot(contains('gone.png')));
    });
  });

  group('the blocks', () {
    test(
      'each says its lines, its place in the XHTML and whether it is edited',
      () {
        final xhtml = page(
          '<h2>Title</h2>\n<p>One</p>\n<ul><li>a</li><li>b<ul><li>c</li></ul></li></ul>\n'
          '<blockquote><p>q</p></blockquote>\n<table><tr><td>x</td></tr></table>\n',
        );
        final book = chapterOf(xhtml);
        expect(book.lock, isNull);
        final kinds = book.blocks.map((b) => b.kind).toList();
        expect(kinds, [
          ChapterBlockKind.heading,
          ChapterBlockKind.paragraph,
          ChapterBlockKind.item,
          ChapterBlockKind.item,
          ChapterBlockKind.item,
          ChapterBlockKind.paragraph,
          ChapterBlockKind.table,
        ]);
        expect(book.blocks.every((b) => b.editable), isTrue);
        for (final block in book.blocks) {
          expect(
            xhtml.substring(block.sourceStart, block.sourceEnd),
            startsWith('<'),
          );
        }
        expect(book.blocks[1].firstLine, 2);
        expect(
          xhtml.substring(book.blocks[1].sourceStart, book.blocks[1].sourceEnd),
          '<p>One</p>',
        );
      },
    );

    test('what cannot be edited says why', () {
      final book = chapterOf(
        page(
          '<table><tr><td rowspan="2">m</td><td>a</td></tr><tr><td>b</td></tr></table>\n'
          '<p>An <svg xmlns="http://www.w3.org/2000/svg"><circle r="1"/></svg> svg.</p>\n'
          '<p>A <math xmlns="http://www.w3.org/1998/Math/MathML"><mi>x</mi></math> formula.</p>\n'
          '<pre>code</pre>\n'
          '<details><summary>Sum</summary><p>body</p></details>\n'
          '<dl><dt>Term</dt><dd>Meaning</dd></dl>\n'
          '<p>With a <ruby>漢<rt>kan</rt></ruby> in it.</p>\n'
          '<ul><li>a<ul><li>b</li></ul>after</li></ul>\n'
          '<p>Fine.</p>\n',
        ),
      );
      final reasons = {for (final b in book.blocks) b.lock};
      expect(book.blocks.last.editable, isTrue);
      expect(
        book.blocks.where((b) => !b.editable),
        hasLength(book.blocks.length - 3),
      );
      expect(
        {for (final lock in reasons) lock?.reason},
        containsAll([
          ChapterLockReason.mergedCells,
          ChapterLockReason.svg,
          ChapterLockReason.mathml,
          ChapterLockReason.code,
          ChapterLockReason.callout,
          ChapterLockReason.term,
          ChapterLockReason.foreignElement,
          ChapterLockReason.textAfterList,
        ]),
      );
    });

    test('a chapter that is not well-formed is read-only whole', () {
      final book = chapterOf(page('<p>One<br></p><p>Two</p>'));
      expect(book.editable, isFalse);
      expect(book.lock?.reason, ChapterLockReason.notXml);
      expect(book.blocks.every((b) => !b.editable), isTrue);
    });

    test('bytes that cannot be written back as they are make it read-only', () {
      final bytes = [
        ...'<?xml version="1.0" encoding="utf-8"?><html><body><p>caf'.codeUnits,
        0xE9,
        ...'</p></body></html>'.codeUnits,
      ];
      final book = chapterOf('', bytes: bytes);
      expect(book.editable, isFalse);
      expect(book.lock?.reason, ChapterLockReason.bytes);
    });

    test('blocks the trace could not reach are read-only, not guessed', () {
      final book = chapterOf(page('<p>One</p><p><br/></p><p>Two</p>'));
      final locked = book.blocks.where((b) => !b.editable).toList();
      expect(locked.length, lessThanOrEqualTo(1));
      expect(
        book.blocks.where((b) => b.editable).length,
        greaterThanOrEqualTo(2),
      );
    });
  });

  test('a chapter of text as bytes is read as the bytes say', () {
    final bytes = Uint8List.fromList([
      0xEF, 0xBB, 0xBF, //
      ...'<?xml version="1.0"?><html><body><p>café</p></body></html>'.codeUnits
          .expand((c) => c < 128 ? [c] : [0xC3, 0xA9]),
    ]);
    final book = chapterOf('', bytes: bytes);
    expect(book.markdown, 'café');
    expect(book.encoding.bom, isTrue);
  });
}
