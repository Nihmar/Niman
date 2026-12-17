// A note's guard keeps lines from being edited (#1535): the buffer asks it
// before every edit, the blank lines round a locked block are guarded with
// it, and the guard follows the lines as the text above them changes.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/locked_lines.dart';
import 'package:niman/src/markdown/edit/edit_history.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

const ChapterLock _table = ChapterLock(ChapterLockReason.mergedCells);

const String _text =
    'first\n\nsecond\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\nlast\n';

({SourceBuffer buffer, LockedLines guard, List<ChapterLock> told}) _make() {
  final buffer = SourceBuffer.fromText(_text);
  final told = <ChapterLock>[];
  final guard = LockedLines(
    blocks: [(first: 4, last: 6, lock: _table)],
    isBlank: (line) => buffer.lineAt(line).isEmpty,
    lineCount: buffer.lineCount,
    onRefused: told.add,
  );
  buffer.guard = guard;
  return (buffer: buffer, guard: guard, told: told);
}

void main() {
  test('an edit in a free line is made, in a locked one is not', () {
    final (:buffer, :guard, :told) = _make();
    final free = buffer.insert(buffer.offsetOfLine(2), 'X');
    expect(free.refused, isFalse);
    expect(buffer.lineAt(2), 'Xsecond');
    final locked = buffer.insert(buffer.offsetOfLine(4) + 2, 'X');
    expect(locked.refused, isTrue);
    expect(buffer.lineAt(4), '| a | b |');
    expect(told, [_table]);
  });

  test('the edges of a locked block are guarded, the next block is free', () {
    final (:buffer, :guard, :told) = _make();
    // The end of the block's last line, and the blank lines round it.
    expect(buffer.insert(buffer.offsetOfLine(6) + 9, 'X').refused, isTrue);
    expect(buffer.insert(buffer.offsetOfLine(7), 'X').refused, isTrue);
    expect(buffer.insert(buffer.offsetOfLine(3), 'X').refused, isTrue);
    // A backspace at the start of the paragraph after joins it to the blank.
    final join = buffer.delete(
      buffer.offsetOfLine(8) - 1,
      buffer.offsetOfLine(8),
    );
    expect(join.refused, isTrue);
    // The paragraphs either side are free.
    expect(buffer.insert(buffer.offsetOfLine(8), 'X').refused, isFalse);
    expect(buffer.insert(buffer.offsetOfLine(2) + 6, 'X').refused, isFalse);
  });

  test('a deletion across a locked block is refused', () {
    final (:buffer, :guard, :told) = _make();
    final all = buffer.delete(0, buffer.length);
    expect(all.refused, isTrue);
    expect(buffer.text, _text);
  });

  test('the guard follows the lines when the text above grows or shrinks', () {
    final (:buffer, :guard, :told) = _make();
    buffer.insert(buffer.offsetOfLine(2), 'a\nb\n');
    expect(guard.lockOf(4), isNull);
    expect(guard.lockOf(6), _table);
    expect(guard.lockOf(8), _table);
    expect(guard.opensBlock(6), isTrue);
    expect(buffer.insert(buffer.offsetOfLine(6) + 1, 'X').refused, isTrue);
    buffer.delete(buffer.offsetOfLine(0), buffer.offsetOfLine(3));
    expect(guard.lockOf(3), _table);
    expect(buffer.lineAt(3), '| a | b |');
  });

  test('undo and redo of free edits go through', () {
    final (:buffer, :guard, :told) = _make();
    final history = EditHistory();
    final edit = buffer.insert(buffer.offsetOfLine(8), 'X');
    expect(edit.refused, isFalse);
    history.record(
      EditRecord(
        start: edit.start,
        inserted: 'X',
        selectionBefore: const SelectionModel.at(0),
        selectionAfter: const SelectionModel.at(0),
      ),
      alone: true,
    );
    expect(history.undo(buffer), isNotNull);
    expect(buffer.text, _text);
    expect(history.redo(buffer), isNotNull);
    expect(buffer.lineAt(8), 'Xlast');
  });

  test('a replacement whose changes are all free may span a locked block', () {
    final (:buffer, :guard, :told) = _make();
    final text = buffer.substring(0, buffer.length);
    final edit = buffer.replaceRange(
      0,
      buffer.length,
      text.replaceFirst('first', 'FIRST').replaceFirst('last', 'LAST'),
      verbatim: true,
      changes: [(0, 5), (buffer.length - 5, buffer.length - 1)],
    );
    expect(edit.refused, isFalse);
    expect(buffer.lineAt(0), 'FIRST');
    expect(buffer.lineAt(8), 'LAST');
  });

  test('a note with no guard is as free as ever', () {
    final buffer = SourceBuffer.fromText(_text);
    expect(buffer.insert(buffer.offsetOfLine(4), 'X').refused, isFalse);
    expect(buffer.allows(0, 3), isTrue);
  });
}
