// A block that moves keeps its XHTML, and a block the editor adds is dressed
// as the chapter's own paragraphs are (#1534).
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';

import '../fakes/epub_chapter_edit.dart';

void main() {
  group('a block that moves', () {
    final book = chapterOf(
      page(
        '<p class="first" id="f"><span class="drop">E</span>ra una notte '
        'tempestosa &egrave; <i class="calibre3">buia</i>.</p>\n'
        '<div class="calibre1">Altro testo qui, che resta.</div>\n'
        '<p class="indent">Un terzo paragrafo.</p>\n',
      ),
    );

    test('two paragraphs swapped keep their own element', () {
      final result = writeChecked(
        book,
        'Altro testo qui, che resta.\n\n'
        'Era una notte tempestosa è *buia*.\n\n'
        'Un terzo paragrafo.',
      );
      expect(
        result.xhtml,
        contains(
          '<div class="calibre1">Altro testo qui, che resta.</div>\n'
          '<p class="first" id="f"><span class="drop">E</span>ra una notte '
          'tempestosa &egrave; <i class="calibre3">buia</i>.</p>',
        ),
      );
      expect(result.changes.single.kind, ChapterChangeKind.moved);
      expect('<a id="f"/>'.allMatches(result.xhtml), isEmpty);
    });

    test('a block moved and edited is patched from its own source', () {
      final result = writeChecked(
        book,
        'Altro testo qui, che resta.\n\nUn terzo paragrafo.\n\n'
        'Era una notte tempestosa è *buissima*.',
      );
      expect(
        result.xhtml,
        contains(
          '<p class="first" id="f"><span class="drop">E</span>ra una notte '
          'tempestosa &egrave; <i class="calibre3">buissima</i>.</p>',
        ),
      );
      expect(
        result.changes.map((c) => c.kind),
        contains(ChapterChangeKind.moved),
      );
    });

    test('a move can be undone on its own', () {
      const edited =
          'Altro testo qui, che resta.\n\n'
          'Era una notte tempestosa è *buia*.\n\n'
          'Un terzo paragrafo.';
      final result = writeChecked(book, edited);
      final back = revertChange(edited, result.changes.single);
      expect(back, book.markdown);
    });

    test('a paragraph into a quote keeps its element and its link', () {
      final chapter = chapterOf(
        page(
          '<p class="y" id="z">uno <a class="x" href="h.xhtml">link</a> e</p>\n'
          '<p>due paragrafo qui</p>\n',
        ),
      );
      final result = writeChecked(
        chapter,
        '> uno [link](<h.xhtml>) e\n\ndue paragrafo qui',
      );
      expect(
        result.xhtml,
        contains(
          '<blockquote>\n<p class="y" id="z">uno <a class="x" '
          'href="h.xhtml">link</a> e</p>\n</blockquote>',
        ),
      );
      expect(result.xhtml, isNot(contains('<a id="z"/>')));
    });

    test('a paragraph out of a quote keeps its element', () {
      final chapter = chapterOf(
        page(
          '<blockquote><p class="y">uno <a class="x" href="h">link</a></p>'
          '<p>due paragrafo qui</p></blockquote>\n<p>fine</p>',
        ),
      );
      final result = writeChecked(
        chapter,
        '> due paragrafo qui\n\nuno [link](<h>)\n\nfine',
      );
      expect(
        result.xhtml,
        contains('<p class="y">uno <a class="x" href="h">link</a></p>'),
      );
      expect(
        result.xhtml.indexOf('</blockquote>'),
        lessThan(result.xhtml.indexOf('uno')),
      );
    });

    test('an item out of its list is a paragraph with its own inside', () {
      final chapter = chapterOf(
        page(
          '<ul><li id="a">uno <i class="k">due</i></li><li>tre</li></ul>\n'
          '<p class="indent">x</p><p class="indent">y</p>\n',
        ),
      );
      final result = writeChecked(chapter, '- tre\n\nx\n\nuno *due*\n\ny');
      expect(
        result.xhtml,
        contains('<p id="a" class="indent">uno <i class="k">due</i></p>'),
      );
      expect(result.xhtml, isNot(contains('<a id="a"/>')));
    });

    test('a read-only block is moved, not changed', () {
      final chapter = chapterOf(
        page(
          '<p>uno due tre</p><pre>codice   qui</pre><p>quattro cinque sei</p>',
        ),
      );
      final moved = writeChecked(
        chapter,
        'uno due tre\n\nquattro cinque sei\n\n```\ncodice   qui\n```',
      );
      expect(moved.xhtml, contains('<pre>codice   qui</pre>'));
    });
  });

  group('the dress of a block added', () {
    final book = chapterOf(
      page(
        '<p class="first">Primo paragrafo del capitolo.</p>\n'
        '<p class="indent">Secondo paragrafo del capitolo.</p>\n'
        '<div class="poem">Versi di una poesia.</div>\n'
        '<p class="indent">Terzo paragrafo del capitolo.</p>\n'
        '<p class="indent">Quarto paragrafo del capitolo.</p>\n'
        '<ul><li id="u">uno</li><li><p>due</p></li></ul>\n',
      ),
    );

    test('the blocks around it agree: theirs', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Terzo paragrafo del capitolo.\n\n',
          'Terzo paragrafo del capitolo.\n\nNuovo paragrafo tra due.\n\n',
        ),
      );
      expect(
        result.xhtml,
        contains('<p class="indent">Nuovo paragrafo tra due.</p>'),
      );
    });

    test('they differ: the one the chapter mostly has, not the singular', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Versi di una poesia.\n\n',
          'Versi di una poesia.\n\nNuovo dopo i versi.\n\n',
        ),
      );
      expect(
        result.xhtml,
        contains('<p class="indent">Nuovo dopo i versi.</p>'),
      );
      expect(result.xhtml, isNot(contains('class="poem">Nuovo')));
    });

    test('never a first paragraph', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Primo paragrafo del capitolo.\n\n',
          'Primo paragrafo del capitolo.\n\nSubito dopo il primo.\n\n',
        ),
      );
      expect(
        result.xhtml,
        contains('<p class="indent">Subito dopo il primo.</p>'),
      );
    });

    test("split from a block, that block's", () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Versi di una poesia.',
          'Versi di\n\nuna poesia.',
        ),
      );
      expect(result.xhtml, contains('<div class="poem">una poesia.</div>'));
    });

    test('an item is dressed as the one it goes after', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('- uno\n\n', '- uno\n\n- uno bis\n\n'),
      );
      expect(result.xhtml, contains('<li id="u">uno</li><li>uno bis</li>'));
    });
  });

  test('a paragraph added by a definition list is no term', () {
    final book = chapterOf(
      page(
        '<p class="indent">Prima del glossario.</p>\n'
        '<dl><dt>Termine</dt><dd>Significato del termine.</dd></dl>\n'
        '<p class="indent">Dopo il glossario.</p>\n',
      ),
    );
    final result = writeChecked(
      book,
      book.markdown.replaceFirst(
        '**Termine**',
        'Nuovo paragrafo.\n\n**Termine**',
      ),
    );
    expect(result.xhtml, isNot(contains('<dt>Nuovo')));
    expect(result.xhtml, contains('<p class="indent">Nuovo paragrafo.</p>'));
  });
}
