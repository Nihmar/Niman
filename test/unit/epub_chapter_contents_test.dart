// The contents list of a book is not edited as text (#1534): it is a `<nav>`
// with a strict structure and a piece of its own, and nothing is written
// into it or beside its parts. What an element holds stays valid.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_write.dart';

import '../fakes/epub_chapter_edit.dart';
import '../fakes/epub_chapter_structure.dart';

const String _nav =
    '<nav epub:type="toc" id="toc"><h1>Contents</h1><ol>\n'
    '<li><a href="c1.xhtml">Uno</a></li>\n'
    '<li><a href="c2.xhtml">Due</a><ol><li><a href="c2.xhtml#t">Sub</a></li></ol></li>\n'
    '</ol></nav>\n';

void main() {
  group('the contents list', () {
    final book = chapterOf(
      page('$_nav<h2>Titolo</h2>\n<p>Primo paragrafo.</p>\n<p>Secondo.</p>\n'),
    );

    test('its blocks are read-only with a reason of their own', () {
      final locked = book.blocks.where((b) => !b.editable).toList();
      expect(locked, isNotEmpty);
      expect(
        locked.every((b) => b.lock?.reason == ChapterLockReason.contents),
        isTrue,
      );
      expect(book.blocks.where((b) => b.editable), hasLength(3));
      expect(book.lock, isNull);
    });

    test('the blocks of the file outside it are edited, it is not touched', () {
      final result = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Primo paragrafo.',
          'Primo *vero* paragrafo.',
        ),
      );
      expect(result.xhtml, contains(_nav));
    });

    test('a block typed before or after the list is outside it', () {
      final before = writeChecked(book, 'Prima di tutto.\n\n${book.markdown}');
      expect(
        before.xhtml.indexOf('Prima di tutto'),
        lessThan(before.xhtml.indexOf('<nav')),
      );
      final after = writeChecked(
        book,
        book.markdown.replaceFirst('# Titolo', 'Dopo la lista.\n\n## Titolo'),
      );
      expect(
        after.xhtml.indexOf('Dopo la lista'),
        greaterThan(after.xhtml.indexOf('</nav>')),
      );
    });

    test('nothing is added into the list or taken out of it', () {
      final edits = {
        'an item': book.markdown.replaceFirst(
          '2. [Due]',
          '2. [Mezzo](<m.xhtml>)\n\n3. [Due]',
        ),
        'an item at the end': book.markdown.replaceFirst(
          '   1. [Sub](<c2.xhtml#t>)',
          '   1. [Sub](<c2.xhtml#t>)\n\n   2. [Altro](<a.xhtml>)',
        ),
        'a word': book.markdown.replaceFirst('Uno', 'Primo'),
        'an item out': book.markdown.replaceFirst(
          '1. [Uno](<c1.xhtml>)\n\n',
          '',
        ),
      };
      for (final MapEntry(key: what, value: edited) in edits.entries) {
        expect(
          () => writeBackChapter(book, edited),
          throwsA(
            isA<ChapterWriteFailure>()
                .having(
                  (e) => e.lock?.reason,
                  'lock',
                  ChapterLockReason.contents,
                )
                .having(
                  (e) => e.reason,
                  'reason',
                  ChapterFailureReason.readOnly,
                ),
          ),
          reason: what,
        );
      }
    });

    test('a paragraph between its parts has no place', () {
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('2. [Due]', 'Un paragrafo.\n\n2. [Due]'),
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });

    test('a block of the list is not moved out of it', () {
      expect(
        () => writeBackChapter(
          book,
          '${book.markdown.replaceFirst('1. [Uno](<c1.xhtml>)\n\n', '')}'
          '\n\n[Uno](<c1.xhtml>)',
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });
  });

  test('a file that is all contents list says so', () {
    final book = chapterOf(page(_nav));
    expect(book.editable, isFalse);
    expect(book.lock?.reason, ChapterLockReason.contents);
    expect(book.blocks.every((b) => !b.editable), isTrue);
  });

  group('what an element holds stays valid', () {
    test('a paragraph written by a definition list or a figure is outside', () {
      final book = chapterOf(
        page(
          '<p>Prima.</p>\n<dl><dt>Termine</dt><dd>Significato del termine.</dd></dl>\n'
          '<figure><img src="a.png" alt="n"/><figcaption>Didascalia della figura.</figcaption></figure>\n'
          '<p>Dopo.</p>\n',
        ),
      );
      final around = writeChecked(
        book,
        book.markdown.replaceFirst(
          'Prima.',
          'Prima.\n\nTra la prima e il glossario.',
        ),
      );
      expect(structureProblems(around.xhtml), isEmpty);
      final after = writeChecked(
        book,
        book.markdown.replaceFirst('Dopo.', 'Dopo.\n\nIn fondo.'),
      );
      expect(structureProblems(after.xhtml), isEmpty);
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('**Termine**', 'Dentro.\n\n**Termine**'),
        ).xhtml,
        returnsNormally,
      );
      // Between a figure's picture and its caption: no place.
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('Didascalia', 'Nuovo.\n\nDidascalia'),
        ),
        throwsA(isA<ChapterWriteFailure>()),
      );
    });

    test('a meaning is not taken out alone', () {
      final book = chapterOf(
        page(
          '<dl><dt>Termine</dt><dd>Significato del termine.</dd></dl><p>x</p>',
        ),
      );
      expect(
        () => writeBackChapter(
          book,
          book.markdown.replaceFirst('Significato del termine.\n\n', ''),
        ),
        throwsA(
          isA<ChapterWriteFailure>().having(
            (e) => e.lock?.reason,
            'lock',
            ChapterLockReason.term,
          ),
        ),
      );
    });
  });
}
