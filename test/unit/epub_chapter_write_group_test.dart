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

  group('white space at the joint', () {
    String joined(String xhtml, {String? words, String? to}) {
      final chapter = chapterOf(page(xhtml));
      final parts = chapter.markdown.split('\n\n');
      final text = ['${parts[0]} ${parts[1]}', ...parts.skip(2)].join('\n\n');
      final result = writeChecked(
        chapter,
        words == null ? text : text.replaceFirst(words, to!),
      );
      return result.xhtml;
    }

    test('inside the emphasis that ends the first and starts the second', () {
      final out = joined(
        '<p><em> one two three, </em></p>\n<p><em> four five six.</em></p>\n'
        '<p>end</p>',
      );
      expect(
        out,
        contains('<em> one two three, </em><em> four five six.</em>'),
      );
    });

    test('between emphasis and the text around it', () {
      final out = joined(
        '<p><em> "Ah dear," </em> The hat spoke. <em> "A mind." </em></p>\n'
        '<p><em> " Thank." </em> She replied.</p>\n<p>end</p>',
      );
      expect(out, contains('<em> "A mind." </em><em> " Thank." </em> She'));
    });

    test('after two inlines of one tag with a space between', () {
      final out = joined(
        '<p><em> A b c. </em> <em> rats, toads, </em></p>\n'
        '<p><em> frogs, or lions.</em></p>\n<p>end</p>',
      );
      expect(out, contains('toads, </em><em> frogs'));
    });

    test('strong, span, a, nested, an anchor beside the space', () {
      for (final (open, close) in [
        ('<strong>', '</strong>'),
        ('<span class="s">', '</span>'),
        ('<a href="c2.xhtml#t1">', '</a>'),
        ('<span class="s"><em>', '</em></span>'),
      ]) {
        final out = joined(
          '<p>${open}one two $close<a id="g1"/></p>\n'
          '<p> $open four five$close</p>\n<p>end</p>',
        );
        expect(out, contains('four five$close'));
        expect(out, contains('<a id="g1"/>'));
      }
    });

    test('across an empty paragraph', () {
      final out = joined(
        '<p><b>By: Someone</b></p>\n<p/><p>In this world.</p>\n<p>end</p>',
      );
      expect(out, contains('<b>By: Someone</b> In this world.'));
    });

    test('with an emphasis in an emphasis', () {
      final out = joined(
        '<p>he came b<em> <em> ack. </em> </em></p>\n<p>and left</p>\n'
        '<p>end</p>',
      );
      expect(out, contains('<em> ack. </em> </em>and left'));
    });

    test('where the formatting changes too', () {
      for (final (before, after) in const [
        ('<em>due </em></p><p>tre', '<em>due</em> tre'),
        ('due</p><p><em> tre</em>', 'due <em>tre</em>'),
        ('due </p><p>tre', 'due tre'),
      ]) {
        final source = chapterOf(page('<p>uno $before quattro</p><p>End.</p>'));
        final result = writeChecked(
          source,
          source.markdown
              .replaceFirst('\n\n', ' ')
              .replaceFirst('quattro', '**quattro**'),
        );
        expect(
          result.xhtml,
          contains('<p>uno $after <strong>quattro</strong></p><p>End.</p>'),
        );
      }
    });

    test('with a word edited next to the joint', () {
      final out = joined(
        '<p><em> one two three, </em></p>\n<p><em> four five six.</em></p>\n'
        '<p>end</p>',
        words: 'three,* *four',
        to: 'tre,* *quattro',
      );
      expect(out, contains('tre, </em><em>quattro five six.'));
    });
  });

  group('the way round', () {
    test('a write-back that comes out well did not need it', () {
      final chapter = chapterOf(page('<p>one two</p>\n<p>three</p>\n<p>x</p>'));
      final result = writeBackChapter(
        chapter,
        chapter.markdown.replaceFirst('two\n\nthree', 'two three'),
      );
      expect(result.usedSource, isTrue);
      expect(result.fellBack, isFalse);
    });

    test('a join that comes out wrong is written from the Markdown', () {
      final chapter = chapterOf(
        page('<p>one <em class="k">two</em></p>\n<p>three</p>\n<p>x</p>'),
      );
      final result = writeBackChapter(
        chapter,
        chapter.markdown.replaceFirst('*\n\nthree', '* three'),
        sourceFails: true,
      );
      expect(result.fellBack, isTrue);
      expect(result.usedSource, isFalse);
      expect(result.xhtml, contains('two</em> three</p>'));
    });
  });

  group('what books have inside a paragraph', () {
    test('an empty inline with a space stays out of the middle of a word', () {
      final chapter = chapterOf(
        page(
          '<p> porto uomo mano tempo il luce <a href="c2.xhtml#t1"> strada '
          'terra </a><em> </em>luce donna</p>\n<p>end</p>',
        ),
      );
      writeChecked(chapter, 'monte *tutti porto e* il tempo\n\nend');
    });

    test('a word in a link with spaces inside is code in the link', () {
      final chapter = chapterOf(
        page(
          '<p>one two <a href="c2.xhtml#t1"> nave  </a>nave luce</p>\n'
          '<p>end</p>',
        ),
      );
      final result = writeChecked(
        chapter,
        chapter.markdown.replaceFirst('[ nave ]', '[ `nave` ]'),
      );
      expect(result.xhtml, contains('<a href="c2.xhtml#t1"><code>nave'));
    });

    test('an anchor between two links that run into one is no link', () {
      final chapter = chapterOf(
        page(
          '<p>a b <a href="c2.xhtml#t1">del</a><a id="pg1"/> '
          '<a href="c2.xhtml#t1">voce il cielo</a></p>\n<p>end</p>',
        ),
      );
      writeChecked(chapter, chapter.markdown.replaceFirst('a b', '`a` b'));
    });

    test('a block put in place of the one after two lists side by side', () {
      final chapter = chapterOf(
        page(
          '<p>first</p>\n<ol start="3"><li><p>one</p></li><li><p>two</p></li>'
          '</ol>\n<ol start="3"><li><p>three</p></li></ol>\n'
          '<h2>last</h2>\n',
        ),
      );
      final result = writeChecked(
        chapter,
        chapter.markdown.replaceFirst('## last', '## other'),
      );
      expect(
        result.xhtml.indexOf('other'),
        greaterThan(result.xhtml.indexOf('three')),
      );
    });

    test('a block taken out before a join is no hindrance to it', () {
      final chapter = chapterOf(
        page(
          '<p id="a">gone</p>\n<p id="b">one <em>two</em></p>\n'
          '<p id="c">three</p>\n<p>end</p>',
        ),
      );
      final result = writeChecked(
        chapter,
        chapter.markdown
            .replaceFirst('gone\n\n', '')
            .replaceFirst('*\n\nthree', '* three'),
        movedIds: {'a'},
      );
      expect(result.xhtml, contains('<em>two</em><a id="c"/> three'));
    });

    test('a join is no move, however the blocks were guessed to pair', () {
      final chapter = chapterOf(
        page(
          '<p>first one</p>\n<p>alpha <em>beta</em> gamma delta</p>\n'
          '<p>epsilon <em>zeta</em> eta theta iota kappa</p>\n'
          '<p>mu nu xi omicron pi rho sigma tau</p>\n<p>end</p>',
        ),
      );
      final text = chapter.markdown
          .replaceFirst('delta\n\nepsilon', 'delta epsilon')
          .replaceFirst(
            'kappa\n\nmu nu xi omicron',
            'kappa\n\nmu nu\n\nxi omicron',
          );
      final result = writeChecked(chapter, text);
      expect(
        result.xhtml,
        contains('<em>beta</em> gamma delta epsilon <em>zeta</em>'),
      );
    });
  });
}
