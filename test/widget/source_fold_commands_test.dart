// Folding commands and the ranges they fold (#1396): a list item with
// children, a fenced code block, a callout, besides a heading's section — the
// arrow on each, Toggle fold at the caret, Fold all, Unfold all — and the
// folds a tab remembers, put back by the lines and what they said.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/fold_anchor.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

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

/// A heading with a list, a code block and a callout under it, and two
/// smaller sections after.
///
///  0 `# Uno`            3 `- alpha`            8 ` ```dart`
///  1 `intro`            4 `  - alpha one`      9 `void main() {}`
///  2                    5 `  - alpha two`     10 ` ``` `
///                       6 `- beta`            12 `> [!note] Title`
///                                             13 `> body line`
/// 16 `## Due`          17 `text`              14 `> second body`
/// 19 `## Tre`          20 `end`
const String _note = '''
# Uno
intro

- alpha
  - alpha one
  - alpha two
- beta

```dart
void main() {}
```

> [!note] Title
> body line
> second body

## Due
text
more text
## Tre
end''';

/// Which unified mode a body is being run in: the same tests, twice.
enum _Mode { source, live }

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester, {
  bool live = false,
  String text = _note,
  MarkdownSurfaceController? surface,
  bool lineNumbers = true,
}) async {
  tester.view.physicalSize = const Size(700, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: surface?.buffer ?? SourceBuffer.fromText(text),
          surface: surface,
          look: SourceLook(
            theme: _theme,
            hideMarkers: live,
            showLineNumbers: lineNumbers,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// Whether a line holding [text] is drawn.
bool _drawn(String text) =>
    find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

Finder _arrow(int line) => find.byKey(ValueKey<String>('fold-$line'));

/// The caret on [line], at its start.
void _caretOn(MarkdownSourceViewState state, int line) =>
    state.placeCaret(state.widget.buffer.offsetOfLine(line));

int _caretLine(MarkdownSourceViewState state) =>
    state.widget.buffer.lineOf(state.selection.extent);

void main() {
  /// The same test in `source` and in `live`.
  void both(
    String name,
    Future<void> Function(WidgetTester tester, _Mode mode) body,
  ) {
    for (final mode in _Mode.values) {
      testWidgets('$name (${mode.name})', (tester) => body(tester, mode));
    }
  }

  both('an arrow stands on each range that has something to fold', (
    tester,
    mode,
  ) async {
    await _pump(tester, live: mode == _Mode.live);
    for (final line in [0, 3, 8, 12, 16]) {
      expect(_arrow(line), findsOneWidget, reason: 'line $line');
    }
    // An item with nothing under it, the lines inside a block, a heading
    // with one line under it: no arrow.
    for (final line in [1, 4, 5, 6, 9, 13, 19]) {
      expect(_arrow(line), findsNothing, reason: 'line $line');
    }
  });

  both("an item's arrow folds its sub-items", (tester, mode) async {
    final state = await _pump(tester, live: mode == _Mode.live);
    await tester.tap(_arrow(3));
    await tester.pump();
    expect(state.isFolded(3), isTrue);
    expect(_drawn('alpha one'), isFalse);
    expect(_drawn('alpha two'), isFalse);
    expect(_drawn('beta'), isTrue);
    await tester.tap(_arrow(3));
    await tester.pump();
    expect(_drawn('alpha two'), isTrue);
  });

  both("a code block's arrow folds it to its opening fence", (
    tester,
    mode,
  ) async {
    final state = await _pump(tester, live: mode == _Mode.live);
    await tester.tap(_arrow(8));
    await tester.pump();
    expect(state.isFolded(8), isTrue);
    expect(_drawn('void main'), isFalse);
    expect(_drawn('dart'), isTrue);
    expect(_drawn('Title'), isTrue);
  });

  both("a callout's arrow folds it to its first line", (tester, mode) async {
    final state = await _pump(tester, live: mode == _Mode.live);
    await tester.tap(_arrow(12));
    await tester.pump();
    expect(state.isFolded(12), isTrue);
    expect(_drawn('body line'), isFalse);
    expect(_drawn('second body'), isFalse);
    expect(_drawn('Title'), isTrue);
    expect(_drawn('## Due'), isTrue);
  });

  group('Toggle fold at the caret', () {
    both('on a line that opens a range, folds it and unfolds it', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 3);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(3), isTrue);
      expect(_drawn('alpha one'), isFalse);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(3), isFalse);
      expect(_drawn('alpha one'), isTrue);
    });

    both('inside a code block, folds the block and takes the caret out', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 9);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(8), isTrue);
      expect(_caretLine(state), 8, reason: 'never on a line nobody can see');
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(8), isFalse);
    });

    both('inside a callout, folds the callout', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 14);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(12), isTrue);
      expect(state.isFolded(0), isFalse);
    });

    both('on a sub-item without children, folds the item around it', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 5);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(3), isTrue);
      expect(_caretLine(state), 3);
    });

    both("under a heading, folds the heading's section", (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 17);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(16), isTrue);
      expect(_drawn('more text'), isFalse);
      expect(_drawn('## Tre'), isTrue);
    });

    both('in a small section, the section that holds it', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 20);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(0), isTrue, reason: '# Tre is one line');
    });

    both('where nothing can be folded, does nothing', (tester, mode) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        text: 'just\ntext\nhere',
      );
      _caretOn(state, 1);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
    });
  });

  group('Fold all and Unfold all', () {
    both('fold every range, and unfold them all', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.runFoldCommand(FoldCommand.foldAll);
      await tester.pump();
      expect(state.foldAnchors.map((fold) => fold.line), [0, 3, 8, 12, 16]);
      expect(_drawn('intro'), isFalse);
      state.runFoldCommand(FoldCommand.unfoldAll);
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
      expect(_drawn('intro'), isTrue);
      expect(_drawn('alpha two'), isTrue);
      expect(_drawn('void main'), isTrue);
    });

    both('leave the caret on a line that is drawn', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      _caretOn(state, 9);
      state.runFoldCommand(FoldCommand.foldAll);
      await tester.pump();
      expect(_caretLine(state), 0);
    });

    both('leave a fold nested in an unfolded one folded', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.runFoldCommand(FoldCommand.foldAll);
      await tester.pump();
      state.toggleFold(0);
      await tester.pump();
      expect(_drawn('intro'), isTrue);
      expect(_drawn('alpha one'), isFalse, reason: '- alpha stays folded');
      expect(_drawn('void main'), isFalse, reason: 'the fence stays folded');
    });

    both('Fold all on a note with nothing to fold changes nothing', (
      tester,
      mode,
    ) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        text: 'one\ntwo',
      );
      state
        ..runFoldCommand(FoldCommand.foldAll)
        ..runFoldCommand(FoldCommand.unfoldAll);
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
    });
  });

  group('the folds follow the note', () {
    both('a line added above moves the fold with its block', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.toggleFold(8);
      await tester.pump();
      state.replaceText(0, 0, 'zero\n');
      await tester.pump();
      expect(state.isFolded(9), isTrue);
      expect(state.isFolded(8), isFalse);
      expect(_drawn('void main'), isFalse);
    });

    both('a fence line that is no fence any more lets its fold go', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.toggleFold(8);
      await tester.pump();
      final start = state.widget.buffer.offsetOfLine(8);
      state.replaceText(start, start + 7, 'plain');
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
      expect(_drawn('void main'), isTrue);
    });
  });

  group('a fold below an edit that changes what is below it', () {
    const cascade = '# A\nx\n## B\nb1\nb2\nb3\n## C\nc1\nc2\nc3';

    both('is let go when a fence opened above swallows its heading', (
      tester,
      mode,
    ) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        text: cascade,
      );
      state
        ..toggleFold(2)
        ..toggleFold(6);
      await tester.pump();
      expect(state.foldAnchors.map((fold) => fold.line), [2, 6]);
      // The line after `# A` opens a code block that never closes.
      final start = state.widget.buffer.offsetOfLine(1);
      state.replaceText(start, start + 1, '```');
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
      expect(_drawn('b2'), isTrue);
      expect(_drawn('c2'), isTrue);
    });

    both('keeps a fold the same edit left as it was', (tester, mode) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        text: cascade,
      );
      state.toggleFold(6);
      final start = state.widget.buffer.offsetOfLine(1);
      state.replaceText(start, start + 1, 'y');
      await tester.pump();
      expect(state.foldAnchors.map((fold) => fold.line), [6]);
      expect(_drawn('c2'), isFalse);
    });
  });

  group('with the line commands', () {
    both('a folded block moves with its hidden lines and stays folded', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.toggleFold(8);
      _caretOn(state, 8);
      state.runLineCommand(LineCommand.moveDown);
      await tester.pump();
      final lines = state.widget.buffer.text.split('\n');
      expect(lines[8], '');
      expect(lines.sublist(9, 12), ['```dart', 'void main() {}', '```']);
      expect(state.isFolded(9), isTrue);
      expect(state.isFolded(8), isFalse);
      expect(_drawn('void main'), isFalse);
    });

    both('deleting a folded item takes its sub-items with it', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.toggleFold(3);
      _caretOn(state, 3);
      state.runLineCommand(LineCommand.delete);
      await tester.pump();
      final text = state.widget.buffer.text;
      expect(text, isNot(contains('alpha')));
      expect(text, contains('- beta'));
    });
  });

  group('the folds a tab remembers', () {
    both('are each folded line and what it says', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state
        ..toggleFold(8)
        ..toggleFold(3);
      await tester.pump();
      expect(state.foldAnchors, [
        FoldAnchor.of(3, '- alpha'),
        FoldAnchor.of(8, '```dart'),
      ]);
    });

    both('put back on the lines that say the same', (tester, mode) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.restoreFolds([
        FoldAnchor.of(8, '```dart'),
        FoldAnchor.of(16, '## Due'),
      ]);
      await tester.pump();
      expect(state.isFolded(8), isTrue);
      expect(state.isFolded(16), isTrue);
      expect(_drawn('void main'), isFalse);
      expect(_drawn('more text'), isFalse);
    });

    both('moved to the nearest line that says the same, else let go', (
      tester,
      mode,
    ) async {
      final state = await _pump(tester, live: mode == _Mode.live);
      state.restoreFolds([
        // An edit outside the app put three lines in above the fence.
        FoldAnchor.of(5, '```dart'),
        // A heading that is gone, and a line that opens nothing now.
        FoldAnchor.of(14, '## Gone'),
        FoldAnchor.of(1, 'intro'),
        // One that is too far from where it was.
        FoldAnchor.of(300, '## Due'),
      ]);
      await tester.pump();
      expect(state.foldAnchors, [FoldAnchor.of(8, '```dart')]);
    });

    testWidgets('wait for a view on the surface, and survive its going', (
      tester,
    ) async {
      final surface = MarkdownSurfaceController(SourceBuffer.fromText(_note))
        ..restoreFolds([FoldAnchor.of(12, '> [!note] Title')]);
      var state = await _pump(tester, surface: surface);
      expect(state.isFolded(12), isTrue, reason: 'put back as the view mounts');
      state.toggleFold(3);
      await tester.pump();
      expect(surface.folds?.map((fold) => fold.line), [3, 12]);
      // The pane goes — the note shown as its preview — and comes back.
      await tester.pumpWidget(const SizedBox());
      expect(surface.folds?.map((fold) => fold.line), [3, 12]);
      state = await _pump(tester, surface: surface);
      expect(state.isFolded(3), isTrue);
      expect(state.isFolded(12), isTrue);
    });

    testWidgets('are told of when a fold changes', (tester) async {
      final surface = MarkdownSurfaceController(SourceBuffer.fromText(_note));
      var told = 0;
      surface.onFoldsChanged = () => told++;
      final state = await _pump(tester, surface: surface);
      state.toggleFold(8);
      expect(told, 1);
      state.runFoldCommand(FoldCommand.foldAll);
      expect(told, 2);
      state.runFoldCommand(FoldCommand.unfoldAll);
      expect(told, 3);
    });
  });

  group('without line numbers', () {
    both('the arrows stand in the margin and fold', (tester, mode) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        lineNumbers: false,
      );
      for (final line in [0, 3, 8, 12, 16]) {
        expect(_arrow(line), findsOneWidget, reason: 'line $line');
      }
      expect(_arrow(1), findsNothing);
      await tester.tap(_arrow(8));
      await tester.pump();
      expect(state.isFolded(8), isTrue);
      expect(_drawn('void main'), isFalse);
      await tester.tap(_arrow(8));
      await tester.pump();
      expect(state.isFolded(8), isFalse);
    });

    both('the arrow is in the margin, left of the text, and inside it', (
      tester,
      mode,
    ) async {
      await _pump(tester, live: mode == _Mode.live, lineNumbers: false);
      final arrow = tester.getRect(find.byIcon(Icons.expand_more).first);
      final text = tester.getRect(find.textContaining('Uno').first);
      expect(arrow.right, lessThanOrEqualTo(text.left));
      expect(arrow.left, greaterThanOrEqualTo(0));
    });

    both('Toggle fold, Fold all and Unfold all work', (tester, mode) async {
      final state = await _pump(
        tester,
        live: mode == _Mode.live,
        lineNumbers: false,
      );
      _caretOn(state, 9);
      state.runFoldCommand(FoldCommand.toggle);
      await tester.pump();
      expect(state.isFolded(8), isTrue);
      state.runFoldCommand(FoldCommand.foldAll);
      await tester.pump();
      expect(state.foldAnchors.map((fold) => fold.line), [0, 3, 8, 12, 16]);
      state.runFoldCommand(FoldCommand.unfoldAll);
      await tester.pump();
      expect(state.foldAnchors, isEmpty);
    });

    testWidgets('the folds are kept as with the numbers', (tester) async {
      final surface = MarkdownSurfaceController(SourceBuffer.fromText(_note));
      final state = await _pump(tester, surface: surface, lineNumbers: false);
      state.toggleFold(3);
      expect(surface.folds, [FoldAnchor.of(3, '- alpha')]);
    });
  });
}
