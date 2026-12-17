// The editor's previous and next change (#1535): the changed paragraphs of a
// chapter found from the lines the marks already compare, and the nearest
// chapter that has one when the chapter has no more.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/editing/changed_paragraphs.dart';
import 'package:niman/src/epub/editing/chapter_marks.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const String _one = 'OEBPS/one.xhtml';
const String _two = 'OEBPS/two.xhtml';
const String _three = 'OEBPS/three.xhtml';

ChangedParagraphs paragraphs(String text, Set<int> changed) {
  final lines = text.split('\n');
  return ChangedParagraphs(
    lineCount: lines.length,
    lineAt: (line) => lines[line],
    isChanged: changed.contains,
  );
}

void main() {
  group('the paragraphs found', () {
    // Paragraphs start at 0, 2 (two lines), 6 (two lines) and 9.
    const text = 'a\n\nb\nb2\n\n\nc\nd\n\ne';

    test('the first and the last changed one', () {
      final found = paragraphs(text, {0, 7, 9});
      expect(found.first, 0);
      expect(found.last, 9);
      expect(paragraphs(text, {3}).first, 2);
      expect(paragraphs(text, {3}).last, 2);
    });

    test('a paragraph is changed when any of its lines is', () {
      expect(paragraphs(text, {3}).first, 2);
      expect(paragraphs(text, {7}).first, 6);
    });

    test('the next one skips the paragraph the caret is in', () {
      final found = paragraphs(text, {0, 2, 7, 9});
      expect(found.after(0), 2);
      expect(found.after(2), 6);
      expect(found.after(3), 6);
      expect(found.after(6), 9);
      expect(found.after(9), isNull);
    });

    test('the next one from a blank line is the one after it', () {
      final found = paragraphs(text, {0, 2, 7});
      expect(found.after(1), 2);
      expect(found.after(5), 6);
    });

    test('the previous one skips the paragraph the caret is in', () {
      final found = paragraphs(text, {0, 2, 7, 9});
      expect(found.before(9), 6);
      expect(found.before(7), 2);
      expect(found.before(3), 0);
      expect(found.before(2), 0);
      expect(found.before(0), isNull);
    });

    test('the previous one from a blank line is the one before it', () {
      final found = paragraphs(text, {0, 2, 7});
      expect(found.before(8), 6);
      expect(found.before(5), 2);
    });

    test('with nothing changed there is none', () {
      final found = paragraphs(text, {});
      expect(found.first, isNull);
      expect(found.last, isNull);
      expect(found.after(0), isNull);
      expect(found.before(9), isNull);
    });
  });

  group('the lines the marks call changed', () {
    ChapterMarks marksOf(SourceBuffer buffer, String text) =>
        ChapterMarks(original: text.split('\n'), buffer: buffer);

    test('one with a word typed, one with a word taken out, a new one', () {
      const text = 'One two three.\n\nFour five six.\n\nSeven.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text);
      expect([
        for (var i = 0; i < buffer.lineCount; i++) marks.isChangedLine(i),
      ], everyElement(isFalse));
      marks.edited(buffer.replaceRange(4, 4, 'and '));
      expect(marks.isChangedLine(0), isTrue);
      // The words taken out leave nothing to colour, and the line is changed.
      final at = buffer.offsetAt(2, 4);
      marks.edited(buffer.replaceRange(at, at + 5, ''));
      expect(marks.changedIn(2), isEmpty);
      expect(marks.isChangedLine(2), isTrue);
      final end = buffer.text.length - 1;
      marks.edited(buffer.replaceRange(end, end, '\nEight.'));
      expect(marks.isChangedLine(buffer.lineCount - 2), isTrue);
      expect(marks.isChangedLine(1), isFalse);
      expect(marks.isChangedLine(4), isFalse);
    });

    test('a line written back as it was is not changed', () {
      const text = 'One two three.\n';
      final buffer = SourceBuffer.fromText(text);
      final marks = marksOf(buffer, text)
        ..edited(buffer.replaceRange(4, 8, ''));
      expect(marks.isChangedLine(0), isTrue);
      marks.edited(buffer.replaceRange(4, 4, 'two '));
      expect(marks.isChangedLine(0), isFalse);
    });
  });

  group('from chapter to chapter', () {
    late Directory dir;
    late EpubDrafts drafts;
    final sessions = <EpubEditSession>[];
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_edit_changes_');
      drafts = EpubDrafts(() async => p.join(dir.path, 'device'));
      writeTestEpub(
        p.join(dir.path, 'novel.epub'),
        chapters: [
          (
            path: 'one.xhtml',
            body:
                '<h1>Chapter one</h1><p>It begins here.</p>'
                '<p>It goes on.</p><p>It ends here.</p>',
          ),
          (path: 'two.xhtml', body: '<h1>Chapter two</h1><p>Second story.</p>'),
          (path: 'three.xhtml', body: '<h1>Chapter three</h1><p>Last.</p>'),
        ],
      );
    });
    tearDown(() async {
      await Future.wait([for (final s in sessions) s.kept]);
      sessions.clear();
      dir.deleteSync(recursive: true);
    });

    EpubEditSession session() {
      final s = EpubEditSession(
        path: p.join(dir.path, 'novel.epub'),
        root: dir.path,
        relativePath: 'novel.epub',
        chapters: const [_one, _two, _three],
        cacheDir: p.join(dir.path, 'cache'),
        drafts: drafts,
        rest: const Duration(milliseconds: 10),
      );
      sessions.add(s);
      return s;
    }

    /// Types [word] in front of the paragraph that holds [of].
    Future<int> type(EpubEditSession s, String file, String of) async {
      final editing = await s.open(file);
      final line = [
        for (var i = 0; i < editing.buffer.lineCount; i++)
          editing.buffer.lineAt(i),
      ].indexWhere((l) => l.contains(of));
      final at = editing.buffer.offsetOfLine(line);
      editing.surface.replaceRange(at, at, 'Really. ');
      return line;
    }

    test('within the chapter, then into the next that has changes', () async {
      final s = session();
      final first = await type(s, _one, 'It begins');
      final last = await type(s, _one, 'It ends');
      final other = await type(s, _three, 'Last');
      await s.settle();
      expect(s.changedChapters, [_one, _three]);

      expect(await s.changeFrom(_one, 0, forward: true), (
        file: _one,
        line: first,
      ));
      expect(await s.changeFrom(_one, first, forward: true), (
        file: _one,
        line: last,
      ));
      // Past the last of chapter one: chapter two has none, chapter three has.
      expect(await s.changeFrom(_one, last, forward: true), (
        file: _three,
        line: other,
      ));
      // Past the last of the book: round to the first.
      expect(await s.changeFrom(_three, other, forward: true), (
        file: _one,
        line: first,
      ));
      s.dispose();
    });

    test('backwards, the last change of the one before, and round', () async {
      final s = session();
      final first = await type(s, _one, 'It begins');
      final last = await type(s, _one, 'It ends');
      final other = await type(s, _three, 'Last');
      await s.settle();

      expect(await s.changeFrom(_three, other, forward: false), (
        file: _one,
        line: last,
      ));
      expect(await s.changeFrom(_one, last, forward: false), (
        file: _one,
        line: first,
      ));
      expect(await s.changeFrom(_one, first, forward: false), (
        file: _three,
        line: other,
      ));
      s.dispose();
    });

    test('a chapter alone round to its own first and last', () async {
      final s = session();
      final line = await type(s, _two, 'Second');
      await s.settle();
      expect(await s.changeFrom(_two, line, forward: true), (
        file: _two,
        line: line,
      ));
      expect(await s.changeFrom(_two, line, forward: false), (
        file: _two,
        line: line,
      ));
      s.dispose();
    });

    test('a chapter that only lost a paragraph has nothing to show', () async {
      final s = session();
      final editing = await s.open(_one);
      final text = editing.buffer.text;
      final from = text.indexOf('It goes on.');
      editing.surface.replaceRange(from, from + 'It goes on.\n\n'.length, '');
      await s.settle();
      expect(s.changedParagraphs, 1);
      expect(await s.changeFrom(_one, 0, forward: true), isNull);
      s.dispose();
    });
  });
}
