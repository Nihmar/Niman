// A rescan inside one big list item (#1497): the number of an ordered item
// counts on from the item before it, past what that holds, so a rescan may
// not stop in a list while the numbers after it could be wrong — and it may
// not read the rest of an item of a hundred thousand lines for every
// keystroke either. Bullet lists have no numbers to keep right and never
// give up a stopping place; an ordered list stops at its next item.
//
// What a run holds on every machine is the count of lines read again: the
// edit's own, not the item's. The time is printed, and the bar — a rescan
// within twice the same edit among flat items — is held under `NIMAN_PERF=1`.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// One top-level item, `head`, holding [nested] nested bullets, and a second
/// item after it.
String _note(String head, String next, int nested) {
  final note = StringBuffer('$head\n');
  for (var at = 0; at < nested; at++) {
    note.writeln('   - nested item $at, with **bold** and a [[link]]');
  }
  note.write('$next\n');
  return note.toString();
}

/// Types a character into line [line] of [buffer] and reads what the rescan
/// reads again: the lines it read, and how long it took.
({int lines, Duration time, int next}) _edit(
  SourceBuffer buffer,
  BlockScanner scanner,
  int line,
  int column,
) {
  final before = scanner.scannedLineTotal;
  final clock = Stopwatch()..start();
  final at = buffer.offsetOfLine(line) + column;
  scanner
    ..edited(buffer.replaceRange(at, at, 'x'))
    ..advance();
  clock.stop();
  var ordinal = 0;
  for (final block in scanner.index.blocks) {
    if (block.kind == BlockKind.listItem && block.listDepth == 0) {
      ordinal = block.listOrdinal;
    }
  }
  return (
    lines: scanner.scannedLineTotal - before,
    time: clock.elapsed,
    next: ordinal,
  );
}

/// The time of the same edit in a list of [lines] flat items, which every
/// stop was allowed in before: the bar a nested one is held to.
Duration _flat(int lines) {
  final text = List.generate(lines, (at) => '- item $at').join('\n');
  final buffer = SourceBuffer.fromText(text);
  final scanner = BlockScanner(buffer)..advance(buffer.lineCount);
  _edit(buffer, scanner, 1, 5);
  return _edit(buffer, scanner, 1, 5).time;
}

void main() {
  const nested = 100000;

  for (final (name, head, next, ordinal) in const [
    ('a bullet list', '- Project', '- Next', 0),
    ('an ordered list', '1. Project', '2. Next', 2),
  ]) {
    test('an edit in the second line of one item of $name', () {
      final buffer = SourceBuffer.fromText(_note(head, next, nested));
      // The whole note is scanned: the edit is what is measured.
      final scanner = BlockScanner(buffer)..advance(buffer.lineCount);
      // The first edit warms the code up; the second is the one measured.
      _edit(buffer, scanner, 1, 12);
      final result = _edit(buffer, scanner, 1, 12);
      final flat = _flat(nested);
      print(
        '$name, $nested nested lines: ${result.lines} lines read again in '
        '${result.time.inMicroseconds / 1000} ms; the same edit among '
        '$nested flat items: ${flat.inMicroseconds / 1000} ms. Bar: the '
        "edit's own lines, and within twice the flat time with NIMAN_PERF",
      );
      expect(result.lines, lessThan(100), reason: 'not the rest of the item');
      expect(result.next, ordinal);
      if (Platform.environment['NIMAN_PERF'] == '1') {
        expect(
          result.time.inMicroseconds,
          lessThanOrEqualTo(flat.inMicroseconds * 2 + 2000),
        );
      }
    });
  }

  test('an edit of the item itself stops at the next item', () {
    // The number the item has is the same: the typed character is in its
    // text, past the marker, so the items after it keep theirs.
    final buffer = SourceBuffer.fromText(
      _note('1. Project', '2. Next', nested),
    );
    final scanner = BlockScanner(buffer)..advance(buffer.lineCount);
    final result = _edit(buffer, scanner, 0, 5);
    print(
      'the ordered item itself: ${result.lines} lines read again in '
      '${result.time.inMicroseconds / 1000} ms',
    );
    expect(result.lines, lessThan(100));
    expect(result.next, 2);
  });

  test('an edit of the number goes on to the next item, and no further', () {
    // `1.` made `5.`: the next item counts on from it, so the rescan reads
    // the item's nested lines to reach it and checks its number there.
    final buffer = SourceBuffer.fromText(_note('1. Project', '1. Next', 1000));
    final scanner = BlockScanner(buffer)..advance(buffer.lineCount);
    final at = buffer.offsetOfLine(0);
    scanner
      ..edited(buffer.replaceRange(at, at + 1, '5'))
      ..advance(buffer.lineCount);
    final numbers = <int>[
      for (final block in scanner.index.blocks)
        if (block.kind == BlockKind.listItem && block.listDepth == 0)
          block.listOrdinal,
    ];
    expect(numbers, [5, 6]);
    final fresh = BlockScanner(SourceBuffer.fromText(buffer.text));
    final want = <int>[
      for (final block in fresh.index.blocks)
        if (block.kind == BlockKind.listItem && block.listDepth == 0)
          block.listOrdinal,
    ];
    expect(numbers, want);
  });
}
