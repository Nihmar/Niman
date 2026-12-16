// An edited chapter back into its XHTML (#1534): the bytes — encodings,
// line endings, special spaces — and the markup a book may hold in a
// paragraph that is not tags and words.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_edit.dart';

Uint8List _utf16(String text, {required bool bigEndian, bool bom = true}) {
  final out = BytesBuilder();
  void unit(int value) => out.add(
    bigEndian ? [value >> 8, value & 0xFF] : [value & 0xFF, value >> 8],
  );
  if (bom) unit(0xFEFF);
  text.codeUnits.forEach(unit);
  return out.takeBytes();
}

void main() {
  group('encodings', () {
    final text = page('<p>Café uno due.</p><p>Resta.</p>');

    test('UTF-8 behind a byte order mark', () {
      final book = chapterOf(
        '',
        bytes: [0xEF, 0xBB, 0xBF, ...utf8.encode(text)],
      );
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('uno', 'tre'),
      );
      expect(result.bytes.take(3), [0xEF, 0xBB, 0xBF]);
      expect(
        utf8.decode(result.bytes.skip(3).toList()),
        contains('Café tre due.'),
      );
    });

    test('UTF-16, little and big endian, with a mark and without', () {
      for (final (big, bom) in [
        (false, true),
        (true, true),
        (false, false),
        (true, false),
      ]) {
        final book = chapterOf(
          '',
          bytes: _utf16(text, bigEndian: big, bom: bom),
        );
        expect(book.lock, isNull, reason: '$big $bom');
        final same = writeChecked(book, book.markdown);
        expect(same.bytes, book.bytes);
        final result = writeChecked(
          book,
          book.markdown.replaceFirst('uno', '日本'),
        );
        final again = chapterOf('', bytes: result.bytes);
        expect(again.markdown, contains('日本 due'));
        expect(
          result.bytes.take(2),
          bom ? (big ? [0xFE, 0xFF] : [0xFF, 0xFE]) : isNot(isEmpty),
        );
      }
    });

    test('a declared single-byte encoding keeps its bytes', () {
      final bytes = [
        ...'<?xml version="1.0" encoding="windows-1252"?><html><body><p>caf'
            .codeUnits,
        0xE9,
        ...' uno \u0080 due.</p><p>resta</p></body></html>'.codeUnits.map(
          (c) => c == 0x80 ? 0x80 : c,
        ),
      ];
      final book = chapterOf('', bytes: bytes);
      expect(book.lock, isNull);
      expect(book.markdown, 'café uno € due.\n\nresta');
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('uno', '日本 «'),
      );
      expect(result.bytes[bytes.indexOf(0xE9)], 0xE9);
      expect(result.bytes, contains(0x80));
      final latin = latin1.decode(result.bytes);
      expect(latin, contains('&#26085;&#26412;'));
      expect(chapterOf('', bytes: result.bytes).markdown, contains('日本'));
    });

    test('a quote typed in a Latin-1 book is no control character', () {
      const source =
          '<?xml version="1.0" encoding="iso-8859-1"?><html><body>'
          '<p>uno \u0093due\u0094</p><p>caf\u00E9</p></body></html>';
      final bytes = source.codeUnits;
      final book = chapterOf('', bytes: bytes);
      expect(book.markdown, 'uno “due”\n\ncafé');
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('café', 'l’é “x” €'),
      );
      // The bytes the file has stay, and are written again; those it does not
      // have are references: ISO-8859-1 has no such characters.
      expect(result.bytes.where((b) => b >= 0x80 && b <= 0x9F), [
        0x93,
        0x94,
        0x93,
        0x94,
      ]);
      expect(
        latin1.decode(result.bytes),
        contains('l&#8217;\u00E9 \u0093x\u0094 &#8364;'),
      );
    });
  });

  group('line endings and spaces', () {
    final book = chapterOf(
      page(
        '<p>Uno&nbsp;due tre&#8201;quattro soft&#173;hyphen.</p>\r\n'
        '<p>Altro.</p>\r\n'
        '<p>Ancora.</p>\r\n',
      ),
    );

    test(
      'the special spaces and the soft hyphen of a block that is changed stay',
      () {
        final result = writeChecked(
          book,
          book.markdown.replaceFirst('Uno', 'Primo'),
        );
        expect(
          result.xhtml,
          contains('Primo&nbsp;due tre&#8201;quattro soft&#173;hyphen.'),
        );
      },
    );

    test('a new block is written with the line ending the chapter has', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Altro.', 'Altro.\n\nNuovo.'),
      );
      expect(
        result.xhtml,
        contains('<p>Altro.</p>\r\n<p>Nuovo.</p>\r\n<p>Ancora.</p>'),
      );
    });

    test('a block taken out takes its line, the line ending with it', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Altro.\n\n', ''),
      );
      expect(result.xhtml, contains('</p>\r\n<p>Ancora.</p>'));
      expect(result.xhtml, isNot(contains('\r\n\r\n')));
    });
  });

  group('what a paragraph may hold', () {
    test('a CDATA section is what the reader leaves out, and stays', () {
      final book = chapterOf(page('<p>uno <![CDATA[a < b & c]]> due</p>'));
      expect(book.markdown, 'uno due');
      final words = writeChecked(book, 'uno tre');
      expect(words.xhtml, contains('<![CDATA[a < b & c]]>'));
      final bold = writeChecked(book, 'uno **due**');
      expect(bold.xhtml, contains('<![CDATA[a < b & c]]>'));
      expect(bold.xhtml, contains('<strong>due</strong>'));
    });

    test('a comment in a paragraph stays when only words change', () {
      final book = chapterOf(page('<p>uno <!-- nota --> due tre</p>'));
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('due', 'DUE'),
      );
      expect(result.xhtml, contains('<!-- nota -->'));
      final bold = writeChecked(
        book,
        book.markdown.replaceFirst('due', '**due**'),
      );
      expect(bold.xhtml, contains('<!-- nota -->'));
    });

    test('entities of the book stay and a new one is written escaped', () {
      final book = chapterOf(page('<p>Il&#8217;uno &amp; l&eacute;due</p>'));
      final result = writeChecked(book, '${book.markdown} <&>');
      expect(
        result.xhtml,
        contains('Il&#8217;uno &amp; l&eacute;due &lt;&amp;&gt;'),
      );
    });

    test('a hard break typed and one taken out', () {
      final book = chapterOf(page('<p>uno<br/>due</p><p>tre quattro</p>'));
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('uno\\\ndue', 'uno due')
            .replaceFirst('tre quattro', 'tre\\\nquattro'),
      );
      expect(result.xhtml, contains('<p>uno due</p>'));
      expect(result.xhtml, contains('<p>tre<br/>quattro</p>'));
    });

    test('a picture in a paragraph stays and its words change around it', () {
      final book = chapterOf(
        page('<p>Guarda <img src="a.png" alt="nave" class="full"/> qui.</p>'),
      );
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Guarda', 'Vedi'),
      );
      expect(
        result.xhtml,
        contains('Vedi <img src="a.png" alt="nave" class="full"/> qui.'),
      );
      final alt = writeChecked(
        book,
        book.markdown.replaceFirst('![nave]', '![barca]'),
      );
      expect(
        alt.xhtml,
        contains('<img src="a.png" alt="barca" class="full"/>'),
      );
    });

    test('text of a div, a run between blocks and break paragraphs', () {
      final book = chapterOf(
        page(
          '<div class="c1">uno <i>due</i></div>\n'
          'una corsa di testo\n'
          '<div class="c2">tre<br/><br/>quattro</div>\n'
          '<p>fine</p>',
        ),
      );
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('uno *due*', 'uno *due* e mezzo')
            .replaceFirst('una corsa di testo', 'una corsa di **testo**'),
      );
      expect(
        result.xhtml,
        contains('<div class="c1">uno <i>due</i> e mezzo</div>'),
      );
      expect(result.xhtml, contains('una corsa di <strong>testo</strong>'));
      expect(
        result.xhtml,
        contains('<div class="c2">tre<br/><br/>quattro</div>'),
      );
    });

    test('a new paragraph beside a div paragraph is a div like it', () {
      final book = chapterOf(
        page('<div class="c1">uno</div>\n<div class="c1">due</div>'),
      );
      final result = writeChecked(book, '${book.markdown}\n\ntre');
      expect(result.xhtml, contains('<div class="c1">tre</div>'));
    });
  });

  group('the failure names the block', () {
    final book = chapterOf(page('<p>uno</p><p>due</p>'));

    test('the line, its words and why', () {
      try {
        writeBackChapter(book, '${book.markdown}\n\n> [!tip] Titolo\n> corpo');
        fail('it wrote');
      } on ChapterWriteFailure catch (e) {
        expect(e.reason, ChapterFailureReason.notStorable);
        expect(e.lock?.reason, ChapterLockReason.callout);
        expect(e.line, 4);
        expect(e.excerpt, '> [!tip] Titolo');
        expect(e.detail, contains('callout'));
      }
    });

    test('a read-only chapter refuses', () {
      final broken = chapterOf(page('<p>uno<br></p>'));
      expect(
        () => writeBackChapter(broken, 'altro'),
        throwsA(
          isA<ChapterWriteFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterFailureReason.readOnly,
          ),
        ),
      );
    });

    test('an edit that cannot read back is not returned', () {
      final tricky = chapterOf(page('<p>uno</p>'));
      expect(
        () => writeBackChapter(tricky, 'uno ![x](<missing.png>)'),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });
  });

  test('the first block of the chapter, source and text, together', () {
    final book = EpubChapterSource.read(
      fileName: 'c.xhtml',
      bytes: Uint8List.fromList(utf8.encode(page('<p>uno</p>'))),
      pictureInBook: (_) => false,
    );
    expect(book.blocks, hasLength(1));
  });

  group('shapes of books', () {
    test('a note ref in a sup, a linked picture, a table with a body', () {
      final book = chapterOf(
        page(
          '<p>a<sup><a href="#n" epub:type="noteref">1</a></sup> b '
          '<a href="x.xhtml"><img src="a.png" alt="n"/></a> testo</p>'
          '<aside id="n" epub:type="footnote"><p>uno</p></aside>'
          '<table><thead><tr><th>a</th></tr></thead>'
          '<tbody><tr><td>b</td></tr></tbody></table>',
        ),
      );
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('testo', 'testo due')
            .replaceFirst('| b |', '| c |'),
      );
      expect(
        result.xhtml,
        contains('<sup><a href="#n" epub:type="noteref">1</a></sup>'),
      );
      expect(result.xhtml, contains('<td>c</td>'));
    });

    test(
      'a rewrite of an item of several paragraphs is refused, words are not',
      () {
        final book = chapterOf(
          page('<ul><li><p>uno due</p><p>tre</p></li></ul>'),
        );
        expect(
          () => writeBackChapter(
            book,
            book.markdown.replaceFirst('tre', '**tre**'),
          ),
          throwsA(isA<ChapterWriteFailure>()),
        );
        final words = writeChecked(
          book,
          book.markdown.replaceFirst('tre', 'tre quattro'),
        );
        expect(words.xhtml, contains('<p>tre quattro</p>'));
      },
    );

    test('a paragraph moved is written where it goes', () {
      final book = chapterOf(
        page('<p>Alfa uno.</p><p>Beta due.</p><p>Gamma tre.</p>'),
      );
      final result = writeChecked(book, 'Beta due.\n\nAlfa uno.\n\nGamma tre.');
      expect(
        result.xhtml.indexOf('Beta'),
        lessThan(result.xhtml.indexOf('Alfa')),
      );
    });

    test('a rule and a code block are added', () {
      final book = chapterOf(page('<p>a</p><p>b</p>'));
      final result = writeChecked(
        book,
        'a\n\n---\n\nb\n\n```dart\nvoid f() { x < 1; }\n```',
      );
      expect(result.xhtml, contains('<hr/>'));
      expect(
        result.xhtml,
        contains('<pre><code class="language-dart">void f() { x &lt; 1; }'),
      );
    });

    test('a task box cannot be added to an item', () {
      final book = chapterOf(page('<ul><li>uno</li></ul>'));
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('- uno', '- [ ] uno'),
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });

    test('a duplicate id and an empty paragraph are no trouble', () {
      final book = chapterOf(page('<p id="x">a b</p><p></p><p id="x">c d</p>'));
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('c d', 'c e'),
      );
      expect(result.xhtml, contains('<p></p>'));
    });
  });

  group('blocks of another kind are not the same block', () {
    test('a paragraph that goes and a table that comes', () {
      final book = chapterOf(
        page('<p>uno due tre</p><p>onda la luce</p><p>fine</p>'),
      );
      final result = writeChecked(
        book,
        'uno due tre\n\n| onda | luce |\n| --- | --- |\n| a | b |\n\nfine',
      );
      expect(result.xhtml, contains('<table>'));
      expect(result.xhtml, isNot(contains('<p></p>')));
    });

    test('text that was no element made a heading is a heading added', () {
      final book = chapterOf(page('<div>uno</div>testo libero<div>due</div>'));
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('testo libero', '## testo libero'),
      );
      expect(result.xhtml, contains('<h2>testo libero</h2>'));
    });
  });

  group('what is refused on its own account', () {
    test('a heading with a break made a paragraph, the break a space', () {
      final book = chapterOf(
        page('<h2 class="t" id="h"><span>I</span><br/>Il mare</h2><p>x</p>'),
      );
      expect(book.markdown, startsWith('## I Il mare'));
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('## I Il mare', 'I Il mare'),
      );
      expect(
        result.xhtml,
        contains('<p class="t" id="h"><span>I</span> Il mare</p>'),
      );
      final back = writeChecked(chapterOf(result.xhtml), '## I Il mare\n\nx');
      expect(
        back.xhtml,
        contains('<h2 class="t" id="h"><span>I</span> Il mare</h2>'),
      );
    });

    test('a note taken out while it is cited', () {
      final book = chapterOf(
        page(
          '<p>Testo<a href="#n" epub:type="noteref">1</a></p>'
          '<aside id="n" epub:type="footnote"><p>Nota.</p></aside>',
        ),
      );
      expect(
        () => writeBackChapter(book, 'Testo[^1]'),
        throwsA(
          isA<ChapterWriteFailure>()
              .having(
                (e) => e.reason,
                'reason',
                ChapterFailureReason.noteStillCited,
              )
              .having((e) => e.line, 'line', 0),
        ),
      );
    });

    test('a reference no note answers', () {
      final book = chapterOf(page('<p>uno</p><p>due</p>'));
      expect(
        () => writeBackChapter(book, 'uno[^7]\n\ndue'),
        throwsA(
          isA<ChapterWriteFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterFailureReason.danglingNote,
          ),
        ),
      );
      // Escaped, or in code, it is the characters it says.
      final ok = writeChecked(book, 'uno \\[^7] `[^8]`\n\ndue');
      expect(ok.xhtml, contains('[^7]'));
    });

    test('a chapter left with no text', () {
      final book = chapterOf(page('<h2 id="a">uno</h2><p id="b">due</p>'));
      for (final empty in ['', '  \n\n', '---']) {
        expect(
          () => writeBackChapter(book, empty),
          throwsA(
            isA<ChapterWriteFailure>().having(
              (e) => e.reason,
              'reason',
              ChapterFailureReason.emptyChapter,
            ),
          ),
          reason: '[$empty]',
        );
      }
    });
  });
}
