// The line transforms (#1392): toggle comment, join lines, change case and sort
// lines over a buffer, each one replacement that reads only the lines it works
// on.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/case_edit.dart';
import 'package:niman/src/markdown/edit/comment_edit.dart';
import 'package:niman/src/markdown/edit/join_edit.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/sort_edit.dart';
import 'package:niman/src/markdown/source_buffer.dart';

import 'line_edit_support.dart';

String? _comment(String marked) => pressMarked(marked, toggleCommentEdit);

String? _join(String marked) => pressMarked(marked, joinLinesEdit);

String? _case(String marked, CaseChange change) => pressMarked(
  marked,
  (buffer, selection) => caseEdit(buffer, selection, change),
);

String? _sort(String marked, {bool descending = false}) => pressMarked(
  marked,
  (buffer, selection) =>
      sortLinesEdit(buffer, selection, descending: descending),
);

void main() {
  group('toggle comment', () {
    test('a caret comments its line, the caret staying on its letter', () {
      expect(_comment('a|b'), '<!-- a|b -->');
      expect(_comment('x\n  y|\nz'), 'x\n  <!-- y| -->\nz');
    });

    test('a caret in the indentation or past the end stays outside', () {
      expect(_comment('|  ab'), '|  <!-- ab -->');
      expect(_comment('ab  |'), '<!-- ab -->  |');
    });

    test('an empty line gets an empty comment, the caret inside', () {
      expect(_comment('|'), '<!-- | -->');
      expect(_comment('a\n|\nb'), 'a\n<!-- | -->\nb');
    });

    test('a selection is wrapped and stays selected', () {
      expect(_comment('a|bc|d'), 'a<!-- |bc| -->d');
      expect(_comment('|a\nb|'), '<!-- |a\nb| -->');
      expect(_comment('|a\r\nb|'), '<!-- |a\r\nb| -->');
    });

    test('a selection that ends at the start of a line leaves that line', () {
      expect(_comment('|a\nb\n|c'), '<!-- |a\nb| -->\nc');
    });

    test('a caret inside a comment takes it off', () {
      expect(_comment('<!-- a|b -->'), 'a|b');
      expect(_comment('x <!-- a|b --> y'), 'x a|b y');
      expect(_comment('<!--a|b-->'), 'a|b');
    });

    test('a comment that is the whole line comes off from any column', () {
      expect(_comment('<!-- x -->|'), 'x|');
      expect(_comment('|<!-- x -->'), '|x');
      expect(_comment('  <!-- x -->  |'), '  x|  ');
    });

    test('a selection that is a comment, or inside one, takes it off', () {
      expect(_comment('|<!-- x -->|'), '|x|');
      expect(_comment('<!-- |x| -->'), '|x|');
    });

    test('a comment over several lines comes off whole', () {
      expect(_comment('<!--\na|\n-->'), 'a|');
      expect(_comment('a\n<!--\nb\nc|\n-->\nd'), 'a\nb\nc|\nd');
      expect(_comment('<!-- a\nb|\nc -->'), 'a\nb|\nc');
    });

    test('a text that holds a closer is left alone', () {
      expect(_comment('a --> b|'), isNull);
      expect(_comment('|a --> b|'), isNull);
      expect(_comment('<!-- a --> b|'), isNull);
    });

    test("a comment far above is not the caret's", () {
      final text = '<!-- a\n${'\n' * 2100}b|';
      expect(_comment(text), isNotNull);
      expect(_comment(text)!.startsWith('<!-- a\n'), isTrue);
      expect(_comment(text)!.endsWith('<!-- b| -->'), isTrue);
    });
  });

  group('join lines', () {
    test('a caret joins its line and the next with one space', () {
      expect(_join('a|\nb'), 'a| b');
      expect(_join('a|\r\nb'), 'a| b');
      expect(_join('a|\nb\nc'), 'a| b\nc');
    });

    test('the selected lines are joined', () {
      expect(_join('|a\nb\nc|\nd'), 'a| b c\nd');
    });

    test('a selection that ends at the start of a line leaves that line', () {
      expect(_join('|a\nb\n|c'), 'a| b\nc');
    });

    test('the list marker, the task box and the quote marks are dropped', () {
      expect(_join('- a|\n- b\n- c'), '- a| b\n- c');
      expect(_join('- [ ] a|\n- [x] b'), '- [ ] a| b');
      expect(_join('1. a|\n2. b'), '1. a| b');
      expect(_join('> a|\n> b'), '> a| b');
      expect(_join('> - a|\n> - b'), '> - a| b');
      expect(_join('a|\n  b'), 'a| b');
    });

    test('spaces at the join are one space, an empty line adds none', () {
      expect(_join('a  |\n   b'), 'a| b');
      expect(_join('a|\n\nb'), 'a|\nb');
      expect(_join('|\nb'), '|b');
      expect(_join('a|\n- \nb'), 'a|\nb');
    });

    test('there is nothing to join below the last line', () {
      expect(_join('a\nb|'), isNull);
      expect(_join('a|'), isNull);
    });
  });

  group('change case', () {
    test('a selection', () {
      expect(_case('|abc def|', CaseChange.upper), '|ABC DEF|');
      expect(_case('|ABC Def|', CaseChange.lower), '|abc def|');
      expect(_case('|hELLO wORLD|', CaseChange.title), '|Hello World|');
    });

    test('the word at the caret, the caret staying on its letter', () {
      expect(_case('hel|lo world', CaseChange.upper), 'HEL|LO world');
      expect(_case('hello| world', CaseChange.upper), 'HELLO| world');
      expect(_case('hello |world', CaseChange.upper), 'hello |WORLD');
      expect(_case('a hel|LO b', CaseChange.title), 'a Hel|lo b');
    });

    test('no word at the caret, no change', () {
      expect(_case('a | b', CaseChange.upper), isNull);
      expect(_case('|', CaseChange.upper), isNull);
      expect(_case('AB|', CaseChange.upper), isNull);
    });

    test('a word is letters, digits and underscores', () {
      expect(_case('snake_ca|se x', CaseChange.title), 'Snake_ca|se x');
      expect(_case('2nd| x', CaseChange.title), isNull);
      expect(_case('2N|D x', CaseChange.title), '2n|d x');
      expect(_case("don'|t", CaseChange.title), "Don'|t");
      expect(_case("|don’t DON'T|", CaseChange.title), "|Don’t Don't|");
      expect(_case("don|'t", CaseChange.upper), "DON|'T");
    });

    test('a letter with its accent stays whole', () {
      expect(_case('|école|', CaseChange.title), '|École|');
      expect(_case('|école|', CaseChange.upper), '|ÉCOLE|');
    });

    test('letters with no other case are left as they are', () {
      expect(_case('|straße|', CaseChange.upper), '|STRAßE|');
      expect(_case('|漢字|', CaseChange.upper), isNull);
    });

    test('a backwards selection stays backwards', () {
      final read = readMarked('|ab|');
      final buffer = SourceBuffer.fromText(read.text);
      final edit = caseEdit(
        buffer,
        const SelectionModel(anchor: 2, extent: 0),
        CaseChange.upper,
      )!;
      expect(edit.selection, const SelectionModel(anchor: 2, extent: 0));
    });

    test('only what changes is replaced', () {
      final buffer = SourceBuffer.fromText('${'x' * 5000}ab${'y' * 5000}');
      final edit = caseEdit(
        buffer,
        const SelectionModel(anchor: 0, extent: 10002),
        CaseChange.upper,
      )!;
      expect(edit.text, '${'X' * 5000}AB${'Y' * 5000}');
    });
  });

  group('sort lines', () {
    test('ascending and descending', () {
      expect(_sort('|b\na\nc|'), '|a\nb\nc|');
      expect(_sort('|b\na\nc|', descending: true), '|c\nb\na|');
    });

    test('numbers as numbers, the rest without regard to case', () {
      expect(_sort('|10\n9\n100\n1,5|'), '|1,5\n9\n10\n100|');
      expect(_sort('|b\nA\nc\nB|'), '|A\nb\nB\nc|');
    });

    test('lines that tie keep the order they had', () {
      expect(_sort('|b\nB\na\nA|'), '|a\nA\nb\nB|');
      expect(_sort('|a\nA|'), isNull);
    });

    test('only the lines of the selection', () {
      expect(_sort('x\n|b\na|\nz'), 'x\n|a\nb|\nz');
      expect(_sort('|b\na\n|c'), '|a\nb|\nc');
    });

    test('the last line without a break stays the last, without one', () {
      expect(_sort('|b\na|'), '|a\nb|');
      expect(_sort('|b\r\na\r\n|c'), '|a\r\nb|\r\nc');
    });

    test('one line, or lines in order, are left as they are', () {
      expect(_sort('|a|'), isNull);
      expect(_sort('a|b\nc'), isNull);
      expect(_sort('|a\nb|'), isNull);
    });
  });

  group('the replacement a command makes', () {
    test('is cut down to what differs', () {
      final buffer = SourceBuffer.fromText('aaa\nbbb\nccc');
      final edit = lineReplacement(
        buffer,
        start: 0,
        end: buffer.length,
        text: 'aaa\nbXb\nccc',
        selection: const SelectionModel.at(0),
      )!;
      expect(edit.start, 5);
      expect(edit.end, 6);
      expect(edit.text, 'X');
      expect(
        lineReplacement(
          buffer,
          start: 0,
          end: buffer.length,
          text: buffer.text,
          selection: const SelectionModel.at(0),
        ),
        isNull,
      );
    });

    test('never cuts a CRLF or a surrogate pair in two', () {
      final buffer = SourceBuffer.fromText('a\r\nb\r\nc');
      final text = buffer.text;
      final edit = lineReplacement(
        buffer,
        start: 0,
        end: buffer.length,
        text: 'a\r\nX\r\nc',
        selection: const SelectionModel.at(0),
      )!;
      expect(text.substring(edit.start, edit.end), 'b');
      final cut = lineReplacement(
        buffer,
        start: 0,
        end: buffer.length,
        text: 'a\r\n\nb\r\nc',
        selection: const SelectionModel.at(0),
      )!;
      final copy = SourceBuffer.fromText(text)
        ..replaceRange(cut.start, cut.end, cut.text, verbatim: true);
      expect(copy.text, 'a\r\n\nb\r\nc');
      final emoji = SourceBuffer.fromText('\u{1F600}x');
      final swap = lineReplacement(
        emoji,
        start: 0,
        end: emoji.length,
        text: '\u{1F601}x',
        selection: const SelectionModel.at(0),
      )!;
      expect(swap.start, 0);
      expect(swap.end, 2);
    });
  });

  test('a huge note is worked on where the selection is', () {
    final buffer = SourceBuffer.fromText(
      List<String>.generate(300000, (line) => 'line $line').join('\n'),
    );
    final here = buffer.offsetOfLine(150000);
    final caret = SelectionModel.at(here + 2);
    expect(toggleCommentEdit(buffer, caret)!.text, '<!-- line 150000 -->');
    final join = joinLinesEdit(buffer, caret)!;
    expect(join.text, ' ');
    expect(join.end - join.start, 1, reason: 'the line break, nothing else');
    expect(caseEdit(buffer, caret, CaseChange.upper)!.text, 'LINE');
    final sorted = sortLinesEdit(
      buffer,
      SelectionModel(anchor: here, extent: buffer.offsetOfLine(150005)),
      descending: true,
    )!;
    buffer.replaceRange(sorted.start, sorted.end, sorted.text, verbatim: true);
    expect(buffer.lineAt(150000), 'line 150004');
    expect(buffer.lineAt(150004), 'line 150000');
    expect(buffer.lineAt(150005), 'line 150005');
  });
}
