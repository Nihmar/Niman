// Replacing in the whole book (#1537): the hits of a book as it is edited
// now, and what each becomes in the Markdown and in the chapter written back.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_source.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/replace/replace_chapter.dart';
import 'package:niman/src/epub/replace/replace_hits.dart';
import 'package:niman/src/epub/replace/replace_locks.dart';
import 'package:niman/src/epub/replace/replace_plan.dart';
import 'package:niman/src/epub/replace/replace_reading.dart';
import 'package:niman/src/epub/replace/replace_refusal.dart';
import 'package:niman/src/epub/replace/replace_run.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_chapter_edit.dart';
import '../fakes/epub_chapter_gen.dart';

/// Every hit of [find] in [markdown] replaced with [replacement]: the text it
/// becomes, and the plan.
({String text, ReplacePlan plan, int hits}) replaceAll(
  String markdown,
  String find,
  String replacement, {
  Set<int> leaveOut = const {},
  List<(int, int)> locked = const [],
  String? searched,
}) {
  final chapters = readReplaceChapters(
    book: searched ?? markdown,
    chapters: const [(file: 'c', line: 0)],
  );
  final hits = findToReplace(chapters, find);
  final chosen = [
    for (var i = 0; i < hits.length; i++)
      if (!leaveOut.contains(i)) i,
  ];
  final text = chapters.single.text;
  final plan = planReplacements(
    ReplaceRequest(
      markdown: markdown,
      searched: text.paragraphs,
      leaves: Int32List.fromList([for (final i in chosen) hits.leaves[i]]),
      starts: Int32List.fromList([for (final i in chosen) hits.starts[i]]),
      ends: Int32List.fromList([for (final i in chosen) hits.ends[i]]),
      replacement: replacement,
      locked: locked,
    ),
  );
  return (
    text: applyReplaceEdits(markdown, plan.edits),
    plan: plan,
    hits: hits.length,
  );
}

void main() {
  group('the hits', () {
    const book =
        'One wolf.\n\n---\n\n# The Wolf\n\n- a wolf\n\n---\n\nwolf in a hat\n';
    const chapters = [
      (file: 'a', line: 0),
      (file: 'b', line: 4),
      (file: 'c', line: 10),
    ];

    test('are of each chapter as it is edited now', () {
      final read = readReplaceChapters(
        book: book,
        chapters: chapters,
        edited: {'b': 'No animals here.\n\nBut a wolf, a wolf.'},
      );
      expect([for (final c in read) c.file], ['a', 'b', 'c']);
      final hits = findToReplace(read, 'wolf');
      expect(hits.firsts, [0, 1, 3, 4]);
      expect(hits.leaves, [0, 1, 1, 0]);
      expect(hits.starts, [4, 6, 14, 0]);
      expect(hits.ends, [8, 10, 18, 4]);
      expect(hits.chapterCount, 3);
      expect(
        [for (var i = 0; i < hits.length; i++) hits.chapterOf(i)],
        [0, 1, 1, 2],
      );
    });

    test('are read again only of the chapters asked for', () {
      final read = readReplaceChapters(
        book: book,
        chapters: chapters,
        only: {'b'},
      );
      expect(read.single.file, 'b');
      expect(read.single.text.text, 'The Wolf\na wolf');
    });

    test('a chapter read twice in the book is its own text', () {
      // The spine names `a` twice: it stands at its last reading.
      const twice = [(file: 'a', line: 4), (file: 'b', line: 0)];
      expect(chapterTexts('b\n\n---\n\na\n', twice), {'a': 'a\n', 'b': 'b'});
    });

    test('leave none out, however many there are', () {
      final many = List.filled(700, List.filled(10, 'wolf').join(' '));
      final read = readReplaceChapters(
        book: many.join('\n\n'),
        chapters: const [(file: 'a', line: 0)],
      );
      expect(findToReplace(read, 'wolf').length, 7000);
    });

    test('follow the case and the whole words asked for', () {
      final read = readReplaceChapters(
        book: 'Wolf wolf wolves wolfish',
        chapters: const [(file: 'a', line: 0)],
      );
      int count(FindOptions options) =>
          findToReplace(read, 'wolf', options: options).length;
      expect(count(const FindOptions()), 3);
      expect(count(const FindOptions(caseSensitive: true)), 2);
      expect(count(const FindOptions(wholeWord: true)), 2);
      expect(count(const FindOptions(caseSensitive: true, wholeWord: true)), 1);
    });

    test('none for an empty query, or in what is not searched', () {
      final read = readReplaceChapters(
        book: '| wolf |\n| --- |\n| wolf |\n\n```\nwolf\n```\n',
        chapters: const [(file: 'a', line: 0)],
      );
      expect(findToReplace(read, 'wolf').length, 0);
      expect(findToReplace(read, '').length, 0);
    });

    test('in the footnotes too, as the find has them', () {
      const book =
          'A wolf[^wolf].\n\n[^wolf]: One *wolf*.\n\n    Two wolf.\n\n'
          '    - a wolf\n';
      final read = readReplaceChapters(
        book: book,
        chapters: const [(file: 'a', line: 0)],
      );
      expect(read.single.text.text, buildBookText(book).text);
      final hits = findToReplace(read, 'wolf');
      expect(hits.leaves, [0, 1, 2, 3]);
      expect(hits.starts, [2, 4, 4, 2]);
    });
  });

  group('a replacement', () {
    // Each case is Markdown as the editor has it: what it becomes.
    final cases = <(String, String, String, String, String)>[
      ('plain words', 'A wolf met.', 'wolf', 'fox', 'A fox met.'),
      ('inside a word', 'Giuseppe', 'sep', 'S', 'GiuSpe'),
      (
        'in an emphasis',
        'A *grey wolf* met.',
        'wolf',
        'fox',
        'A *grey fox* met.',
      ),
      (
        'across an emphasis, its first character outside it',
        'Giu**sep**pe came.',
        'Giuseppe',
        'Beppe',
        'Beppe came.',
      ),
      (
        'across an emphasis, its first character in it',
        'The **big wo**lf came.',
        'wolf',
        'fox',
        'The **big fox** came.',
      ),
      (
        'across the end of an emphasis, some of it left',
        'see **one two** three',
        'two three',
        'X',
        'see **one X**',
      ),
      (
        'across the start of one, some of it left',
        'one **two three** four',
        'one two',
        'X',
        'X **three** four',
      ),
      ('an emphasis in another', 'a ***b** c* d', 'b c', 'X', 'a ***X*** d'),
      ('an escape', r'5 \* 3 is', '5 * 3', '15', '15 is'),
      ('an entity', 'Q&amp;A here', 'Q&A', 'Talk', 'Talk here'),
      ('a part next to an escape', r'a\*b', 'a', 'c', r'c\*b'),
      (
        'syntax as words',
        'a word',
        'word',
        '*b* [c](d) #e',
        r'a \*b\* \[c\](d) \#e',
      ),
      ('a number at the start', 'One. Two', 'One', '1', r'1\. Two'),
      ('a list mark at the start', 'x - y', 'x ', '', r'\- y'),
      ('a list mark in a heading', '# x - y', 'x ', '', '# - y'),
      ('a word taken out', 'a big wolf', 'big', '', 'a wolf'),
      ('the first word taken out', 'big wolf', 'big', '', 'wolf'),
      ('the last word taken out', 'a wolf', 'wolf', '', 'a'),
      ('an emphasis taken out', 'a **big** wolf', 'big', '', 'a wolf'),
      (
        'a space left at the edge of an emphasis',
        'a **big wolf** ran',
        'wolf',
        '',
        'a **big** ran',
      ),
      (
        'a space in the replacement, at the edge of an emphasis',
        'a**b**c',
        'b',
        ' d ',
        'a **d** c',
      ),
      (
        'a soft line break',
        'the grey\nwolf ran',
        'grey wolf',
        'fox',
        'the fox ran',
      ),
      (
        'a soft line break in a quote',
        '> the grey\n> wolf ran',
        'grey wolf',
        'fox',
        '> the fox ran',
      ),
      (
        'a hard line break',
        'the grey\\\nwolf ran',
        'grey wolf',
        'fox',
        'the fox ran',
      ),
      (
        'a line taken out between two breaks',
        'a  \nb  \nc',
        'b',
        '',
        'a  \n\\\nc',
      ),
      ('the line after a break taken out', 'a\\\nb', 'b', '', 'a'),
      ('the line before one taken out', 'a\\\nb', 'a', '', 'b'),
      ('a list mark after a break', 'a\\\nb - c', 'b ', '', 'a\\\n\\- c'),
      (
        'the words of a link, not its target',
        'see [the wolf](<wolf.xhtml>) here',
        'wolf',
        'fox',
        'see [the fox](<wolf.xhtml>) here',
      ),
      (
        'into a link',
        'see [the wolf](<w>) here',
        'see the',
        'read a',
        'read a [wolf](<w>) here',
      ),
      (
        'round a picture',
        'a ![wolf](<wolf.png>) wolf',
        'wolf',
        'fox',
        'a ![wolf](<wolf.png>) fox',
      ),
      (
        'over a note mark, which stays',
        'the wolf[^1] ran\n\n[^1]: N',
        'wolf ran',
        'fox',
        'the fox[^1]\n\n[^1]: N',
      ),
      (
        'before a note mark at the start, a colon after it',
        'a[^1]: b\n\n[^1]: N',
        'a',
        '',
        '[^1]\\: b\n\n[^1]: N',
      ),
      (
        'on the first line of a note, its mark as it was',
        'A[^wolf].\n\n[^wolf]: wolf, *a wolf*',
        'wolf',
        'fox',
        'A[^wolf].\n\n[^wolf]: fox, *a fox*',
      ),
      (
        'in a note of several paragraphs',
        'A[^1].\n\n[^1]: A wolf.\n\n    A grey\n    wolf ran.\n\n'
            '    > The wolf.\n\n    - a wolf\n    - b\n\n[^2]: wolf',
        'wolf',
        'fox',
        'A[^1].\n\n[^1]: A fox.\n\n    A grey\n    fox ran.\n\n'
            '    > The fox.\n\n    - a fox\n    - b\n\n[^2]: fox',
      ),
      (
        'over a line break in a note',
        'A[^1].\n\n[^1]: The grey\n    wolf ran.',
        'grey wolf',
        'fox',
        'A[^1].\n\n[^1]: The fox ran.',
      ),
      (
        'a list mark at the start of a note',
        'A[^1].\n\n[^1]: a - b',
        'a ',
        '',
        'A[^1].\n\n[^1]: \\- b',
      ),
      ('in a code span', 'a `wolf*` b', 'wolf', 'f`x', 'a ``f`x*`` b'),
      ('a code span taken out', 'a `wolf` b', 'wolf', '', 'a b'),
      ('in an item', '1. a wolf\n2. b', 'wolf', 'fox', '1. a fox\n2. b'),
      ('in a raised text', 'a<sup>wolf</sup>', 'wolf', 'x', 'a<sup>x</sup>'),
      ('several in one line', 'la la la', 'la', 'lo', 'lo lo lo'),
      (
        'an address between angles',
        'a <http://a.b> c',
        'http://a.b',
        'here',
        'a [here](<http://a.b>) c',
      ),
    ];
    for (final (name, before, find, replacement, after) in cases) {
      test('of $name', () {
        final done = replaceAll(before, find, replacement);
        expect(done.plan.refused, isEmpty);
        expect(done.text, after);
        expect(done.plan.replaced, done.hits);
      });
    }

    test('leaves the hits left out as they are', () {
      final done = replaceAll('la la la', 'la', 'lo', leaveOut: {1});
      expect(done.text, 'lo la lo');
      expect(done.plan.replaced, 2);
    });

    test('is not made where nothing would be left of the paragraph', () {
      final done = replaceAll('wolf\n\na wolf', 'wolf', '');
      expect(done.text, 'wolf\n\na');
      expect(done.plan.refused, {0: ReplaceRefusal.empties});
      expect(done.plan.replaced, 1);
      expect(done.plan.at, isNotNull);
    });

    test('is not made where nothing would be left of a note', () {
      const text = 'A[^1] wolf.\n\n[^1]: wolf\n\n[^2]: a wolf';
      final done = replaceAll(text, 'wolf', '');
      expect(done.text, 'A[^1] .\n\n[^1]: wolf\n\n[^2]: a');
      expect(done.plan.refused, {1: ReplaceRefusal.empties});
    });

    test('is not made where a link would lose its words', () {
      final done = replaceAll('see [wolf](<w>), wolf', 'wolf', '');
      expect(done.text, 'see [wolf](<w>),');
      expect(done.plan.refused, {0: ReplaceRefusal.link});
    });

    test('is not made in a formula', () {
      final done = replaceAll(r'a $x+1$ x', 'x', 'y');
      expect(done.text, r'a $x+1$ y');
      expect(done.plan.refused, {0: ReplaceRefusal.unwritable});
    });

    test('is not made in a locked block', () {
      final done = replaceAll(
        'a wolf\n\na wolf',
        'wolf',
        'fox',
        locked: [(2, 2)],
      );
      expect(done.text, 'a fox\n\na wolf');
      expect(done.plan.refused, {1: ReplaceRefusal.locked});
    });

    test('is not made in a paragraph that changed since', () {
      final done = replaceAll(
        'new\n\na wolf\n\na grey wolf',
        'wolf',
        'fox',
        searched: 'a wolf\n\nthe wolf',
      );
      expect(done.text, 'new\n\na fox\n\na grey wolf');
      expect(done.plan.refused, {1: ReplaceRefusal.changed});
    });

    test('is not made where the formatting would be lost', () {
      // A bold that starts at a quote mark right after a letter is none.
      final done = replaceAll('a**b** c\n\nb', 'b', '"d"');
      expect(done.text, 'a**b** c\n\n"d"');
      expect(done.plan.refused, {0: ReplaceRefusal.unwritable});
      // Two bolds with nothing between them are not two bolds.
      final joined = replaceAll('a **b** and **c** d', ' and ', '');
      expect(joined.text, 'a **b** and **c** d');
      expect(joined.plan.refused, {0: ReplaceRefusal.unwritable});
    });

    test('with the same words counts, and changes nothing', () {
      final done = replaceAll('a wolf', 'wolf', 'wolf');
      expect(done.text, 'a wolf');
      expect(done.plan.replaced, 1);
      expect(done.plan.at, isNotNull);
    });

    test('says where the first one is', () {
      final done = replaceAll('a\n\nthe wolf\n\nwolf', 'wolf', 'fox');
      expect(done.plan.at, 'a\n\nthe '.length);
    });
  });

  group('written back into the chapter', () {
    final cases = <(String, String, String, String, String)>[
      (
        'across an emphasis',
        '<p>Giu<b>sep</b>pe came.</p>',
        'Giuseppe',
        'Beppe',
        '<p>Beppe came.</p>',
      ),
      (
        'some of an emphasis left',
        '<p>one <i class="x">two three</i> four</p>',
        'one two',
        'X',
        '<p>X <i class="x">three</i> four</p>',
      ),
      (
        'an entity',
        '<p>Q&amp;A here</p>',
        'Q&A',
        '<b>',
        '<p>&lt;b&gt; here</p>',
      ),
      (
        'syntax as words',
        '<p>a word</p>',
        'word',
        '*b* [c](d)',
        '<p>a *b* [c](d)</p>',
      ),
      (
        'a line break',
        '<p>the grey<br/>wolf ran</p>',
        'grey wolf',
        'fox',
        '<p>the fox ran</p>',
      ),
      (
        'a line between two breaks',
        '<p>a<br/>b<br/>c</p>',
        'b',
        '',
        '<p>a<br/><br/>c</p>',
      ),
      (
        'the words of a link',
        '<p>see <a href="wolf.xhtml">the wolf</a></p>',
        'wolf',
        'fox',
        '<p>see <a href="wolf.xhtml">the fox</a></p>',
      ),
      (
        'round a picture',
        '<p>a <img src="a.png" alt="wolf"/> wolf</p>',
        'wolf',
        'fox',
        '<p>a <img src="a.png" alt="wolf"/> fox</p>',
      ),
      (
        'an emphasis taken out',
        '<p>a <b>big</b> wolf</p>',
        'big',
        '',
        '<p>a wolf</p>',
      ),
    ];
    for (final (name, before, find, replacement, after) in cases) {
      test(name, () {
        final source = chapterOf(page('$before<p>End.</p>'));
        final done = replaceAll(source.markdown, find, replacement);
        expect(done.plan.refused, isEmpty);
        final written = writeChecked(source, done.text);
        expect(written.xhtml, contains('$after<p>End.</p>'));
      });
    }
  });

  group('written back into a note', () {
    const cited =
        '<p>One<a href="#n1" id="r1" epub:type="noteref">1</a> and '
        'two<a href="#n2" id="r2" epub:type="noteref">2</a>.</p>\n';
    const formula =
        '<math xmlns="http://www.w3.org/1998/Math/MathML"><mi>x</mi></math>';
    // How books write their notes.
    final kinds = <(String, String)>[
      (
        'an aside each',
        '<aside id="n1" epub:type="footnote"><p class="n">A <i>grey wolf</i> '
            'ran. <a href="#r1">&#8617;</a></p></aside>\n'
            '<aside id="n2" epub:type="footnote"><p>No animal.</p>\n'
            '<p class="b">Then a wolf.</p></aside>\n',
      ),
      (
        'a list of endnotes',
        '<section epub:type="endnotes"><h2>Notes</h2><ol>\n'
            '<li id="n1"><p>A <i>grey wolf</i> ran. '
            '<a href="#r1">&#8617;</a></p></li>\n'
            '<li id="n2" class="b"><p>Then a wolf. '
            '<a href="#r2">&#8617;</a></p></li></ol></section>\n',
      ),
      (
        'a list of footnotes of an EPUB 2',
        '<div class="footnotes"><ol><li id="n1">A <i>grey wolf</i> ran.</li>'
            '\n<li id="n2">Then a wolf.</li></ol></div>\n',
      ),
      (
        'notes of a word, one of them the word it becomes',
        '<aside id="n1" epub:type="footnote"><p>wolf</p></aside>\n'
            '<aside id="n2" epub:type="footnote"><p>fox &amp; co</p></aside>\n'
            '<p>A wolf.</p>\n',
      ),
    ];
    for (final (name, notes) in kinds) {
      test('$name, the rest byte for byte', () {
        final source = chapterOf(page('$cited$notes<p>End.</p>'));
        expect(source.markdown, contains('[^1]: '));
        final done = replaceAll(source.markdown, 'wolf', 'fox & co');
        expect(done.hits, 2);
        expect(done.plan.refused, isEmpty);
        final written = writeChecked(source, done.text);
        expect(written.xhtml, source.xhtml.replaceAll('wolf', 'fox &amp; co'));
      });
    }

    test('words that would start a list', () {
      final source = chapterOf(page('$cited${kinds.first.$2}'));
      final done = replaceAll(source.markdown, 'A grey', '1. Grey');
      expect(done.text, contains(r'[^1]: 1\. '));
      // The hit is across the start of the italics: the inside of the note
      // is written again, and its link back stays.
      expect(
        writeChecked(source, done.text).xhtml,
        source.xhtml.replaceFirst('A <i>grey wolf', '1. Grey <i>wolf'),
      );
    });

    test('one that cannot be edited is left, the other is not', () {
      final source = chapterOf(
        page(
          '$cited<aside id="n1" epub:type="footnote"><p>A wolf $formula.</p>'
          '</aside>\n<aside id="n2" epub:type="footnote"><p>A wolf.</p>'
          '</aside>\n',
        ),
      );
      final locked = [
        for (final block in source.blocks)
          if (block.lock case final lock?)
            (first: block.firstLine, last: block.lastLine, lock: lock),
      ];
      final locks = replaceLocksOf(
        markdown: source.markdown,
        whole: source.lock,
        locked: locked,
        searched: buildBookText(source.markdown).paragraphs,
      );
      expect(locks.leaves.keys, [1]);
      expect(locks.of(1)?.reason, ChapterLockReason.mathml);
      final done = replaceAll(
        source.markdown,
        'wolf',
        'fox',
        locked: _lockedOf(source),
      );
      expect(done.plan.refused, {0: ReplaceRefusal.locked});
      expect(
        writeChecked(source, done.text).xhtml,
        source.xhtml.replaceFirst('A wolf.', 'A fox.'),
      );
    });
  });

  group('in the edits of a book', () {
    const one = 'OEBPS/one.xhtml';
    const two = 'OEBPS/two.xhtml';
    late Directory dir;
    late EpubDrafts drafts;
    final sessions = <EpubEditSession>[];
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_replace_');
      drafts = EpubDrafts(() async => p.join(dir.path, 'device'));
      writeTestEpub(
        p.join(dir.path, 'novel.epub'),
        chapters: [
          (
            path: 'one.xhtml',
            body:
                '<h1>The wolf</h1><p>A <b>wo</b>lf, a wolf.</p>'
                '<p>The wolf in <math xmlns="http://www.w3.org/1998/Math/'
                'MathML"><mi>x</mi></math> stays.</p>',
          ),
          (path: 'two.xhtml', body: '<p>No animal.</p><p>A wolf.</p>'),
        ],
      );
    });
    tearDown(() async {
      for (final s in sessions) {
        s.dispose();
      }
      await Future.wait([for (final s in sessions) s.kept]);
      sessions.clear();
      dir.deleteSync(recursive: true);
    });

    EpubEditSession session({EpubDraft? draft}) {
      final session = EpubEditSession(
        path: p.join(dir.path, 'novel.epub'),
        root: dir.path,
        relativePath: 'novel.epub',
        chapters: const [one, two],
        cacheDir: p.join(dir.path, 'cache'),
        drafts: drafts,
        draft: draft,
      );
      sessions.add(session);
      return session;
    }

    /// Every hit of [find] in the book as the reader has it and [s] edits it.
    Future<List<ReplaceChoice>> choices(EpubEditSession s, String find) async {
      final document = readEpub(s.path, '', pictures: false);
      final chapters = await readReplaceChaptersInBackground(
        book: document.markdown,
        chapters: document.chapters,
        edited: {
          for (final MapEntry(:key, :value)
              in (s.draft?.chapters ?? const <String, DraftChapter>{}).entries)
            key: value.edited,
          for (final MapEntry(:key, :value) in s.opened.entries)
            key: value.text,
        },
      );
      final hits = await findToReplaceInBackground(chapters, find);
      return [
        for (var c = 0; c < chapters.length; c++)
          if (hits.firsts[c + 1] > hits.firsts[c])
            (
              file: chapters[c].file,
              searched: chapters[c].text.paragraphs,
              leaves: hits.leaves.sublist(hits.firsts[c], hits.firsts[c + 1]),
              starts: hits.starts.sublist(hits.firsts[c], hits.firsts[c + 1]),
              ends: hits.ends.sublist(hits.firsts[c], hits.firsts[c + 1]),
            ),
      ];
    }

    test('goes in the draft, and says what it left and why', () async {
      final s = session();
      var done = 0;
      final outcome = await replaceInBook(
        s,
        await choices(s, 'wolf'),
        'fox',
        onProgress: (chapters) => done = chapters,
      );
      expect(done, 2);
      expect(outcome.replaced, 4);
      expect(outcome.refused, {ReplaceRefusal.locked: 1});
      expect(outcome.places.keys, [one, two]);
      final first = s.chapter(one)!;
      expect(first.buffer.lineAt(outcome.places[one]!), '# The fox');
      expect(first.text, contains('A **fox**, a fox.'));
      expect(first.text, contains('The wolf in '));
      expect(s.changedParagraphs, 3);
      // It is in the draft kept: another session finds it.
      final kept = await drafts.read(dir.path, 'novel.epub');
      final again = session(draft: kept);
      expect((await again.open(two)).text, contains('A fox.'));
      expect(await choices(again, 'fox'), hasLength(2));
    });

    test('is one step of each chapter, undone at once', () async {
      final s = session();
      final before = (await s.open(one)).text;
      await replaceInBook(s, await choices(s, 'wolf'), 'fox');
      final editing = s.chapter(one)!;
      expect(editing.text, isNot(before));
      expect(editing.surface.undo(), isTrue);
      expect(editing.text, before);
      expect(editing.guard.blocks, hasLength(1));
      expect(editing.surface.undo(), isFalse);
      expect(editing.surface.redo(), isTrue);
      expect(editing.text, contains('a fox.'));
      await s.settle();
      expect(s.changedParagraphs, 3);
    });

    test('is of the text as it is edited', () async {
      final s = session();
      final editing = await s.open(two);
      editing.surface.replaceRange(0, 0, 'A wolf more. ');
      final outcome = await replaceInBook(s, await choices(s, 'wolf'), 'fox');
      expect(editing.text, startsWith('A fox more. No animal.'));
      expect(outcome.replaced, 5);
    });

    test('a paragraph written over meanwhile is left alone', () async {
      final s = session();
      final chosen = await choices(s, 'wolf');
      final editing = await s.open(two);
      final at = editing.text.indexOf('A wolf');
      editing.surface.replaceRange(at, at, 'Not ');
      final outcome = await replaceInBook(s, chosen, 'fox');
      expect(editing.text, contains('Not A wolf.'));
      expect(outcome.refused[ReplaceRefusal.changed], 1);
    });

    test('stopped, it changes nothing', () async {
      final s = session();
      var chapters = 0;
      final outcome = await replaceInBook(
        s,
        await choices(s, 'wolf'),
        'fox',
        onProgress: (done) => chapters = done,
        cancelled: () => chapters > 0,
      );
      expect(outcome.cancelled, isTrue);
      expect(s.chapter(one)!.isChanged, isFalse);
      expect(s.hasUnsavedChanges, isFalse);
    });

    test(
      'a chapter the book has no more is counted, the rest is made',
      () async {
        final s = session();
        final chosen = await choices(s, 'wolf');
        final outcome = await replaceInBook(s, [
          (
            file: 'OEBPS/gone.xhtml',
            searched: chosen.last.searched,
            leaves: chosen.last.leaves,
            starts: chosen.last.starts,
            ends: chosen.last.ends,
          ),
          chosen.last,
        ], 'fox');
        expect(outcome.replaced, 1);
        expect(outcome.refused, {ReplaceRefusal.unopened: 1});
      },
    );

    test('what is locked is known before', () async {
      final s = session();
      final chosen = await choices(s, 'wolf');
      final locks = await readReplaceLocks(
        path: s.path,
        file: one,
        searched: chosen.first.searched,
      );
      expect(locks!.whole, isNull);
      expect(locks.leaves.keys, [2]);
      expect(locks.of(2)?.reason, ChapterLockReason.mathml);
      final stamp = DiskStamp.of(s.path);
      File(s.path).writeAsBytesSync([1, 2, 3]);
      expect(
        await readReplaceLocks(
          path: s.path,
          file: one,
          searched: chosen.first.searched,
          expected: stamp,
        ),
        isNull,
      );
    });
  });

  // Whatever is replaced reads back as the words asked for, with the rest of
  // the chapter as it was. NIMAN_EDIT_SEQUENCES and NIMAN_EDIT_SEED run more.
  group('at random', () {
    final sequences =
        int.tryParse(Platform.environment['NIMAN_EDIT_SEQUENCES'] ?? '') ?? 80;
    final seed =
        int.tryParse(Platform.environment['NIMAN_EDIT_SEED'] ?? '') ?? 7;
    for (final style in ChapterStyle.values) {
      test('${style.name}: $sequences chapters', () {
        final failures = <String>[];
        var written = 0;
        var refused = 0;
        var asked = 0;
        var inNotes = 0;
        for (var n = 0; n < sequences; n++) {
          final rnd = Random(seed * 1000003 + style.index * 7919 + n);
          final source = chapterOf(generateChapter(rnd, style));
          final reading = ReplaceReading.of(source.markdown);
          if (reading.leaves.isEmpty) continue;
          final lines = source.markdown.split('\n');
          final notes = [
            for (final leaf in reading.leaves)
              if (lines[leaf.node.lines.first.line].startsWith('[^')) leaf,
          ];
          // One in three is of a note's words, where there is a note.
          final inNote = notes.isNotEmpty && n % 3 == 0;
          final among = inNote ? notes : reading.leaves;
          final leaf = among[rnd.nextInt(among.length)].text;
          final from = rnd.nextInt(leaf.length);
          final to = min(leaf.length, from + 1 + rnd.nextInt(12));
          final find = leaf.substring(from, to);
          if (find.trim().isEmpty || find.contains('\u00A0')) continue;
          final replacement = const [
            'x', 'due parole', '', ' ', '* a_b', '[c](d)', '1.', '-', '"q"', //
          ][rnd.nextInt(9)];
          final what = '#$n "$find" -> "$replacement"';
          final done = replaceAll(
            source.markdown,
            find,
            replacement,
            locked: _lockedOf(source),
          );
          asked += done.hits;
          refused += [
            for (final why in done.plan.refused.values)
              if (why != ReplaceRefusal.locked) why,
          ].length;
          expect(done.plan.replaced + done.plan.refused.length, done.hits);
          if (done.plan.replaced == 0) {
            expect(done.text, source.markdown);
            continue;
          }
          if (inNote) inNotes++;
          final wrong = _wrong(source.markdown, done, find, replacement);
          if (wrong != null) failures.add('$what: $wrong');
          try {
            final result = writeChecked(
              source,
              done.text,
              movedIds: {
                for (final m in RegExp('id="([^"]+)"').allMatches(source.xhtml))
                  m[1]!,
              },
            );
            if (result.changes.isNotEmpty) written++;
            // No link back is in the Markdown, and none is lost.
            expect(
              '&#8617;'.allMatches(result.xhtml).length,
              '&#8617;'.allMatches(source.xhtml).length,
            );
          } on ChapterWriteFailure catch (e) {
            // A paragraph changed almost whole is another paragraph to the
            // write-back: one taken out and one added, which a figure, a
            // definition list and bare text cannot have. The review says so.
            if (e.lock?.reason == ChapterLockReason.term ||
                e.reason == ChapterFailureReason.noPlace ||
                e.reason == ChapterFailureReason.runsMerge) {
              continue;
            }
            failures.add('$what: $e');
          } on TestFailure catch (e) {
            failures.add('$what: ${e.message}');
          }
        }
        expect(failures, isEmpty, reason: failures.take(5).join('\n---\n'));
        expect(written, greaterThan(sequences ~/ 3));
        // The other styles write their notes as paragraphs.
        if (style == ChapterStyle.clean) {
          expect(inNotes, greaterThan(sequences ~/ 10));
        }
        // The refusals are the exception.
        expect(refused, lessThan(asked ~/ 5));
      });
    }
  });
}

List<(int, int)> _lockedOf(EpubChapterSource source) => [
  for (final block in source.blocks)
    if (block.lock != null) (block.firstLine, block.lastLine),
];

String _oneSpace(String text) =>
    text.replaceAll(RegExp(r'[ \t\r\n]+'), ' ').trim();

/// What the replaced text says other than the searched one with the hits
/// replaced; null when nothing.
String? _wrong(
  String before,
  ({String text, ReplacePlan plan, int hits}) done,
  String find,
  String replacement,
) {
  final was = ReplaceReading.of(before);
  final now = ReplaceReading.of(done.text);
  if (was.shape != now.shape) return 'the blocks changed';
  if (was.leaves.length != now.leaves.length) return 'a paragraph went';
  final pattern = RegExp(RegExp.escape(find), caseSensitive: false);
  var hit = 0;
  for (var i = 0; i < was.leaves.length; i++) {
    final expected = was.leaves[i].text.replaceAllMapped(
      pattern,
      (match) => done.plan.refused.containsKey(hit++) ? match[0]! : replacement,
    );
    if (_oneSpace(expected) != _oneSpace(now.leaves[i].text)) {
      return 'expected "$expected", got "${now.leaves[i].text}"';
    }
  }
  return null;
}
