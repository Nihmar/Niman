// Find and replace over line breaks (#1468): a line break pasted into the
// query, or `\n` in a regular expression, matches across lines; the note is
// read in windows of lines, never joined whole.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

(SourceFindController, MarkdownSurfaceController) _find(String text) {
  final surface = MarkdownSurfaceController(SourceBuffer.fromText(text));
  final find = SourceFindController(surface: () => surface);
  addTearDown(find.dispose);
  return (find, surface);
}

void _type(SourceFindController find, String query) {
  find.findInput.text = query;
  find.search();
}

/// The window a note is read in, as the matcher has it by default.
const int _wholeNote = 1048576;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('which queries run over line breaks', () {
    test('a written line break does, in either mode', () {
      expect(FindMatcher('a\nb', const FindOptions()).multiline, isTrue);
      expect(FindMatcher('a\r\nb', const FindOptions()).multiline, isTrue);
      expect(
        FindMatcher('a\nb', const FindOptions(regex: true)).multiline,
        isTrue,
      );
    });

    test(r'\n and \r do, in a regular expression only', () {
      const regex = FindOptions(regex: true);
      expect(FindMatcher(r'a\nb', regex).multiline, isTrue);
      expect(FindMatcher(r'[\r\n]+', regex).multiline, isTrue);
      expect(FindMatcher(r'a\\nb', regex).multiline, isFalse);
      expect(FindMatcher(r'a\nb', const FindOptions()).multiline, isFalse);
      expect(FindMatcher('a.*b', regex).multiline, isFalse);
    });
  });

  group('the matches', () {
    test('a literal query with a line break finds it across the lines', () {
      final (find, surface) = _find('one\ntwo\nthree\none\ntwo\n');
      find.open();
      _type(find, 'one\ntwo');
      expect(find.matchCount, 2);
      expect(surface.buffer.substring(0, 7), 'one\ntwo');
      expect(find.matchIndex, 0);
      find.nextMatch();
      expect(surface.selection.start, 14);
      expect(surface.selection.end, 21);
    });

    test(r'\n in a regular expression is a line break', () {
      final (find, _) = _find('a\nb\nc\n\nd\n');
      find
        ..open()
        ..toggleRegex();
      _type(find, r'\n\n');
      expect(find.matchCount, 1);
      _type(find, r'^b\nc$');
      expect(find.matchCount, 1);
      _type(find, r'\n');
      expect(find.matchCount, 5);
    });

    test('a note with CRLF line ends is searched as one with LF', () {
      final (find, surface) = _find('one\r\ntwo\r\nthree\r\n');
      find
        ..open()
        ..toggleRegex();
      _type(find, r'one\ntwo');
      expect(find.matchCount, 1);
      // The match is the two lines, the whole `\r\n` between them.
      expect(surface.selection.start, 0);
      expect(surface.selection.end, 8);
      expect(surface.buffer.substring(0, 8), 'one\r\ntwo');
      _type(find, 'one\ntwo');
    });

    test('a pasted CRLF line break reads as a line break', () {
      final (find, _) = _find('one\ntwo\n');
      find.open();
      _type(find, 'one\r\ntwo');
      expect(find.matchCount, 1);
    });

    test('whole words and case are kept over a line break', () {
      final (find, _) = _find('The Cat\nsat\ncatalog\nsat\n');
      find.open();
      _type(find, 'cat\nsat');
      expect(find.matchCount, 1);
      find.toggleCaseSensitive();
      expect(find.matchCount, 0);
      find
        ..toggleCaseSensitive()
        ..toggleWholeWord();
      expect(find.matchCount, 1);
      _type(find, 'cat\ncat');
      expect(find.matchCount, 0);
    });

    test('a search held to the selection finds only inside it', () {
      final (find, surface) = _find('a\nb\nxa\nb\na\nb\n');
      // Two lines selected: the bar holds the search to them as it opens.
      surface.select(const SelectionModel(anchor: 0, extent: 4));
      find.open();
      _type(find, 'a\nb');
      expect(find.matchCount, 1);
    });

    test('a match that reaches the end of a window is read whole', () async {
      FindMatcher.windowChars = 2000;
      addTearDown(() => FindMatcher.windowChars = _wholeNote);
      final body = List.filled(300, 'x' * 49).join('\n');
      final text = 'start\n$body\nend\nafter\n';
      final (find, surface) = _find(text);
      find
        ..open()
        ..toggleRegex();
      _type(find, r'start\n[\s\S]*');
      await pumpEventQueue();
      expect(find.matchCount, 1);
      expect(find.matchIndex, 0);
      find.nextMatch();
      expect(surface.selection.start, 0);
      expect(surface.selection.end, text.length);
    });

    test('matches on either side of a window boundary are all found', () async {
      FindMatcher.windowChars = 1000;
      addTearDown(() => FindMatcher.windowChars = _wholeNote);
      final text = [
        for (var i = 0; i < 400; i++) 'first ${'p' * 40}\nsecond $i\nother',
      ].join('\n');
      final (find, _) = _find(text);
      find
        ..open()
        ..toggleRegex();
      _type(find, r'first p+\nsecond \d+');
      await pumpEventQueue();
      expect(find.matchCount, 400);
    });

    test(
      'a pattern that wants the whole note returns, in capped windows',
      () async {
        FindMatcher.windowChars = 1000;
        FindMatcher.maxWindowChars = 8000;
        FindMatcher.largestWindow = 0;
        addTearDown(() {
          FindMatcher.windowChars = _wholeNote;
          FindMatcher.maxWindowChars = 8 * _wholeNote;
        });
        final text = 'x\n${'y' * 48}\n' * 4000;
        final (find, _) = _find(text);
        find
          ..open()
          ..toggleRegex();
        _type(find, r'x\n[\s\S]*');
        await pumpEventQueue(times: 2000);
        expect(
          FindMatcher.largestWindow,
          lessThan(8000 + 100),
          reason: 'no window past the cap, a line over',
        );
        expect(
          find.matchCount,
          lessThanOrEqualTo(1),
          reason: 'only the last window, which holds the rest of the note',
        );
      },
    );

    test('a match that fits under the cap is found though it grew', () async {
      FindMatcher.windowChars = 1000;
      FindMatcher.maxWindowChars = 64000;
      addTearDown(() {
        FindMatcher.windowChars = _wholeNote;
        FindMatcher.maxWindowChars = 8 * _wholeNote;
      });
      final body = List.filled(150, 'z' * 49).join('\n');
      final (find, _) = _find('start\n$body\nend\n');
      find
        ..open()
        ..toggleRegex();
      _type(find, r'start\n[\s\S]*');
      await pumpEventQueue(times: 500);
      expect(find.matchCount, 1);
    });

    test('a short note is read in one window, whatever the match', () async {
      final body = List.filled(3000, 'x' * 49).join('\n');
      final text = 'start\n$body\nend\nafter\n';
      final (find, _) = _find(text);
      find
        ..open()
        ..toggleRegex();
      _type(find, r'start\n[\s\S]*\nend');
      await pumpEventQueue();
      expect(find.matchCount, 1);
    });

    test('no match is found twice', () async {
      FindMatcher.windowChars = 500;
      addTearDown(() => FindMatcher.windowChars = _wholeNote);
      final text = List.filled(500, 'a\na\nb').join('\n');
      final (find, _) = _find(text);
      find.open();
      _type(find, 'a\nb');
      await pumpEventQueue();
      expect(find.matchCount, 500);
      _type(find, 'a\na');
      await pumpEventQueue();
      expect(find.matchCount, 500);
    });
  });

  group('replacing', () {
    test('Replace all joins lines', () {
      final (find, surface) = _find('one\ntwo\nthree\nfour\n');
      find
        ..open()
        ..toggleRegex();
      _type(find, r'(\w+)\n(\w+)');
      find.replaceInput.text = r'$1 $2';
      find.replaceAllMatches();
      expect(surface.buffer.text, 'one two\nthree four\n');
    });

    test('Replace one takes the next match as the current', () {
      final (find, surface) = _find('a\nb\nc\na\nb\n');
      find.open();
      _type(find, 'a\nb');
      find.replaceInput.text = 'X';
      find.replaceMatch();
      expect(surface.buffer.text, 'X\nc\na\nb\n');
      expect(find.matchCount, 1);
      find.replaceMatch();
      expect(surface.buffer.text, 'X\nc\nX\n');
    });

    test('a replacement with a line break splits the line', () {
      final (find, surface) = _find('a;b;c\n');
      find
        ..open()
        ..replaceInput.text = '\n';
      _type(find, ';');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'a\nb\nc\n');
    });

    test('Replace one with a line break keeps the matches after it', () {
      final (find, surface) = _find('a;b;c\n');
      find
        ..open()
        ..replaceInput.text = '\n';
      _type(find, ';');
      find.replaceMatch();
      expect(surface.buffer.text, 'a\nb;c\n');
      expect(find.matchCount, 1);
      find.replaceMatch();
      expect(surface.buffer.text, 'a\nb\nc\n');
    });

    test('a note with CRLF keeps its line ends', () {
      final (find, surface) = _find('a;b;c\r\nd\r\n');
      find
        ..open()
        ..replaceInput.text = '\n';
      _type(find, ';');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'a\r\nb\r\nc\r\nd\r\n');
      _type(find, 'c\nd');
      expect(find.matchCount, 1);
      find.replaceInput.text = 'x';
      find.replaceAllMatches();
      expect(surface.buffer.text, 'a\r\nb\r\nx\r\n');
    });

    test('Replace all is one undo step', () {
      final (find, surface) = _find('a\nb\na\nb\n');
      find
        ..open()
        ..replaceInput.text = 'X';
      _type(find, 'a\nb');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'X\nX\n');
      surface.undo();
      expect(surface.buffer.text, 'a\nb\na\nb\n');
    });
  });
}
