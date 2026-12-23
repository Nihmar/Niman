// An edited chapter back into its XHTML (#1534): lists, quotes, links,
// notes and tables.
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_edit.dart';

void main() {
  group('lists', () {
    final book = chapterOf(
      page(
        '<ul class="l">\n<li id="i1">uno</li>\n<li class="x">due<ul><li>due-a</li></ul></li>\n<li>tre quattro cinque</li>\n</ul>\n'
        '<ol start="3">\n<li><p class="q">terzo</p></li>\n<li><p class="q">quarto</p></li>\n</ol>\n',
      ),
    );

    test('an item changed is patched in place', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('- due', '- duee'),
      );
      expect(result.xhtml, contains('<li class="x">duee<ul>'));
    });

    test('an item added is an item like its neighbour', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          '- tre quattro cinque',
          '- tre quattro cinque\n\n- tre e mezzo',
        ),
      );
      expect(
        result.xhtml,
        contains('<li>tre quattro cinque</li>\n<li>tre e mezzo</li>\n</ul>'),
      );
    });

    test('an item added in the middle', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('- uno\n\n', '- uno\n\n- uno bis\n\n'),
      );
      expect(result.xhtml, contains('<li id="i1">uno</li>\n<li>uno bis</li>'));
    });

    test('an item with a paragraph in it is written with one', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('4. quarto', '4. quarto\n\n5. quinto'),
      );
      expect(result.xhtml, contains('<li><p class="q">quinto</p></li>'));
    });

    test('an item removed goes with what is nested in it, its id kept', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('- uno\n\n', ''),
        movedIds: {'i1'},
      );
      expect(result.xhtml, isNot(contains('>uno<')));
      expect(result.xhtml, contains('<a id="i1"/>'));
    });

    test('an item with a nested list taken out takes the list too', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('- due\n\n  - due-a\n\n', ''),
      );
      expect(result.xhtml, isNot(contains('due-a')));
    });

    test('an item split in two', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          '- tre quattro cinque',
          '- tre quattro\n\n- cinque',
        ),
      );
      expect(result.xhtml, contains('<li>tre quattro</li>\n<li>cinque</li>'));
      expect(result.changes.map((c) => c.kind), [
        ChapterChangeKind.changed,
        ChapterChangeKind.added,
      ]);
    });

    test('a nested item is added', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('  - due-a', '  - due-a\n\n  - due-b'),
      );
      expect(result.xhtml, contains('<li>due-a</li>\n<li>due-b</li>'));
    });

    test('a list is added where there was none', () {
      final result = writeChecked(
        book,
        '${book.markdown}\n\n- nuovo\n\n- altro',
      );
      expect(result.xhtml, contains('<li><p class="q">nuovo</p></li>'));
    });

    test('where an ordered list counts from is kept and changed', () {
      final same = writeChecked(
        book,
        book.markdown.replaceFirst('3. terzo', '3. terzo!'),
      );
      expect(same.xhtml, contains('<ol start="3">'));
      final moved = writeChecked(
        book,
        book.markdown
            .replaceFirst('3. terzo', '7. terzo')
            .replaceFirst('4. quarto', '8. quarto'),
      );
      expect(moved.xhtml, contains('<ol start="7">'));
    });

    test('changing a list from bullets to numbers is a new list', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          '- tre quattro cinque',
          '1. tre quattro cinque',
        ),
      );
      expect(result.xhtml, contains('<ol>'));
    });
  });

  test('two lists the edit leaves side by side stay two lists', () {
    final book = chapterOf(
      page(
        '<ul class="a"><li>uno</li></ul><p>x y z</p><ul class="b"><li>due</li></ul>',
      ),
    );
    final result = writeChecked(book, '- uno\n\n- due\n\n- tre');
    expect(result.xhtml, contains('<ul class="a"><li>uno</li></ul>'));
    expect(result.xhtml, contains('<ul class="b"><li>due</li>'));
    expect(result.xhtml, contains('<li>tre</li>'));
  });

  group('tasks', () {
    final book = chapterOf(
      page(
        '<ul><li><input type="checkbox"/> da fare</li><li><input type="checkbox" checked="checked"/> fatto</li></ul>',
      ),
    );

    test('a task ticked and unticked', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('[ ] da fare', '[x] da fare')
            .replaceFirst('[x] fatto', '[ ] fatto'),
      );
      expect(
        result.xhtml,
        contains('<input checked="checked" type="checkbox"/> da fare'),
      );
      expect(result.xhtml, contains('<li><input type="checkbox"/> fatto</li>'));
    });
  });

  group('quotes', () {
    final book = chapterOf(
      page(
        '<p>Prima.</p>\n<blockquote class="q" id="bq">\n<p>citato uno</p>\n<p>citato due</p>\n</blockquote>\n<p>Dopo.</p>\n',
      ),
    );

    test('the blocks inside a quote are edited as blocks', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('citato due', 'citato **due**'),
      );
      expect(result.xhtml, contains('<p>citato <strong>due</strong></p>'));
      expect(result.xhtml, contains('<blockquote class="q" id="bq">'));
    });

    test('a paragraph added inside a quote stays inside', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          '> citato due',
          '> citato due\n>\n> citato tre',
        ),
      );
      expect(result.xhtml, contains('<p>citato tre</p>\n</blockquote>'));
    });

    test('a quote added', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Dopo.', '> nuova citazione\n\nDopo.'),
      );
      expect(
        result.xhtml,
        contains(
          '<blockquote class="q">\n<p>nuova citazione</p>\n</blockquote>',
        ),
      );
    });

    test('a quote taken out, its id kept', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          RegExp(r'> citato uno\n>\n> citato due\n\n'),
          '',
        ),
        movedIds: {'bq'},
      );
      expect(result.xhtml, isNot(contains('blockquote')));
    });

    test('a paragraph lifted out of a quote is a new paragraph', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          '> citato uno\n>\n> citato due',
          '> citato uno\n\ncitato due',
        ),
      );
      expect(result.xhtml, contains('</blockquote>'));
      expect(result.xhtml, contains('<p>citato due</p>'));
    });
  });

  group('links', () {
    final book = chapterOf(
      page(
        '<p>Vai a <a class="ext" href="http://x.org/a">questa pagina</a> o <a href="c2.xhtml#n">qui</a>.</p>',
      ),
    );

    test('the words of a link are edited inside it', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('questa pagina', 'quella pagina'),
      );
      expect(
        result.xhtml,
        contains('<a class="ext" href="http://x.org/a">quella pagina</a>'),
      );
    });

    test('a link is retargeted in the element it is', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('http://x.org/a', 'http://y.org/b?c=1&d=2'),
      );
      expect(
        result.xhtml,
        contains(
          '<a class="ext" href="http://y.org/b?c=1&amp;d=2">questa pagina</a>',
        ),
      );
    });

    test('a link is added and one taken off', () {
      final added = writeChecked(
        book,
        book.markdown.replaceFirst('Vai a', '[Vai](<c3.xhtml>) a'),
      );
      expect(added.xhtml, contains('<a href="c3.xhtml">Vai</a> a'));
      final removed = writeChecked(
        book,
        book.markdown.replaceFirst('[qui](<c2.xhtml#n>)', 'qui'),
      );
      expect(removed.xhtml, contains(' o qui.'));
      expect(removed.xhtml, isNot(contains('c2.xhtml')));
    });

    test('a link that is words, a bare address, is only words', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Vai a', 'Vai a https://z.org/x_y oppure a'),
      );
      expect(result.xhtml, contains('Vai a https://z.org/x_y oppure a'));
    });
  });

  group('notes', () {
    final book = chapterOf(
      page(
        '<p>Prima<a href="#n1" id="r1" epub:type="noteref"><sup>1</sup></a> e dopo<a href="#n2" id="r2" epub:type="noteref"><sup>2</sup></a>.</p>\n'
        '<p>Un altro.</p>\n'
        '<aside id="n1" epub:type="footnote"><p>Prima nota. <a href="#r1">&#8617;</a></p></aside>\n'
        '<aside id="n2" epub:type="footnote"><p>Seconda nota.</p></aside>\n',
      ),
    );

    test('the text of a note is edited', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Prima nota.', 'Prima nota lunga.'),
      );
      expect(result.xhtml, contains('<p>Prima nota lunga. <a href="#r1">'));
    });

    test('every word of a note is another', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('Prima nota.', 'Ivi.')
            .replaceFirst('Seconda nota.', 'Ivi.'),
      );
      expect(result.xhtml, contains('id="n1" epub:type="footnote"><p>Ivi. <a'));
      expect(
        result.xhtml,
        contains('id="n2" epub:type="footnote"><p>Ivi.</p>'),
      );
      expect(result.changes, hasLength(2));
    });

    test('words over two paragraphs of a note stay in one or the other', () {
      const notes = {
        ('<aside id="n1" epub:type="footnote">', '</aside>'),
        (
          '<section epub:type="endnotes"><ol><li id="n1">',
          '</li></ol></section>',
        ),
      };
      const edits = [
        ('nota. S', 'lunga s', '<p>Una lunga</p>', 'seconda parte.'),
        ('. S', ' e s', '<p>Una nota</p>', 'e seconda parte.'),
        ('nota. Seconda', 'a b c', '<p>Una a</p>', 'b c parte.'),
        ('nota. Seconda parte.', 'a b', '<p>Una a</p>', 'b'),
        ('Una nota. S', 's', '<p></p>', 'seconda parte.'),
        ('Una nota. S', 'a s', '<p>a </p>', 'seconda parte.'),
        ('Una nota. Seconda parte.', 'a b c', '<p>a b</p>', 'c'),
        ('Seconda parte.', 'a b', '<p>Una nota.</p>', 'a b'),
      ];
      for (final (open, close) in notes) {
        String written(String first, String second) => page(
          '<p>Uno<a href="#n1" id="r1" epub:type="noteref">1</a>.</p>'
          '$open$first\n<p class="b">$second</p>$close',
        );
        final note = chapterOf(written('<p>Una nota.</p>', 'Seconda parte.'));
        for (final (find, words, first, second) in edits) {
          final xhtml = writeChecked(
            note,
            note.markdown.replaceFirst(find, words),
          ).xhtml;
          expect(
            xhtml.replaceAll(RegExp(r'</p>\s*<p'), '</p>\n<p'),
            written(first, second).replaceAll(RegExp(r'</p>\s*<p'), '</p>\n<p'),
            reason: '$find -> $words',
          );
        }
      }
    });

    test('the link back of a note stays when its formatting changes', () {
      for (final back in [
        ' <a href="#r1">&#8617;</a>',
        '<a href="#r1">&#8617;</a>',
        '&nbsp;<sup class="b"><a href="#r1" id="b1">&#8617;</a></sup>',
      ]) {
        final note = chapterOf(
          page(
            '<p>Prima<a href="#n1" id="r1" epub:type="noteref">1</a>.</p>'
            '<aside id="n1" epub:type="footnote"><p>Una <em>nota lunga</em>'
            ' qui.$back</p></aside>',
          ),
        );
        expect(
          writeChecked(
            note,
            note.markdown.replaceFirst('*nota lunga*', 'nota *lunga*'),
          ).xhtml,
          note.xhtml.replaceFirst('<em>nota lunga', 'nota <em>lunga'),
        );
      }
      // One before the words.
      final first = chapterOf(
        page(
          '<p>Prima<a href="#n1" id="r1" epub:type="noteref">1</a>.</p>'
          '<aside id="n1" epub:type="footnote">\n<p> <a href="#r1">&#8617;</a>'
          ' Una <em>nota lunga</em>.</p></aside>',
        ),
      );
      expect(
        writeChecked(
          first,
          first.markdown.replaceFirst('*nota lunga*', 'nota *lunga*'),
        ).xhtml,
        first.xhtml.replaceFirst('<em>nota lunga', 'nota <em>lunga'),
      );
    });

    test('a reference moved with its sentence', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('Prima[^1] e dopo', 'Prima e dopo')
            .replaceFirst('Un altro.', 'Un altro[^1].'),
        movedIds: {'r1'},
      );
      expect(
        result.xhtml,
        contains('Un altro<a href="#n1" epub:type="noteref"><sup>1</sup></a>.'),
      );
      expect(result.xhtml, contains('Prima<a id="r1"/> e dopo<a href="#n2"'));
    });

    test('a reference deleted leaves its note in the book', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('e dopo[^2].', 'e dopo.'),
        movedIds: {'r2'},
      );
      expect(result.xhtml, contains('Seconda nota.'));
      expect(result.xhtml, isNot(contains('href="#n2" id="r2"')));
    });

    test('a reference cited twice', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst('Un altro.', 'Un altro[^1].'),
      );
      expect(
        result.xhtml,
        contains('Un altro<a href="#n1" epub:type="noteref"><sup>1</sup></a>.'),
      );
    });

    test('a note cannot be added', () {
      expect(
        () => writeBackChapter(
          book,
          '${book.markdown.replaceFirst('Un altro.', 'Un altro[^9].')}'
          '\n\n[^9]: Nuova.',
        ),
        throwsA(
          isA<ChapterWriteFailure>().having(
            (e) => e.reason,
            'reason',
            ChapterFailureReason.noteAdded,
          ),
        ),
      );
    });

    test('a note taken out with its reference', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('e dopo[^2].', 'e dopo.')
            .replaceFirst('\n\n[^2]: Seconda nota.', ''),
        movedIds: {'r2', 'n2'},
        lostIds: {'n2'},
      );
      expect(result.xhtml, isNot(contains('Seconda nota')));
    });
  });

  group('tables', () {
    final book = chapterOf(
      page(
        '<table class="t"><tr><th>A</th><th>B</th></tr><tr class="r"><td>1</td><td class="n">2 <b>due</b></td></tr><tr><td>3</td><td>4</td></tr></table>',
      ),
    );

    test('a cell is edited, cell by cell', () {
      final result = writeChecked(
        book,
        book.markdown
            .replaceFirst('| 1 |', '| uno |')
            .replaceFirst('| 4 |', '| quattro |'),
      );
      expect(result.xhtml, contains('<td>uno</td>'));
      expect(result.xhtml, contains('<td class="n">2 <b>due</b></td>'));
      expect(result.xhtml, contains('<td>quattro</td>'));
    });

    test('a row is added and one taken out', () {
      final added = writeChecked(book, '${book.markdown}\n| 5 | 6 |');
      expect(
        added.xhtml,
        contains('<tr class="r"><td>5</td><td class="n">6</td></tr>'),
      );
      final removed = writeChecked(
        book,
        book.markdown.replaceFirst('\n| 3 | 4 |', ''),
      );
      expect(removed.xhtml, isNot(contains('<td>3</td>')));
    });

    test('a row that moves keeps its own source', () {
      final rows = chapterOf(
        page(
          '<table><tr><th>A</th><th>B</th></tr>'
          '<tr class="x" id="r1"><td>uno</td><td class="n">due <b>tre</b></td></tr>'
          '<tr class="y"><td>quattro</td><td>cinque</td></tr>'
          '<tr class="z"><td>sei</td><td>sette</td></tr></table>',
        ),
      );
      final result = writeChecked(
        rows,
        '| A | B |\n| --- | --- |\n| quattro | cinque |\n| sei | sette |\n'
        '| uno | due **tre** |',
      );
      expect(
        result.xhtml,
        contains(
          '<tr class="z"><td>sei</td><td>sette</td></tr>\n'
          '<tr class="x" id="r1"><td>uno</td><td class="n">due <b>tre</b></td></tr>',
        ),
      );
    });

    test('columns cannot be added', () {
      expect(
        () => writeBackChapter(
          book,
          book.markdown
              .replaceAll('| B |', '| B | C |')
              .replaceAll('| --- | --- |', '| --- | --- | --- |'),
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });
  });

  test('a change can be undone on its own', () {
    final book = chapterOf(
      page('<p>Uno.</p><p>Due.</p><p>Tre.</p><p>Quattro.</p>'),
    );
    final edited = book.markdown
        .replaceFirst('Uno.', 'Uno!')
        .replaceFirst('Due.\n\n', '')
        .replaceFirst('Tre.', 'Tre.\n\nTre e mezzo.');
    final result = writeChecked(book, edited);
    expect(result.changes.map((c) => c.kind).toSet(), {
      ChapterChangeKind.changed,
      ChapterChangeKind.removed,
      ChapterChangeKind.added,
    });
    for (final change in result.changes) {
      final reverted = revertChange(edited, change);
      final again = writeChecked(book, reverted);
      expect(
        again.changes.length,
        result.changes.length - 1,
        reason: '${change.kind.name} undone: $reverted',
      );
    }
  });
}
