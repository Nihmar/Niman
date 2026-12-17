// The editing of a book (#1535): a chapter opened on an isolate with its
// locked blocks, the words changed marked as they are typed, the draft kept
// and put back — on the book as it was, and on a book that changed since.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/chapter_marks.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const String _one = 'OEBPS/one.xhtml';
const String _two = 'OEBPS/two.xhtml';

void main() {
  late Directory dir;
  late EpubDrafts drafts;
  final sessions = <EpubEditSession>[];
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_edit_session_');
    drafts = EpubDrafts(() async => p.join(dir.path, 'device'));
  });
  tearDown(() async {
    // A session disposed still writes its draft, in the folder removed here.
    await Future.wait([for (final s in sessions) s.kept]);
    sessions.clear();
    dir.deleteSync(recursive: true);
  });

  File book({String third = 'It ends here.', String second = 'It goes on.'}) =>
      writeTestEpub(
        p.join(dir.path, 'novel.epub'),
        chapters: [
          (
            path: 'one.xhtml',
            body:
                '<h1>Chapter one</h1><p>It begins here.</p>'
                '<p>A <math xmlns="http://www.w3.org/1998/Math/MathML">'
                '<mi>x</mi></math> formula stays.</p>'
                '<p>$second</p><p>$third</p>',
          ),
          (path: 'two.xhtml', body: '<h1>Chapter two</h1><p>Second story.</p>'),
        ],
      );

  EpubEditSession session({DiskStamp? expected, EpubDraft? draft}) {
    final session = EpubEditSession(
      path: p.join(dir.path, 'novel.epub'),
      root: dir.path,
      relativePath: 'novel.epub',
      chapters: const [_one, _two],
      cacheDir: p.join(dir.path, 'cache'),
      drafts: drafts,
      draft: draft,
      expected: expected,
      rest: const Duration(milliseconds: 10),
    );
    sessions.add(session);
    return session;
  }

  group('a chapter opened', () {
    test('has its text, its locked block and its pictures read', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      expect(editing.text, contains('It begins here.'));
      final locked = [
        for (var i = 0; i < editing.buffer.lineCount; i++)
          if (editing.lockOf(i) != null) i,
      ];
      expect(locked, hasLength(1));
      expect(editing.buffer.lineAt(locked.single), contains('formula stays'));
      expect(editing.lockOf(locked.single)?.reason, ChapterLockReason.mathml);
      expect(s.stamp, isNotNull);
      expect(identical(await s.open(_one), editing), isTrue);
      s.dispose();
    });

    test(
      'its pictures are extracted, named as the chapter names them',
      () async {
        writeTestEpub(
          p.join(dir.path, 'novel.epub'),
          files: {
            'OEBPS/images/a.png': const [137, 80, 78, 71, 13, 10, 26, 10],
          },
          chapters: [
            (
              path: 'one.xhtml',
              body: '<p>Look:</p><p><img src="images/a.png" alt="A"/></p>',
            ),
            (path: 'two.xhtml', body: '<p>Two.</p>'),
          ],
        );
        final s = session();
        final editing = await s.open(_one);
        expect(editing.text, contains('![A](<images/a.png>)'));
        final file = editing.chapter.pictures['images/a.png'];
        expect(file, isNotNull);
        expect(File(file!).existsSync(), isTrue);
        expect(File(file).readAsBytesSync(), hasLength(8));
        s.dispose();
      },
    );

    test('the locked block cannot be edited, the rest can', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      final told = <ChapterLock>[];
      s.onRefused = told.add;
      final locked = editing.guard.blocks.single.first;
      editing.surface.replaceRange(
        editing.buffer.offsetOfLine(locked),
        editing.buffer.offsetOfLine(locked) + 2,
        'XX',
      );
      expect(editing.buffer.lineAt(locked), contains('formula'));
      expect(told, hasLength(1));
      final free = editing.buffer.text.indexOf('begins');
      editing.surface.replaceRange(free, free, 'really ');
      expect(editing.text, contains('It really begins here.'));
      s.dispose();
    });

    test('a book that is not the file expected is not opened', () async {
      book();
      final old = DiskStamp.of(p.join(dir.path, 'novel.epub'))!;
      book(third: 'It ends there, and for longer.');
      final s = session(expected: old);
      await expectLater(
        s.open(_one),
        throwsA(
          isA<ChapterOpenException>().having(
            (e) => e.failure,
            'failure',
            ChapterOpenFailure.bookChanged,
          ),
        ),
      );
      s.dispose();
    });

    test('a chapter the book lacks is unreadable', () async {
      book();
      final s = session();
      await expectLater(
        s.open('OEBPS/nope.xhtml'),
        throwsA(isA<ChapterOpenException>()),
      );
      s.dispose();
    });
  });

  group('the changes', () {
    test('are counted by paragraph, and settle into the draft', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      expect(s.changedParagraphs, 0);
      final at = editing.buffer.text.indexOf('goes');
      editing.surface.replaceRange(at, at, 'really ');
      await s.settle();
      expect(s.changedParagraphs, 1);
      final kept = await drafts.read(dir.path, 'novel.epub');
      expect(kept, isNotNull);
      expect(kept!.chapters[_one]?.edited, contains('really goes on'));
      expect(kept.chapters[_one]?.original, isNot(contains('really')));
      s.dispose();
    });

    test('edited back to what they were leave the draft', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      final at = editing.buffer.text.indexOf('goes');
      editing.surface.replaceRange(at, at, 'x');
      await s.settle();
      expect(await drafts.read(dir.path, 'novel.epub'), isNotNull);
      expect(editing.surface.undo(), isTrue);
      await s.settle();
      expect(s.changedParagraphs, 0);
      expect(await drafts.read(dir.path, 'novel.epub'), isNull);
      s.dispose();
    });

    test('several chapters go in one draft', () async {
      book();
      final s = session();
      final one = await s.open(_one);
      final two = await s.open(_two);
      one.surface.replaceRange(0, 0, 'Prologue. ');
      two.surface.replaceRange(
        two.buffer.text.indexOf('Second'),
        two.buffer.text.indexOf('Second'),
        'The ',
      );
      await s.settle();
      final kept = (await drafts.read(dir.path, 'novel.epub'))!;
      expect(kept.chapters.keys.toSet(), {_one, _two});
      expect(s.changedParagraphs, 2);
      s.dispose();
    });

    test('survive the app: a new session puts them back', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      final at = editing.buffer.text.indexOf('goes');
      editing.surface.replaceRange(at, at, 'really ');
      await s.settle();
      s.dispose();
      final kept = await drafts.read(dir.path, 'novel.epub');
      final again = session(draft: kept);
      final restored = await again.open(_one);
      expect(restored.text, contains('really goes on'));
      expect(restored.restored, isTrue);
      expect(again.changedParagraphs, 1);
      // The locked block is still guarded where it moved to.
      expect(restored.guard.blocks, hasLength(1));
      // And the changed words are the ones marked.
      final line = restored.buffer.text
          .split('\n')
          .indexWhere((l) => l.contains('really'));
      expect(restored.changedIn(line), isNotEmpty);
      again.dispose();
    });

    test('a book that changed meanwhile: the draft is applied again', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      final at = editing.buffer.text.indexOf('goes');
      editing.surface.replaceRange(at, at, 'really ');
      await s.settle();
      s.dispose();
      final kept = await drafts.read(dir.path, 'novel.epub');
      // A sync brings another copy: the last paragraph is different.
      book(third: 'It ends elsewhere.');
      final again = session(draft: kept);
      final restored = await again.open(_one);
      expect(restored.text, contains('really goes on'));
      expect(restored.text, contains('It ends elsewhere.'));
      expect(restored.unplaced, isEmpty);
      await again.settle();
      final after = (await drafts.read(dir.path, 'novel.epub'))!;
      expect(after.merged, isTrue);
      again.dispose();
    });

    test('a paragraph the book changed too is kept, and shown', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      final at = editing.buffer.text.indexOf('goes');
      editing.surface.replaceRange(at, at, 'really ');
      await s.settle();
      s.dispose();
      final kept = await drafts.read(dir.path, 'novel.epub');
      book(second: 'It carries on and on and on and on.');
      final again = session(draft: kept);
      final restored = await again.open(_one);
      expect(restored.text, contains('carries on'));
      expect(restored.unplaced.join(), contains('really goes on'));
      expect(again.unplacedParagraphs, 1);
      again.dismissUnplaced(_one, 0);
      expect(again.unplacedParagraphs, 0);
      again.dispose();
    });

    test('closed while they are counted, they are kept all the same', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      editing.surface.replaceRange(0, 0, 'X');
      // The count runs on an isolate: the session goes before it answers.
      final counting = s.settle();
      s.dispose();
      await s.kept;
      final kept = await drafts.read(dir.path, 'novel.epub');
      expect(kept!.chapters[_one]!.edited, startsWith('X'));
      final revision = drafts.revisionOf(dir.path, 'novel.epub');
      // And the count, once it answers, writes nothing more.
      await counting;
      await s.kept;
      expect(drafts.revisionOf(dir.path, 'novel.epub'), revision);
    });

    test('discarded, they are gone, and so is the draft', () async {
      book();
      final s = session();
      final editing = await s.open(_one);
      editing.surface.replaceRange(0, 0, 'X');
      await s.settle();
      await s.discard();
      expect(await drafts.read(dir.path, 'novel.epub'), isNull);
      expect(s.changedParagraphs, 0);
      s.dispose();
    });
  });

  group('the words changed', () {
    ChapterMarks marksOf(SourceBuffer buffer, String text) =>
        ChapterMarks(original: text.split('\n'), buffer: buffer);

    test('a word typed is marked, and only it', () {
      const text = 'One two three.\n\nFour five.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text);
      expect(marks.changedIn(0), isEmpty);
      marks.edited(buffer.replaceRange(4, 4, 'and '));
      expect(buffer.lineAt(0), 'One and two three.');
      expect(marks.changedIn(0), [(4, 7)]);
      expect(marks.changedIn(2), isEmpty);
    });

    test('a changed word is marked, a deleted one marks nothing', () {
      const text = 'One two three.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text)
        ..edited(buffer.replaceRange(4, 7, 'TWO'));
      expect(marks.changedIn(0), [(4, 7)]);
      marks.edited(buffer.replaceRange(4, 8, ''));
      expect(buffer.lineAt(0), 'One three.');
      expect(marks.changedIn(0), isEmpty);
    });

    test('a paragraph split: the second half is new, undone it is not', () {
      const text = 'One two three.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text)
        ..edited(buffer.replaceRange(7, 8, '\n\n'));
      expect(buffer.lineAt(0), 'One two');
      expect(marks.changedIn(0), isEmpty);
      expect(marks.changedIn(2), [(0, 6)]);
      marks.edited(buffer.replaceRange(7, 9, ' '));
      expect(buffer.lineAt(0), text.trimRight());
      expect(marks.changedIn(0), isEmpty);
    });

    test('lines moved by an edit above keep their marks', () {
      const text = 'One.\n\nTwo three.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text)
        ..edited(
          buffer.replaceRange(
            buffer.offsetOfLine(2) + 3,
            buffer.offsetOfLine(2) + 3,
            ' four',
          ),
        );
      expect(marks.changedIn(2), [(4, 8)]);
      marks.edited(buffer.replaceRange(0, 0, 'New.\n\n'));
      expect(marks.changedIn(4), [(4, 8)]);
      expect(marks.changedIn(0), [(0, 3)]);
    });

    test('a draft restored knows where each line came from', () {
      const text = 'A one.\n\nB two.\n\nC three.\n';
      const edited = 'A one.\n\nNew.\n\nB two, more.\n\nC three.\n';
      final origins = ChapterMarks.originsOf(text, edited);
      expect(origins[0], 0);
      expect(origins[2], -1);
      expect(origins[4], 2);
      expect(origins[6], 4);
    });
  });
}
