// Folding a note of 300 000 lines (#1396): the ranges come from the blocks the
// pane holds, so what a fold costs is the blocks it touches and never the
// lines of the note — counted here, as a reading of lines through the buffer,
// not timed. The timing is printed, and held to a bar only behind NIMAN_PERF.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/markdown/render/fold_tree.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_edit.dart';

const MarkdownTheme _theme = MarkdownTheme(
  body: TextStyle(fontSize: 14, height: 1.5, fontFamily: 'monospace'),
  heading1: TextStyle(fontSize: 25),
  heading2: TextStyle(fontSize: 21),
  heading3: TextStyle(fontSize: 18),
  heading4: TextStyle(fontSize: 16),
  heading5: TextStyle(fontSize: 14),
  heading6: TextStyle(fontSize: 13),
  code: TextStyle(fontSize: 14, fontFamily: 'monospace'),
  quote: TextStyle(fontSize: 14),
  tableCell: TextStyle(fontSize: 14),
  tableHeader: TextStyle(fontSize: 14),
  link: TextStyle(fontSize: 14),
  wikilink: TextStyle(fontSize: 14),
  tag: TextStyle(fontSize: 14),
  marker: TextStyle(fontSize: 14),
  codeHighlight: <String, TextStyle>{},
  rule: Color(0xFF888888),
  codeBackground: Color(0xFFEEEEEE),
  quoteBar: Color(0xFFCCCCCC),
  tableBorder: Color(0xFFCCCCCC),
  markerDim: Color(0xFF999999),
  blockSpacing: 10,
  listIndentPerLevel: 22,
  quoteIndentPerLevel: 12,
  codePadding: 8,
  quoteBarWidth: 3,
  ruleThickness: 1,
  tableCellPadding: EdgeInsets.all(4),
  lineHeight: 21,
);

/// How many sections the note has, each a heading and [_sectionLines] lines.
const int _sections = 1000;
const int _sectionLines = 300;

/// A title over the whole note, then a section of paragraphs, a list, a code
/// block and a quote every few hundred lines.
String _bigNote() {
  final out = StringBuffer('# Title of the whole note\n');
  for (var section = 0; section < _sections; section++) {
    out.writeln('## Section $section');
    for (var line = 1; line < _sectionLines; line++) {
      switch (line % 50) {
        case 10:
          out.writeln('- item $section.$line');
        case 11:
          out.writeln('  - sub-item');
        case 12:
          // A blank line ends the item: a line after it would continue it.
          out.writeln();
        case 20:
          out.writeln('```');
        case 21:
          out.writeln('code $line');
        case 22:
          out.writeln('```');
        case 30:
          out.writeln('> quote line $line');
        case 31:
          out.writeln('> and one more');
        case 32:
          out.writeln();
        default:
          out.writeln('text of line $line in section $section');
      }
    }
  }
  return out.toString();
}

void main() {
  late int savedBackground;

  setUp(() {
    // Read in place: a note this long is otherwise read in an isolate.
    savedBackground = SourceEditor.backgroundLines;
    SourceEditor.backgroundLines = 1 << 30;
  });
  tearDown(() => SourceEditor.backgroundLines = savedBackground);

  testWidgets('toggle, fold all and unfold all read no line of the note', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final buffer = SourceBuffer.fromText(_bigNote());
    expect(buffer.lineCount, greaterThan(300000));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    final styler = state.editor.styler!;
    while (!styler.settled) {
      styler.advance();
    }
    final clock = Stopwatch();

    // The title's section is the whole note: found without reading it.
    state.placeCaret(0);
    var reads = buffer.lineReads;
    clock.start();
    state.runFoldCommand(FoldCommand.toggle);
    final toggleMs = clock.elapsedMilliseconds;
    expect(state.isFolded(0), isTrue);
    expect(buffer.lineReads - reads, lessThan(20), reason: 'toggle');
    expect(state.editor.folds.hidden.single.$2, buffer.lineCount);
    state.runFoldCommand(FoldCommand.toggle);
    expect(state.isFolded(0), isFalse);

    // A section in the middle, from a line deep inside it.
    const middle = 1 + 500 * _sectionLines;
    state.placeCaret(buffer.offsetOfLine(middle + 150));
    reads = buffer.lineReads;
    state.runFoldCommand(FoldCommand.toggle);
    expect(state.isFolded(middle), isTrue);
    expect(buffer.lineReads - reads, lessThan(20), reason: 'toggle inside');
    state.runFoldCommand(FoldCommand.toggle);

    // Everything.
    reads = buffer.lineReads;
    clock
      ..reset()
      ..start();
    state.runFoldCommand(FoldCommand.foldAll);
    final foldAllMs = clock.elapsedMilliseconds;
    final foldReads = buffer.lineReads - reads;
    final folded = state.editor.folds.anchors.length;
    // The title, every section, and in each its list item, code block and
    // quote: nested, so all are kept.
    expect(folded, greaterThanOrEqualTo(1 + _sections));
    expect(foldReads, lessThan(20), reason: 'fold all reads no line');

    // A keystroke on the title, with every fold in place: they follow it, by
    // a few entries of the tree and none of the lines.
    reads = buffer.lineReads;
    FoldTree.visits = 0;
    clock
      ..reset()
      ..start();
    state.replaceText(buffer.lineLengthAt(0), buffer.lineLengthAt(0), 'x');
    final typeMicros = clock.elapsedMicroseconds;
    final typeVisits = FoldTree.visits;
    expect(state.editor.folds.anchors.length, folded);
    expect(buffer.lineReads - reads, lessThan(100), reason: 'a keystroke');
    // O(log n), not n: a constant times the depth of the tree.
    expect(typeVisits, lessThan(40 * 15), reason: 'fold entries touched');

    // And one that adds a line, with the title open and a thousand sections
    // folded under it: every fold below moves, by a single shift.
    state.toggleFold(0);
    FoldTree.visits = 0;
    clock
      ..reset()
      ..start();
    state.replaceText(buffer.lineLengthAt(0), buffer.lineLengthAt(0), '\n');
    final enterMicros = clock.elapsedMicroseconds;
    final enterVisits = FoldTree.visits;
    expect(enterVisits, lessThan(60 * 15), reason: 'fold entries touched');
    expect(state.editor.folds.anchors.length, folded - 1);
    state.undo();

    // The folds' share alone: the same two edits on a copy of them, which are
    // asked where each fold ends from a table, as the view asks its blocks.
    final ends = {
      for (final (anchor, end) in state.editor.folds.foldedWithin(0, 1 << 30))
        anchor: end,
    };
    int foldMicros(SourceEdit edit, Map<int, int> after) {
      final copy = state.editor.folds.copy();
      final watch = Stopwatch()..start();
      copy.edited(
        edit,
        buffer.lineCount + edit.lineDelta,
        (line) => after[line],
        changed: const <(int, int)>[],
      );
      return watch.elapsedMicroseconds;
    }

    final typeFolds = foldMicros(
      const SourceEdit(
        firstLine: 0,
        removedLines: 1,
        insertedLines: 1,
        revision: 1,
      ),
      ends,
    );
    final enterFolds = foldMicros(
      const SourceEdit(
        firstLine: 0,
        removedLines: 1,
        insertedLines: 2,
        revision: 1,
      ),
      {for (final entry in ends.entries) entry.key + 1: entry.value + 1},
    );
    state.toggleFold(0);
    expect(state.editor.folds.anchors.length, folded);

    reads = buffer.lineReads;
    final anchors = state.foldAnchors;
    expect(anchors.length, folded);
    expect(
      buffer.lineReads - reads,
      anchors.length,
      reason: 'a line a fold, to hash it',
    );

    reads = buffer.lineReads;
    clock
      ..reset()
      ..start();
    state.runFoldCommand(FoldCommand.unfoldAll);
    final unfoldMs = clock.elapsedMilliseconds;
    expect(state.editor.folds.anchors, isEmpty);
    expect(buffer.lineReads - reads, lessThan(20), reason: 'unfold all');

    // And back from the memento: a line each, with the folds in place.
    reads = buffer.lineReads;
    state.restoreFolds(anchors);
    expect(state.editor.folds.anchors.length, folded);
    expect(buffer.lineReads - reads, lessThan(anchors.length + 20));

    // What a keystroke costs the view on this note with nothing folded: the
    // rest of the editing, which the folds are not to add to.
    clock
      ..reset()
      ..start();
    state.replaceText(buffer.lineLengthAt(0), buffer.lineLengthAt(0), 'x');
    final plainMicros = clock.elapsedMicroseconds;
    state.undo();
    // The scan an edit leaves owed is carried on, as the timers would.
    while (!state.editor.styler!.settled) {
      state.editor.styler!.advance();
    }

    // Printed for the reader of the log: the numbers are the point.
    // ignore: avoid_print
    print(
      'fold at the caret ${toggleMs}ms, fold all ${foldAllMs}ms '
      '($folded folds), unfold all ${unfoldMs}ms, ${buffer.lineCount} lines',
    );
    // The same, for the reader of the log.
    // ignore: avoid_print
    print(
      'a keystroke with $folded folds: ${typeMicros}us in all '
      '(${plainMicros}us with none folded), $typeVisits fold entries '
      'touched, the share of the folds ${typeFolds}us; a line added: '
      '${enterMicros}us in all, $enterVisits entries touched, the share of '
      'the folds ${enterFolds}us',
    );
    if (Platform.environment['NIMAN_PERF'] == '1') {
      // The design's bar: each a frame, on the reference host.
      expect(toggleMs, lessThan(50));
      expect(foldAllMs, lessThan(500));
      expect(unfoldMs, lessThan(250));
      // A keystroke on the folds is a few lookups: well under a frame.
      expect(typeFolds, lessThan(2000));
      expect(enterFolds, lessThan(2000));
    }
  });

  testWidgets('a fold arrow is drawn without walking the note', (tester) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final buffer = SourceBuffer.fromText(_bigNote());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // The first screen: a title spanning the note, whose arrow is asked for
    // while the scan has read only the top.
    expect(find.byKey(const ValueKey<String>('fold-0')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('fold-1')), findsOneWidget);
    expect(state.editor.styler!.scannedLines, lessThan(buffer.lineCount ~/ 2));
    expect(state.foldAnchors, isEmpty);
  });
}
