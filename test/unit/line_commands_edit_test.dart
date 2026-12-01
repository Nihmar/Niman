// The line commands (#1391): move, duplicate, delete, insert and select lines
// over a buffer, each one replacement, held against a plain list of lines for
// the notes a person could write.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/line_delete_edit.dart';
import 'package:niman/src/markdown/edit/line_insert_edit.dart';
import 'package:niman/src/markdown/edit/line_move_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

import 'line_edit_support.dart';

String? _move(String marked, {required bool up, List<(int, int)>? folds}) =>
    pressMarked(
      marked,
      (buffer, selection) => moveLinesEdit(
        buffer,
        selection,
        up: up,
        folded: folds == null ? null : foldedRanges(folds),
      ),
    );

String? _copy(String marked, {required bool up, List<(int, int)>? folds}) =>
    pressMarked(
      marked,
      (buffer, selection) => duplicateLinesEdit(
        buffer,
        selection,
        up: up,
        folded: folds == null ? null : foldedRanges(folds),
      ),
    );

String? _delete(String marked, {List<(int, int)>? folds}) => pressMarked(
  marked,
  (buffer, selection) => deleteLinesEdit(
    buffer,
    selection,
    folded: folds == null ? null : foldedRanges(folds),
  ),
);

String? _insert(
  String marked, {
  required bool below,
  bool plain = true,
  List<(int, int)>? folds,
}) => pressMarked(
  marked,
  (buffer, selection) => insertLineEdit(
    buffer,
    selection,
    below: below,
    indentWidth: 2,
    plain: plain,
    folded: folds == null ? null : foldedRanges(folds),
  ),
);

String? _select(String marked) {
  final read = readMarked(marked);
  final buffer = SourceBuffer.fromText(read.text);
  final next = selectLineSelection(buffer, read.selection);
  return next == null ? null : markSelection(read.text, next);
}

void main() {
  group('move lines', () {
    test('a line goes down past the next one, the caret on it', () {
      expect(_move('a|1\nb\nc', up: false), 'b\na|1\nc');
    });

    test('a line goes up past the one above', () {
      expect(_move('a\nb|1\nc', up: true), 'b|1\na\nc');
    });

    test('the lines a selection touches go together, the selection kept', () {
      expect(_move('a\n|b\nc|\nd', up: true), '|b\nc|\na\nd');
      expect(_move('a\n|b\nc|\nd', up: false), 'a\nd\n|b\nc|');
    });

    test('a selection that ends at the start of a line leaves that line', () {
      expect(_move('|a\nb\n|c\nd', up: false), 'c\n|a\nb\n|d');
      expect(_move('x\n|a\nb\n|c\nd', up: true), '|a\nb\n|x\nc\nd');
    });

    test('nothing moves past the ends of the note', () {
      expect(_move('|a\nb', up: true), isNull);
      expect(_move('a\n|b', up: false), isNull);
    });

    test('the last line without a break stays the last, without one', () {
      expect(_move('a\n|b\nc', up: false), 'a\nc\n|b');
      expect(_move('a\nb\n|c', up: true), 'a\n|c\nb');
      expect(_move('|a\nb', up: false), 'b\n|a');
    });

    test('a note that ends with a break keeps it', () {
      expect(_move('|a\nb\n', up: false), 'b\n|a\n');
      expect(_move('a\n|b\n', up: false), 'a\n\n|b');
    });

    test('CRLF notes keep their breaks', () {
      expect(_move('a|\r\nb\r\nc', up: false), 'b\r\na|\r\nc');
      expect(_move('a\r\nb\r\n|c', up: true), 'a\r\n|c\r\nb');
    });

    test('a note with mixed breaks keeps each break where it was', () {
      expect(_move('|a\r\nb\nc', up: false), 'b\r\n|a\nc');
    });

    test('a column stays, clamped to the line it lands on', () {
      expect(_move('abcd|\nxy', up: false), 'xy\nabcd|');
      expect(_move('xy\nab|cd', up: true), 'ab|cd\nxy');
    });

    test('a folded section above is passed whole', () {
      // Lines 1 and 2 are hidden under the heading on line 0.
      expect(
        _move('# h\nx\ny\n|z', up: true, folds: [(1, 3)]),
        '|z\n# h\nx\ny',
      );
    });

    test('a folded section below is passed whole', () {
      expect(
        _move('|z\n# h\nx\ny\nw', up: false, folds: [(2, 4)]),
        '# h\nx\ny\n|z\nw',
      );
    });

    test('a folded heading moves with its section', () {
      expect(
        _move('a\n|# h\nx\ny\nb', up: false, folds: [(2, 4)]),
        'a\nb\n|# h\nx\ny',
      );
      expect(
        _move('a\nb\n|# h\nx\ny', up: true, folds: [(3, 5)]),
        'a\n|# h\nx\ny\nb',
      );
    });
  });

  group('duplicate lines', () {
    test('down: the copy goes below and takes the selection', () {
      expect(_copy('a|1\nb', up: false), 'a1\na|1\nb');
      expect(_copy('|a\nb|\nc', up: false), 'a\nb\n|a\nb|\nc');
    });

    test('up: the copy goes above and keeps the selection', () {
      expect(_copy('a|1\nb', up: true), 'a|1\na1\nb');
      expect(_copy('x\n|a\nb|\nc', up: true), 'x\n|a\nb|\na\nb\nc');
    });

    test("the last line without a break gets the note's", () {
      expect(_copy('a\nb|', up: false), 'a\nb\nb|');
      expect(_copy('a\nb|', up: true), 'a\nb|\nb');
      expect(_copy('a|\r\nb', up: false), 'a\r\na|\r\nb');
    });

    test('a selection that ends at the start of a line leaves that line', () {
      expect(_copy('|a\nb\n|c', up: false), 'a\nb\n|a\nb\n|c');
    });

    test('a folded heading is copied with its section', () {
      expect(
        _copy('|# h\nx\ny\nz', up: false, folds: [(1, 3)]),
        '# h\nx\ny\n|# h\nx\ny\nz',
      );
    });
  });

  group('delete lines', () {
    test('the line goes, the caret on the line that took its place', () {
      expect(_delete('a\nb|c\nd'), 'a\nd|');
      expect(_delete('a\n|bc\nd'), 'a\n|d');
    });

    test('the caret keeps its column, clamped', () {
      expect(_delete('a\nbcd|\nxy'), 'a\nxy|');
      expect(_delete('a\nb|\nxyz'), 'a\nx|yz');
    });

    test('the last line takes the break before it with it', () {
      expect(_delete('a\nb|'), 'a|');
      expect(_delete('a\nb\n|'), 'a\n|b');
    });

    test('every line a selection touches goes', () {
      expect(_delete('a\n|b\nc|\nd'), 'a\nd|');
    });

    test('a selection that ends at the start of a line leaves that line', () {
      expect(_delete('|a\nb\n|c'), '|c');
    });

    test('the only line leaves an empty note', () {
      expect(_delete('ab|'), '|');
      expect(_delete('|'), isNull);
    });

    test('a folded heading goes with its section', () {
      expect(_delete('|# h\nx\ny\nz', folds: [(1, 3)]), '|z');
    });

    test('CRLF notes lose whole breaks', () {
      expect(_delete('a\r\nb|\r\nc'), 'a\r\nc|');
      expect(_delete('a\r\nb|'), 'a|');
    });
  });

  group('insert a line', () {
    test('below a plain line, the caret on the new line', () {
      expect(_insert('a|b\nc', below: true), 'ab\n|\nc');
    });

    test('above a plain line', () {
      expect(_insert('a|b\nc', below: false), '|\nab\nc');
      expect(_insert('x\na|b', below: false), 'x\n|\nab');
    });

    test('a list item starts the next one with its marker', () {
      expect(_insert('- a|b\n- c', below: true), '- ab\n- |\n- c');
      expect(_insert('- [x] a|', below: true), '- [x] a\n- [ ] |');
      expect(_insert('> a|', below: true), '> a\n> |');
    });

    test('above a list item, the new item has the same marker', () {
      expect(_insert('- a|', below: false), '- |\n- a');
      expect(_insert('> - a|', below: false), '> - |\n> - a');
    });

    test('an empty item goes on rather than ending the list', () {
      expect(_insert('- a\n- |', below: true), '- a\n- \n- |');
    });

    test('a numbered list is renumbered as Enter does', () {
      expect(_insert('1. a|\n2. b', below: true), '1. a\n2. |\n3. b');
      expect(_insert('1. a\n2. b|', below: false), '1. a\n2. |\n3. b');
    });

    test('code gets an empty line', () {
      expect(_insert('- a|', below: true, plain: false), '- a\n|');
      expect(_insert('- a|', below: false, plain: false), '|\n- a');
    });

    test('CRLF notes get CRLF breaks', () {
      expect(_insert('a|\r\nb', below: true), 'a\r\n|\r\nb');
      expect(_insert('a|\r\nb', below: false), '|\r\na\r\nb');
    });

    test('below the last line, which has no break', () {
      expect(_insert('a|', below: true), 'a\n|');
    });

    test('below the lines a selection touches', () {
      expect(_insert('|a\nb|\nc', below: true), 'a\nb\n|\nc');
      expect(_insert('a\n|b\nc|', below: false), 'a\n|\nb\nc');
    });

    test('below a folded heading is below its section', () {
      expect(
        _insert('# h|\nx\ny\nz', below: true, folds: [(1, 3)]),
        '# h\nx\ny\n|\nz',
      );
    });
  });

  group('select a line', () {
    test('the line and its break', () {
      expect(_select('a\nb|c\nd'), 'a\n|bc\n|d');
    });

    test('the same press again takes one line more', () {
      expect(_select('a\n|bc\n|d\ne'), 'a\n|bc\nd\n|e');
    });

    test('a selection of several lines grows to whole lines', () {
      expect(_select('a|b\nc|d\ne'), '|ab\ncd\n|e');
    });

    test('the last line has no break to take', () {
      expect(_select('a\nb|'), 'a\n|b|');
      expect(_select('a\n|b|'), isNull);
    });

    test('a note of one line', () {
      expect(_select('a|b'), '|ab|');
    });
  });

  group('held against a plain list of lines', () {
    final random = Random(1391);

    List<String> model(List<String> lines, int first, int last, String how) {
      final out = [...lines];
      switch (how) {
        case 'up':
          if (first == 0) return out;
          out.insert(last, out.removeAt(first - 1));
        case 'down':
          if (last == out.length - 1) return out;
          out.insert(first, out.removeAt(last + 1));
        case 'copyUp':
          out.insertAll(first, lines.sublist(first, last + 1));
        case 'copyDown':
          out.insertAll(last + 1, lines.sublist(first, last + 1));
        case 'delete':
          out.removeRange(first, last + 1);
      }
      return out;
    }

    for (var round = 0; round < 200; round++) {
      test('round $round', () {
        final lines = [
          for (var i = 0; i < 2 + random.nextInt(7); i++)
            'l${random.nextInt(100)}',
        ];
        final note = lines.join('\n');
        final first = random.nextInt(lines.length);
        final last = first + random.nextInt(lines.length - first);
        final buffer = SourceBuffer.fromText(note);
        final selection = SelectionModel(
          anchor: buffer.offsetOfLine(first),
          extent: buffer.offsetOfLine(last) + buffer.lineLengthAt(last),
        );
        for (final (how, edit) in [
          ('up', moveLinesEdit(buffer, selection, up: true)),
          ('down', moveLinesEdit(buffer, selection, up: false)),
          ('copyUp', duplicateLinesEdit(buffer, selection, up: true)),
          ('copyDown', duplicateLinesEdit(buffer, selection, up: false)),
          ('delete', deleteLinesEdit(buffer, selection)),
        ]) {
          final expected = model(lines, first, last, how);
          if (edit == null) {
            expect(expected, lines, reason: how);
            continue;
          }
          final copy = SourceBuffer.fromText(note)
            ..replaceRange(
              edit.start,
              edit.end,
              edit.text,
              verbatim: edit.verbatim,
            );
          expect(
            copy.text,
            expected.join('\n'),
            reason: '$how on $first..$last of ${lines.length}',
          );
        }
      });
    }
  });

  test('a huge note is edited by reading the lines it touches', () {
    final buffer = SourceBuffer.fromText(
      List<String>.generate(300000, (line) => 'line $line').join('\n'),
    );
    final selection = SelectionModel.at(buffer.offsetOfLine(150000) + 2);
    final move = moveLinesEdit(buffer, selection, up: false)!;
    expect(move.text, '1\nline 150000');
    final copy = duplicateLinesEdit(buffer, selection, up: false);
    expect(copy.text, '\nline 150000');
    final delete = deleteLinesEdit(buffer, selection)!;
    expect(delete.end - delete.start, 'line 150000\n'.length);
    final insert = insertLineEdit(
      buffer,
      selection,
      below: true,
      indentWidth: 2,
    )!;
    expect(insert.text, '\n');
    expect(
      selectLineSelection(buffer, selection)!.extent,
      buffer.offsetOfLine(150001),
    );
  });
}
