// Paragraphs joined and split keep the inside of their own source (#1534):
// the tags, the classes, the entities and the anchors of what the user did
// not retype.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_edit.dart';

void main() {
  final book = chapterOf(
    page(
      '<p class="indent" id="a">Era una notte buia e <i class="c3">tempestosa</i>, e il vento<a id="pg"/> soffiava.</p>\n'
      '<p class="indent" id="b">Disse: &#171;Non c&#8217;&egrave; pi&ugrave; <span class="smcap">nesuno</span> qui&nbsp;&#187;, e tac&#x00EC;.</p>\n'
      '<p class="first" id="c">Poi <b>tutto</b> tacque.</p>\n'
      '<p class="indent">Fine del capitolo.</p>\n',
    ),
  );

  group('a join', () {
    test('takes the inside of both along, ids and anchors included', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('soffiava.\n\nDisse', 'soffiava. Disse'),
      );
      expect(
        result.xhtml,
        contains(
          'il vento<a id="pg"/> soffiava.<a id="b"/> Disse: &#171;Non c&#8217;&egrave; '
          'pi&ugrave; <span class="smcap">nesuno</span> qui&nbsp;&#187;, e '
          'tac&#x00EC;.</p>',
        ),
      );
      expect(result.changes.map((c) => c.kind).toSet(), {
        ChapterChangeKind.changed,
        ChapterChangeKind.removed,
      });
    });

    test('with words changed in both halves', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('soffiava.\n\nDisse', 'soffiava forte. Disse')
            .replaceFirst('nesuno', 'nessuno'),
      );
      expect(result.xhtml, contains('forte. Disse: &#171;'));
      expect(result.xhtml, contains('<span class="smcap">nessuno</span>'));
      expect(result.xhtml, contains('qui&nbsp;&#187;'));
    });

    test('of three paragraphs', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('soffiava.\n\nDisse', 'soffiava. Disse')
            .replaceFirst('tacì.\n\nPoi', 'tacì. Poi'),
      );
      expect(result.xhtml, contains('<span class="smcap">nesuno</span>'));
      expect(result.xhtml, contains('Poi <b>tutto</b> tacque.</p>'));
      expect('<p '.allMatches(result.xhtml), hasLength(2));
    });

    test('with its formatting changed too', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('soffiava.\n\nDisse', '**soffiava.** Disse')
            .replaceFirst('Disse', 'Disse'),
      );
      expect(result.xhtml, contains('<strong>soffiava.</strong>'));
      expect(result.xhtml, contains('<span class="smcap">nesuno</span>'));
    });

    test('of two items and of two paragraphs of a quote', () {
      final lists = chapterOf(
        page(
          '<ul><li id="x">uno <i class="k">due</i></li><li>tre &egrave; quattro</li><li>cinque</li></ul>'
          '<blockquote><p>citato <span class="s">uno</span></p><p>citato due</p></blockquote>',
        ),
      );
      final items = writeChecked(
        lists,
        lists.markdown.replaceFirst('*due*\n\n- tre', '*due* tre'),
      );
      expect(
        items.xhtml,
        contains(
          '<li id="x">uno <i class="k">due</i> tre &egrave; quattro</li>',
        ),
      );
      final quote = writeChecked(
        lists,
        lists.markdown.replaceFirst('uno\n>\n> citato due', 'uno citato due'),
      );
      expect(
        quote.xhtml,
        contains('<p>citato <span class="s">uno</span> citato due</p>'),
      );
    });
  });

  group('a split', () {
    test('cuts the inside of the one paragraph in two', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Disse: «Non c’è più nesuno',
          'Disse: «Non c’è\n\npiù nesuno',
        ),
      );
      expect(
        result.xhtml,
        contains(
          '<p class="indent" id="b">Disse: &#171;Non c&#8217;&egrave;</p>\n'
          '<p class="indent">pi&ugrave; <span class="smcap">nesuno</span>',
        ),
      );
    });

    test('inside an element closes it and opens it again', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('*tempestosa*', '*tempe*\n\n*stosa*'),
      );
      expect(
        result.xhtml,
        contains(
          '<i class="c3">tempe</i></p>\n<p class="indent"><i class="c3">stosa</i>',
        ),
      );
    });

    test('into three, with a word changed', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Poi **tutto** tacque.',
          'Poi\n\n**tutto**\n\ntacquero.',
        ),
      );
      expect(result.xhtml, contains('<p class="first" id="c">Poi</p>'));
      expect(result.xhtml, contains('<b>tutto</b></p>'));
      expect(result.xhtml, contains('tacquero.</p>'));
    });

    test('with its formatting changed too', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Poi **tutto** tacque.',
          '**Poi**\n\n**tutto** tacque.',
        ),
      );
      expect(result.xhtml, contains('<b>Poi</b>'));
      expect(result.xhtml, contains('<b>tutto</b> tacque.'));
    });
  });

  group('what stands between', () {
    test('a page anchor between joined paragraphs stays', () {
      final pages = chapterOf(
        page(
          '<p>Prima <span class="s">parte</span>.</p>\n<a id="p9"/>\n'
          '<p id="q">Seconda &egrave; <i class="k">qui</i>.</p>\n<p>Altro.</p>\n',
        ),
      );
      final result = writeChecked(
        pages,
        pages.markdown.replaceFirst('.\n\nSeconda', '. Seconda'),
      );
      expect(
        result.xhtml,
        contains(
          '<span class="s">parte</span>.<a id="p9"/><a id="q"/> Seconda &egrave; <i class="k">qui</i>.</p>',
        ),
      );
    });

    test('an item split in two keeps its inside', () {
      final lists = chapterOf(
        page(
          '<ul><li id="x">uno <i class="k">due</i> tre quattro</li><li>fine</li></ul>',
        ),
      );
      final result = writeChecked(
        lists,
        lists.markdown.replaceFirst(
          '*due* tre quattro',
          '*due*\n\n- tre quattro',
        ),
      );
      expect(
        result.xhtml,
        contains('<li id="x">uno <i class="k">due</i></li>'),
      );
      expect(result.xhtml, contains('<li>tre quattro</li>'));
    });
  });

  group('what a group leaves alone', () {
    test('a break where two paragraphs would run into one stays as it was', () {
      final breaks = chapterOf(
        page('<p>uno due tre</p><p><br/>quattro cinque sei</p><p>sette</p>'),
      );
      final result = writeChecked(
        breaks,
        breaks.markdown.replaceFirst('tre\n\n', 'tre '),
      );
      expect(result.xhtml, contains('quattro cinque sei'));
    });

    test('a caption of a figure cannot be cut in two', () {
      final figures = chapterOf(
        page(
          '<figure><img src="a.png" alt="x"/>'
          '<figcaption>una didascalia lunga</figcaption></figure>',
        ),
      );
      expect(
        () => writeBackChapter(
          figures,
          figures.markdown.replaceFirst('una', 'una\n\ndidascalia'),
        ),
        throwsA(
          isA<ChapterWriteFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterFailureReason.noPlace,
          ),
        ),
      );
    });
  });
}
