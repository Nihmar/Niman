// An edited chapter back into its XHTML, block by block (#1534): what the
// user did not touch stays byte for byte, and what they did is written
// where it was.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_edit.dart';

void main() {
  group('words', () {
    final book = chapterOf(
      page(
        '<h2 class="title" id="c1"><span class="num">I</span><br/>Il   mare</h2>\r\n'
        '<p class="first"><span class="drop">E</span>ra una notte buia e <i class="calibre3">tempestosa</i>, e\r\n'
        '   il vento<a id="page_12"/> soffiava piano.</p>\r\n'
        '<p class="indent">Disse: &#171;Non c&#8217;&egrave; pi&ugrave; <span class="smcap">nesuno</span> qui&nbsp;&#187;, e tac&#x00EC;.</p>\r\n'
        '<p class="indent">Perch&eacute; il capitano <b>rideva</b> del pericolo che <i>correvano</i> tutti.</p>\r\n',
      ),
    );

    test('an unchanged text is the same bytes', () {
      final result = writeChecked(book, book.markdown);
      expect(result.bytes, book.bytes);
      expect(result.changes, isEmpty);
    });

    test('a word is patched between its tags', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('nesuno', 'nessuno'),
      );
      expect(difference(book, result), '[] -> [s]');
      expect(result.changes.single.kind, ChapterChangeKind.changed);
      final change = result.changes.single;
      final kept = change.keptText;
      expect(kept.first.oldStart, 0);
      expect(kept.fold<int>(0, (n, r) => n + r.length), change.oldText.length);
    });

    test('a word inside an element keeps the element and its entities', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('pericolo', 'rischio'),
      );
      expect(result.xhtml, contains('del rischio che <i>correvano</i>'));
      expect(result.xhtml, contains('Perch&eacute; il capitano <b>rideva</b>'));
    });

    test('the span of a drop cap, a page anchor and a line break stay', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('piano', 'forte'),
      );
      expect(result.xhtml, contains('<span class="drop">E</span>ra'));
      expect(
        result.xhtml,
        contains('e\r\n   il vento<a id="page_12"/> soffiava forte.'),
      );
    });

    test('an untouched no-break space stays in a block that is changed', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('tac', 'taci'),
      );
      expect(result.xhtml, contains('qui&nbsp;&#187;'));
    });

    test('words typed the same way the Markdown reads are no change', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('*tempestosa*', '_tempestosa_'),
      );
      expect(result.bytes, book.bytes);
    });

    test('a heading keeps its break', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Il mare', 'Il grande mare'),
      );
      expect(result.xhtml, contains('<br/>Il   '));
      expect(result.xhtml, contains('<span class="num">I</span>'));
    });
  });

  group('two inlines side by side', () {
    void replaced(String before, String from, String to, String after) {
      final book = chapterOf(page('$before<p>End.</p>'));
      expect(book.markdown, contains(from));
      final result = writeChecked(book, book.markdown.replaceFirst(from, to));
      expect(result.xhtml, contains('$after<p>End.</p>'));
    }

    test('a word that shares letters with the old one stays in its own', () {
      const book = '<p>il <em>piano </em><em>onda</em> era</p>';
      replaced(
        book,
        'onda',
        'mare',
        '<p>il <em>piano </em><em>mare</em> era</p>',
      );
      replaced(
        book,
        'piano',
        'pieno',
        '<p>il <em>pieno </em><em>onda</em> era</p>',
      );
      replaced(
        '<p><i class="a"> la nave </i><i class="b">donna</i></p>',
        'donna',
        'luna',
        '<p><i class="a"> la nave </i><i class="b">luna</i></p>',
      );
    });

    test('a word before a break stays before an inline with no words', () {
      replaced(
        '<p>mare<em> </em><br/>onda</p>',
        'mare',
        'x',
        '<p>x<em></em><br/>onda</p>',
      );
    });

    test('a word written in two of them is one word to edit', () {
      replaced(
        '<p>a <b>Wo</b><b>rd</b> b</p>',
        '**Word**',
        '**Ward**',
        '<p>a <b>Wa</b><b>rd</b> b</p>',
      );
      replaced(
        '<p>a <em>pia</em><span><em>no</em></span> b</p>',
        ' b',
        ' c',
        '<p>a <em>pia</em><span><em>no</em></span> c</p>',
      );
    });

    test('an emphasis in an emphasis, and one that ends with a break', () {
      replaced(
        '<p><em>il <i>mare</i> era</em> blu</p>',
        'blu',
        'nero',
        '<p><em>il <i>mare</i> era</em> nero</p>',
      );
      replaced(
        '<p><i>una riga<br/>due righe<br/></i>fine</p>',
        'fine',
        'basta',
        '<p><i>una riga<br/>due righe<br/></i>basta</p>',
      );
    });

    test('a line after a break that opens as a list does', () {
      replaced(
        '<p>disse:<br/>- vieni<br/>1. mare</p>',
        'vieni',
        'vai',
        '<p>disse:<br/>- vai<br/>1. mare</p>',
      );
    });
  });

  group('formatting', () {
    final book = chapterOf(
      page(
        '<p class="indent" id="p1">Il <i class="calibre3">capitano</i> rideva <span class="smcap">molto</span> del <a id="mark"/>pericolo.</p>\n'
        '<p>Un altro paragrafo con <b>parole</b> e <i>corsivo</i>.</p>\n',
      ),
    );

    test('a bold added keeps the element, its attributes and its anchors', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('rideva', '**rideva**'),
      );
      expect(result.xhtml, contains('<p class="indent" id="p1">'));
      expect(result.xhtml, contains('<i class="calibre3">capitano</i>'));
      expect(result.xhtml, contains('<strong>rideva</strong>'));
      expect(result.xhtml, contains('<span class="smcap">molto</span>'));
      expect(result.xhtml, contains('<a id="mark"/>'));
      expect(result.changes.single.kind, ChapterChangeKind.reformatted);
    });

    test(
      'an italic of the book is not made another tag by a bold elsewhere',
      () {
        final result = writeChecked(
          book,
          book.markdown.replaceFirst('pericolo', '**pericolo**'),
        );
        expect(result.xhtml, contains('<i class="calibre3">capitano</i>'));
        expect(result.xhtml, isNot(contains('<em>capitano</em>')));
      },
    );

    test('a bold taken off leaves the words', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('**parole**', 'parole'),
      );
      expect(result.xhtml, contains('con parole e <i>corsivo</i>'));
    });

    test('an italic extended over more words reuses the tag', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('*capitano* rideva', '*capitano rideva*'),
      );
      expect(result.xhtml, contains('<i class="calibre3">capitano rideva</i>'));
    });

    test('code, strike, highlight, super and subscript are written', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Un altro paragrafo',
          'Un `altro` ~~paragrafo~~ ==con== x<sup>2</sup> y<sub>i</sub>',
        ),
      );
      expect(result.xhtml, contains('<code>altro</code>'));
      expect(result.xhtml, contains('<del>paragrafo</del>'));
      expect(result.xhtml, contains('<mark>con</mark>'));
      expect(result.xhtml, contains('x<sup>2</sup>'));
      expect(result.xhtml, contains('y<sub>i</sub>'));
    });

    test('what the XHTML has no way to say is the characters typed', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Un altro paragrafo',
          r'Un #tag e [[pagina]] e $5 e <u>sotto</u>',
        ),
      );
      expect(
        result.xhtml,
        contains(r'Un #tag e [[pagina]] e $5 e &lt;u&gt;sotto&lt;/u&gt; con'),
      );
    });
  });

  group('blocks added and removed', () {
    final book = chapterOf(
      page(
        '<h2 class="t">Titolo</h2>\n'
        '<p class="first" id="a">Primo paragrafo.</p>\n'
        '<p class="indent" id="b">Secondo <i>paragrafo</i>.</p>\n'
        '<p class="indent" id="c">Terzo paragrafo.</p>\n',
      ),
    );

    test('a new paragraph is a paragraph like the nearest, with no id', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Secondo *paragrafo*.',
          'Secondo *paragrafo*.\n\nNuovo & <bello>.',
        ),
      );
      expect(
        result.xhtml,
        contains(
          '</p>\n<p class="indent">Nuovo &amp; &lt;bello&gt;.</p>\n<p class="indent" id="c">',
        ),
      );
      expect(result.changes.single.kind, ChapterChangeKind.added);
    });

    test('a paragraph added by the first is not a first paragraph', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Primo paragrafo.',
          'Primo paragrafo.\n\nSubito dopo.',
        ),
      );
      expect(result.xhtml, isNot(contains('<p class="first">Subito')));
      expect(result.xhtml, contains('<p class="indent">Subito dopo.</p>'));
    });

    test('a paragraph added at the start and at the end', () {
      final result = writeChecked(
        book,
        'Prima di tutto.\n\n${book.markdown}\n\nDopo tutto.',
      );
      expect(result.changes.map((c) => c.kind), [
        ChapterChangeKind.added,
        ChapterChangeKind.added,
      ]);
      expect(
        result.xhtml.indexOf('Prima di tutto'),
        lessThan(result.xhtml.indexOf('Titolo')),
      );
      expect(
        result.xhtml.indexOf('Dopo tutto'),
        greaterThan(result.xhtml.indexOf('Terzo')),
      );
    });

    test('a paragraph split is one changed and one added', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Secondo *paragrafo*.',
          'Secondo\n\n*paragrafo*.',
        ),
      );
      expect(result.changes.map((c) => c.kind), [
        ChapterChangeKind.changed,
        ChapterChangeKind.added,
      ]);
    });

    test('two paragraphs joined are one changed and one removed', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Secondo *paragrafo*.\n\nTerzo paragrafo.',
          'Secondo *paragrafo*. Terzo paragrafo.',
        ),
        movedIds: {'c'},
      );
      expect(result.changes.map((c) => c.kind).toSet(), {
        ChapterChangeKind.changed,
        ChapterChangeKind.removed,
      });
    });

    test('a paragraph removed takes its id to the next one', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Primo paragrafo.\n\n', ''),
        movedIds: {'a'},
      );
      expect(result.xhtml, isNot(contains('Primo paragrafo')));
      expect(
        result.xhtml,
        contains('<p class="indent" id="b"><a id="a"/>Secondo'),
      );
    });

    test('the last paragraph removed takes its id to the one before', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('\n\nTerzo paragrafo.', ''),
        movedIds: {'c'},
      );
      expect(result.xhtml, isNot(contains('Terzo paragrafo')));
      expect(result.xhtml, contains('<a id="c"/>'));
    });

    test('everything removed leaves the ids as anchors', () {
      final result = writeChecked(book, 'Solo questo.');
      expect(result.xhtml, contains('id="a"'));
      expect(result.xhtml, contains('id="c"'));
      expect(result.xhtml, contains('Solo questo.'));
    });

    test('a paragraph made a heading is renamed, not rewritten', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Terzo paragrafo.', '### Terzo paragrafo.'),
      );
      expect(
        result.xhtml,
        contains('<h3 class="indent" id="c">Terzo paragrafo.</h3>'),
      );
    });
  });

  group('read-only and unsupported', () {
    final book = chapterOf(
      page(
        '<p>Un paragrafo.</p>\n'
        '<pre>codice   qui</pre>\n'
        '<table><tr><td colspan="2">A</td></tr><tr><td>b</td><td>c</td></tr></table>\n'
        '<p>Fine.</p>\n',
      ),
    );

    test('blocks the chapter cannot edit say why', () {
      expect(book.blocks.map((b) => b.editable), [true, false, false, true]);
      expect(book.blocks[2].lock?.reason, ChapterLockReason.mergedCells);
    });

    test('editing a read-only block is refused', () {
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('codice', 'altro'),
        ),
        throwsA(
          isA<ChapterWriteFailure>()
              .having((e) => e.reason, 'reason', ChapterFailureReason.readOnly)
              .having((e) => e.line, 'line', 2),
        ),
      );
    });

    test('taking a read-only block out is refused', () {
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst(RegExp(r'```[\s\S]*?```\n\n'), ''),
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });

    test('what a chapter cannot say is refused with the block', () {
      for (final bad in [
        '${book.markdown}\n\n> [!note] Titolo\n> corpo',
        '${book.markdown}\n\n<div>html</div>',
        '---\na: b\n---\n\n${book.markdown}',
        '${book.markdown}\n\n\$\$\nx\n\$\$',
        '${book.markdown}\n\n[x]: http://x.org',
      ]) {
        expect(
          () => writeBackChapter(book, bad),
          throwsA(
            isA<ChapterWriteFailure>().having(
              (e) => e.reason,
              'reason',
              ChapterFailureReason.notStorable,
            ),
          ),
          reason: bad,
        );
      }
    });
  });
}
