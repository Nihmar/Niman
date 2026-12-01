// The find bar's options (#1394): a regular expression, whole words, the
// selection as the range, and the case a replacement keeps — what they find,
// what Replace and Replace all do with them, and what is kept on the device.
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// A find over [text], with no view: the controller edits the buffer itself,
/// and hears of the edits as the pane tells it.
(SourceFindController, MarkdownSurfaceController) _find(
  String text, {
  String Function()? remembered,
  void Function(String)? onOptionsChanged,
}) {
  final surface = MarkdownSurfaceController(SourceBuffer.fromText(text));
  final find = SourceFindController(
    surface: () => surface,
    remembered: remembered,
    onOptionsChanged: onOptionsChanged,
  );
  surface.onChanged = find.noteEdited;
  addTearDown(find.dispose);
  return (find, surface);
}

void _type(SourceFindController find, String query) {
  find.findInput.text = query;
  find.search();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('regular expression', () {
    test('finds what the pattern matches, by case when asked', () {
      final (find, _) = _find('a1 b22 C333\nd4444');
      find
        ..open()
        ..toggleRegex();
      _type(find, r'[a-z]\d+');
      expect(find.matchCount, 4);
      find.toggleCaseSensitive();
      expect(find.matchCount, 3);
      _type(find, r'[A-Z]\d+');
      expect(find.matchCount, 1);
    });

    test('an invalid pattern is a state of the bar, not an exception', () {
      final (find, surface) = _find('a(b');
      find
        ..open()
        ..toggleRegex();
      _type(find, 'a(');
      expect(find.queryError, isNotNull);
      expect(find.matchCount, 0);
      expect(find.matchIndex, -1);
      // The bar does nothing on it.
      find
        ..nextMatch()
        ..replaceMatch()
        ..replaceAllMatches();
      expect(surface.buffer.text, 'a(b');
      // And the pattern that was mended is found again.
      _type(find, r'a\(');
      expect(find.queryError, isNull);
      expect(find.matchCount, 1);
      // The same text is no error as a plain query.
      find.toggleRegex();
      _type(find, 'a(');
      expect(find.queryError, isNull);
      expect(find.matchCount, 1);
    });

    test('Replace puts the groups in, and moves on', () {
      final (find, surface) = _find('ab-cd ef-gh');
      find
        ..open()
        ..toggleRegex()
        ..replaceInput.text = r'$2-$1';
      _type(find, r'(\w+)-(\w+)');
      expect(find.matchCount, 2);
      find.replaceMatch();
      expect(surface.buffer.text, 'cd-ab ef-gh');
      expect(find.matchCount, 2);
      expect(find.matchIndex, 1);
      find.replaceMatch();
      expect(surface.buffer.text, 'cd-ab gh-ef');
    });

    test('Replace all puts each match its own groups in, as one undo step', () {
      final (find, surface) = _find('x=1\ny=22\nz=333');
      find
        ..open()
        ..toggleRegex()
        ..replaceInput.text = r'$<value> is $<name>';
      _type(find, r'(?<name>\w)=(?<value>\d+)');
      find.replaceAllMatches();
      expect(surface.buffer.text, '1 is x\n22 is y\n333 is z');
      expect(surface.undo(), isTrue);
      expect(surface.buffer.text, 'x=1\ny=22\nz=333');
      expect(surface.undo(), isFalse, reason: 'one step');
    });

    test(
      'a match that matches nothing is written at: ^ prefixes every line',
      () {
        final (find, surface) = _find('one\ntwo\n\nfour');
        find
          ..open()
          ..toggleRegex()
          ..replaceInput.text = '> ';
        _type(find, '^');
        expect(find.matchCount, 4);
        find.replaceAllMatches();
        expect(surface.buffer.text, '> one\n> two\n> \n> four');
        expect(surface.undo(), isTrue);
        expect(surface.buffer.text, 'one\ntwo\n\nfour');
      },
    );

    test(
      'Replace of a match that matches nothing keeps the others in step',
      () {
        final (find, surface) = _find('a\n\nb');
        find
          ..open()
          ..toggleRegex()
          ..replaceInput.text = '-';
        _type(find, '^');
        expect(find.matchCount, 3);
        find
          ..replaceMatch()
          ..replaceMatch()
          ..replaceMatch();
        expect(surface.buffer.text, '-a\n-\n-b');
      },
    );

    test(r'$ in the replacement of a plain search is only text', () {
      final (find, surface) = _find('a b');
      find
        ..open()
        ..replaceInput.text = r'$1$&';
      _type(find, 'a');
      find.replaceAllMatches();
      expect(surface.buffer.text, r'$1$& b');
    });

    test('a long note is searched in slices, and found whole', () {
      final text = [
        for (var i = 0; i < 60000; i++) 'foo line $i has a bar and more words',
      ].join('\n');
      final (find, _) = _find(text);
      fakeAsync((async) {
        find
          ..open()
          ..toggleRegex();
        _type(find, r'foo line \d+');
        async.elapse(const Duration(seconds: 5));
        expect(find.matchCount, 60000);
      });
    });
  });

  group('whole word', () {
    test('narrows a query to the words it spells', () {
      final (find, _) = _find('cat concat cats cat');
      find.open();
      _type(find, 'cat');
      expect(find.matchCount, 4);
      find.toggleWholeWord();
      expect(find.matchCount, 2);
      expect(find.wholeWord, isTrue);
    });

    test('combines with a pattern and Replace all', () {
      final (find, surface) = _find('car cart scar car');
      find
        ..open()
        ..toggleRegex()
        ..toggleWholeWord()
        ..replaceInput.text = 'bus';
      _type(find, 'c?ar');
      expect(find.matchCount, 2);
      find.replaceAllMatches();
      expect(surface.buffer.text, 'bus cart scar bus');
    });
  });

  group('in selection', () {
    const note = 'foo 1\nfoo 2\nfoo 3\nfoo 4\nfoo 5';

    /// Opens the bar over lines 2 and 3 selected.
    (SourceFindController, MarkdownSurfaceController) openOverMiddle() {
      final (find, surface) = _find(note);
      surface.select(const SelectionModel(anchor: 6, extent: 17));
      find.open();
      return (find, surface);
    }

    test('a selection over several lines is the range, as the bar opens', () {
      final (find, _) = openOverMiddle();
      expect(find.inSelection, isTrue);
      _type(find, 'foo');
      expect(find.matchCount, 2);
      expect(find.matchIndex, 0);
    });

    test('a selection of one line is the query, not the range', () {
      final (find, surface) = _find(note);
      surface.select(const SelectionModel(anchor: 0, extent: 3));
      find.open();
      expect(find.inSelection, isFalse);
      expect(find.findInput.text, 'foo');
      expect(find.matchCount, 5);
    });

    test('toggled on takes the selection as it is, and off lets go of it', () {
      final (find, surface) = _find(note);
      find.open();
      _type(find, 'foo');
      expect(find.matchCount, 5);
      // No selection, no range.
      surface.select(const SelectionModel.at(3));
      find.toggleInSelection();
      expect(find.inSelection, isFalse);
      surface.select(const SelectionModel(anchor: 12, extent: 24));
      find.toggleInSelection();
      expect(find.inSelection, isTrue);
      expect(find.matchCount, 2);
      find.toggleInSelection();
      expect(find.inSelection, isFalse);
      expect(find.matchCount, 5);
    });

    test('the match the bar selected is not a range', () {
      final (find, _) = _find(note);
      find.open();
      _type(find, 'foo');
      expect(find.matchIndex, 0);
      find.toggleInSelection();
      expect(find.inSelection, isFalse, reason: 'the selection is a match');
    });

    test('a match half in the range is not in it', () {
      final (find, surface) = _find('abcabc');
      find.open();
      surface.select(const SelectionModel(anchor: 1, extent: 5));
      find.toggleInSelection();
      _type(find, 'abc');
      expect(find.matchCount, 0);
      _type(find, 'bca');
      expect(find.matchCount, 1);
    });

    test('Replace all changes only what is in the range', () {
      final (find, surface) = openOverMiddle();
      find.replaceInput.text = 'bar';
      _type(find, 'foo');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'foo 1\nbar 2\nbar 3\nfoo 4\nfoo 5');
      // The range is what it was, with what replaced the matches in it.
      expect(find.inSelection, isTrue);
      expect(find.matchCount, 0);
      _type(find, 'bar');
      expect(find.matchCount, 2);
    });

    test('Replace changes one, and the rest of the range stays the range', () {
      final (find, surface) = openOverMiddle();
      find.replaceInput.text = 'bar baz';
      _type(find, 'foo');
      find.replaceMatch();
      expect(surface.buffer.text, 'foo 1\nbar baz 2\nfoo 3\nfoo 4\nfoo 5');
      expect(find.matchCount, 1);
      find.replaceMatch();
      expect(surface.buffer.text, 'foo 1\nbar baz 2\nbar baz 3\nfoo 4\nfoo 5');
      expect(find.matchCount, 0);
    });

    test('an edit before the range moves it, one after it does not', () {
      final (find, surface) = openOverMiddle();
      _type(find, 'foo');
      surface.replaceRange(0, 0, 'zero\n');
      find.nextMatch();
      expect(find.matchCount, 2);
      expect(surface.selection.start, 17, reason: 'the second match, moved');
      surface.replaceRange(
        surface.buffer.length,
        surface.buffer.length,
        '\nfoo',
      );
      find.nextMatch();
      expect(find.matchCount, 2);
    });

    test('text written in the range is in it', () {
      final (find, surface) = openOverMiddle();
      _type(find, 'foo');
      // At the start of line 2, and at the end of line 3.
      surface.replaceRange(6, 6, 'foo ');
      find.nextMatch();
      expect(find.matchCount, 3);
      surface.replaceRange(17 + 4, 17 + 4, ' foo');
      find.nextMatch();
      expect(find.matchCount, 4);
    });

    test(r'^ and $ are those of the lines the range holds', () {
      final (find, surface) = _find('a\nb\nc\nd');
      surface.select(const SelectionModel(anchor: 2, extent: 6));
      find
        ..open()
        ..toggleRegex()
        ..replaceInput.text = '> ';
      _type(find, '^');
      // The lines `b` and `c`, whole: the line after the range is not in it.
      expect(find.matchCount, 2);
      find.replaceAllMatches();
      expect(surface.buffer.text, 'a\n> b\n> c\nd');
    });

    test('closing the bar lets go of the range', () {
      final (find, surface) = openOverMiddle();
      find.close();
      expect(find.inSelection, isFalse);
      surface.select(const SelectionModel.at(0));
      find.open();
      expect(find.inSelection, isFalse);
    });

    test('the range is shown to the note', () {
      final (find, _) = openOverMiddle();
      expect(find.scopeWithin(0, 5), isNull);
      expect(find.scopeWithin(6, 11), (0, 5));
      expect(find.scopeWithin(0, 8), (6, 8));
      expect(find.scopeWithin(12, 17), (0, 5));
    });
  });

  group('preserve case', () {
    test('Replace all takes the case of each match', () {
      final (find, surface) = _find('Word WORD word wOrD');
      find
        ..open()
        ..togglePreserveCase()
        ..replaceInput.text = 'thing';
      _type(find, 'word');
      expect(find.matchCount, 4);
      find.replaceAllMatches();
      expect(surface.buffer.text, 'Thing THING thing thing');
    });

    test('Replace takes the case of the match it replaces', () {
      final (find, surface) = _find('Word WORD');
      find
        ..open()
        ..togglePreserveCase()
        ..replaceInput.text = 'thing';
      _type(find, 'word');
      find
        ..replaceMatch()
        ..replaceMatch();
      expect(surface.buffer.text, 'Thing THING');
    });

    test('off, the replacement is written as it is', () {
      final (find, surface) = _find('Word WORD');
      find
        ..open()
        ..replaceInput.text = 'thing';
      _type(find, 'word');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'thing thing');
    });

    test('works after the groups of a pattern are put in', () {
      final (find, surface) = _find('Hello WORLD');
      find
        ..open()
        ..toggleRegex()
        ..togglePreserveCase()
        ..replaceInput.text = r'x$1';
      _type(find, r'(w\w+)');
      find.replaceAllMatches();
      expect(surface.buffer.text, 'Hello XWORLD');
    });
  });

  group('kept on the device', () {
    test('what the device remembers is on as the bar opens', () {
      final (find, _) = _find('x', remembered: () => 'regex,word,preserve');
      expect(find.regex, isFalse);
      find.open();
      expect(find.regex, isTrue);
      expect(find.wholeWord, isTrue);
      expect(find.preserveCase, isTrue);
      expect(find.caseSensitive, isFalse);
    });

    test('a toggle is told to the device as it is flipped', () {
      final kept = <String>[];
      final (find, _) = _find('x', onOptionsChanged: kept.add);
      find
        ..open()
        ..toggleRegex()
        ..toggleCaseSensitive()
        ..togglePreserveCase()
        ..toggleRegex();
      expect(kept, <String>[
        'regex',
        'case,regex',
        'case,regex,preserve',
        'case,preserve',
      ]);
      expect(FindOptions.parse(kept.last).regex, isFalse);
    });

    test('the range is not kept: it is a range of one note', () {
      final kept = <String>[];
      final (find, surface) = _find('a\nb\nc', onOptionsChanged: kept.add);
      surface.select(const SelectionModel(anchor: 0, extent: 3));
      find.open();
      expect(find.inSelection, isTrue);
      expect(kept, isEmpty);
    });

    test('a note opened from a search result is found as written', () {
      final (find, _) = _find('a.c abc', remembered: () => 'case,regex,word');
      find
        ..open()
        ..openFinding(<String>['a.c']);
      expect(find.matchCount, 1);
      expect(find.regex, isFalse);
      expect(find.wholeWord, isFalse);
    });
  });
}
