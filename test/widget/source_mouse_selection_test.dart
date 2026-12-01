// A mouse drag in the source editor (#1393): by words after a double click,
// by lines after a triple one, scrolling the note while it is held past an
// edge, and moving or copying the selection by dragging it.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';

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

const String _short =
    'alpha beta gamma delta\n'
    'second line here\n'
    'third line\n';

/// A note longer than the 500 px pane.
String _long([int lines = 120]) =>
    [for (var i = 0; i < lines; i++) 'riga numero $i con un po di testo']
        .join('\n');

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester,
  String note, {
  bool live = false,
  TargetPlatform? platform,
}) async {
  tester.view.physicalSize = const Size(900, 500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      // The desktop scrollbar: MaterialScrollBehavior adds it only on a
      // desktop platform.
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: SourceBuffer.fromText(note),
          look: SourceLook(
            theme: _theme,
            showLineNumbers: false,
            hideMarkers: live,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// The point just right of the boundary before [offset]: a press there lands
/// on [offset].
Offset _at(MarkdownSourceViewState state, int offset) {
  final rect = state.editor.layout.caretRectAt(offset)!;
  return rect.center + const Offset(2, 0);
}

String _text(MarkdownSourceViewState state) => state.editor.buffer.text;

(int, int) _range(MarkdownSourceViewState state) =>
    (state.selection.start, state.selection.end);

/// Presses the mouse at [at], lets go, and waits a moment as a double click
/// does: the next press is the second click.
Future<void> _click(WidgetTester tester, Offset at) async {
  final gesture = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 20));
}

void main() {
  group('a drag after a double or triple click', () {
    testWidgets('a double click then a drag extends by words', (tester) async {
      final state = await _pump(tester, _short);
      await _click(tester, _at(state, 7));
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      expect(_range(state), (6, 10), reason: 'the word is taken at once');

      await gesture.moveTo(_at(state, 13));
      await tester.pump();
      expect(_range(state), (6, 16), reason: 'the word the pointer is in');
      expect(state.selection.anchor, 6);

      await gesture.moveTo(_at(state, 19));
      await tester.pump();
      expect(_range(state), (6, 22));

      // Back over the first word: it stays whole.
      await gesture.moveTo(_at(state, 8));
      await tester.pump();
      expect(_range(state), (6, 10));

      await gesture.moveTo(_at(state, 2));
      await tester.pump();
      expect(_range(state), (0, 10));
      expect(state.selection.anchor, 10, reason: 'the far side stays put');
      expect(state.selection.extent, 0);
      await gesture.up();
    });

    testWidgets('a triple click then a drag extends by lines', (tester) async {
      final state = await _pump(tester, _short);
      await _click(tester, _at(state, 25));
      await _click(tester, _at(state, 25));
      final gesture = await tester.startGesture(
        _at(state, 25),
        kind: PointerDeviceKind.mouse,
      );
      expect(_range(state), (23, 39), reason: 'the line is taken at once');

      await gesture.moveTo(_at(state, 42));
      await tester.pump();
      expect(_range(state), (23, 50), reason: 'down to the end of that line');

      await gesture.moveTo(_at(state, 3));
      await tester.pump();
      expect(_range(state), (0, 39));
      expect(state.selection.anchor, 39);
      await gesture.up();
    });

    testWidgets('a single click still drags by characters', (tester) async {
      final state = await _pump(tester, _short);
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 13));
      await tester.pump();
      expect(_range(state), (7, 13));
      await gesture.up();
    });

    testWidgets('two clicks on different words are not a double click', (
      tester,
    ) async {
      final state = await _pump(tester, _short);
      await _click(tester, _at(state, 1));
      final gesture = await tester.startGesture(
        _at(state, 17),
        kind: PointerDeviceKind.mouse,
      );
      expect(_range(state), (17, 17));
      await gesture.up();
    });
  });

  group('a drag held past the edge scrolls the note', () {
    testWidgets('below it, faster the further out, and the selection follows', (
      tester,
    ) async {
      final state = await _pump(tester, _long());
      expect(state.scrollOffset, 0);
      final gesture = await tester.startGesture(
        _at(state, 3),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(const Offset(100, 520));
      await tester.pump();
      final near = state.scrollOffset;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final nearAfter = state.scrollOffset - near;
      expect(nearAfter, greaterThan(0), reason: 'the pointer did not move');

      final line = state.editor.buffer.lineOf(state.selection.extent);
      expect(line, greaterThan(23), reason: 'past the 23 lines in the pane');
      expect(state.selection.anchor, 3);

      // Further out is faster.
      final from = state.scrollOffset;
      await gesture.moveTo(const Offset(100, 700));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset - from, greaterThan(nearAfter));
      await gesture.up();
    });

    testWidgets('it stops when the pointer comes back, and when it is let go', (
      tester,
    ) async {
      final state = await _pump(tester, _long());
      final gesture = await tester.startGesture(
        _at(state, 3),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(const Offset(100, 600));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, greaterThan(0));

      await gesture.moveTo(const Offset(100, 250));
      await tester.pump(const Duration(milliseconds: 50));
      final back = state.scrollOffset;
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, back, reason: 'inside, it stays where it is');

      await gesture.moveTo(const Offset(100, 600));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, greaterThan(back));
      await gesture.up();
      await tester.pump();
      final released = state.scrollOffset;
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, released, reason: 'let go, it stops');
    });

    testWidgets('above it, it scrolls up', (tester) async {
      final state = await _pump(tester, _long());
      final position = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(MarkdownSourceView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      position.position.jumpTo(1000);
      await tester.pump();
      final gesture = await tester.startGesture(
        const Offset(100, 100),
        kind: PointerDeviceKind.mouse,
      );
      final start = state.selection.extent;
      await gesture.moveTo(const Offset(100, -60));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, lessThan(1000));
      expect(state.selection.extent, lessThan(start));
      expect(state.selection.anchor, start);
      await gesture.up();
    });

    testWidgets('a finger scrolls the note and selects nothing', (
      tester,
    ) async {
      final state = await _pump(tester, _long());
      final gesture = await tester.startGesture(_at(state, 3));
      await gesture.moveTo(const Offset(100, 600));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.selection.isCollapsed, isTrue);
      await gesture.up();
      await tester.pump();
    });

    testWidgets("a press on the scrollbar is the scrollbar's", (tester) async {
      final state = await _pump(
        tester,
        _long(),
        platform: TargetPlatform.linux,
      );
      // Shows the bar the way a scroll does, so its thumb is there to take.
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(MarkdownSourceView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      for (final to in const <double>[1, 0]) {
        position.jumpTo(to);
        await tester.pump(const Duration(milliseconds: 100));
      }
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: const Offset(896, 30));
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(const Offset(896, 30));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.down(const Offset(896, 30));
      await tester.pump();
      await gesture.moveTo(const Offset(896, 700));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.selection.isCollapsed, isTrue);
      expect(state.selection.extent, 0);
      await gesture.up();
      await tester.pump();
    });
  });

  group('dragging the selection', () {
    for (final live in [false, true]) {
      final mode = live ? 'live' : 'source';

      testWidgets('a drag moves the text, in one undo step ($mode)', (
        tester,
      ) async {
        final state = await _pump(tester, _short, live: live);
        state.editor.selectRange(6, 10);
        await tester.pump();
        final gesture = await tester.startGesture(
          _at(state, 7),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveTo(_at(state, 30));
        await tester.pump();
        expect(state.editor.controls.drop.at.value, 30);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is ColoredBox && widget.color == const Color(0xFF7AA2F7),
          ),
          findsOneWidget,
          reason: 'the drop caret is drawn',
        );
        expect(_range(state), (6, 10), reason: 'the selection stays');
        await gesture.up();
        await tester.pump();

        expect(
          _text(state),
          'alpha  gamma delta\nsecond betaline here\nthird line\n',
        );
        expect(state.editor.controls.drop.at.value, isNull);
        expect(_range(state), (26, 30), reason: 'the dropped text');
        expect(state.canUndo, isTrue);

        state.editor.undo();
        await tester.pump();
        expect(_text(state), _short, reason: 'one undo puts it back');
        expect(state.canUndo, isFalse);
        state.editor.redo();
        await tester.pump();
        expect(
          _text(state),
          'alpha  gamma delta\nsecond betaline here\nthird line\n',
        );
      });
    }

    testWidgets('a drag to an earlier place moves it up', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(30, 34);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 31),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 6));
      await tester.pump();
      expect(state.editor.controls.drop.at.value, 6);
      await gesture.up();
      await tester.pump();
      expect(
        _text(state),
        'alpha linebeta gamma delta\nsecond  here\nthird line\n',
      );
      expect(_range(state), (6, 10));
    });

    testWidgets('Control while dropping copies it instead', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 10);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 30));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await gesture.up();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(
        _text(state),
        'alpha beta gamma delta\nsecond betaline here\nthird line\n',
      );
      expect(_range(state), (30, 34));
      state.editor.undo();
      expect(_text(state), _short, reason: 'a copy is one step as well');
    });

    testWidgets('Option while dropping copies it on a Mac', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 10);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 30));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await gesture.up();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
      expect(
        _text(state),
        'alpha beta gamma delta\nsecond betaline here\nthird line\n',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('dropping inside the selection does nothing', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 16);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 30));
      await tester.pump();
      expect(state.editor.controls.drop.at.value, 30);
      await gesture.moveTo(_at(state, 13));
      await tester.pump();
      expect(state.editor.controls.drop.at.value, isNull);
      await gesture.up();
      await tester.pump();
      expect(_text(state), _short);
      expect(_range(state), (6, 16));
      expect(state.canUndo, isFalse);
    });

    testWidgets('a release without moving places the caret', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 16);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 9),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.up();
      await tester.pump();
      expect(_text(state), _short);
      expect(_range(state), (9, 9));
    });

    testWidgets('Escape calls the drag off', (tester) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 10);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(_at(state, 30));
      await tester.pump();
      expect(state.editor.controls.drop.at.value, 30);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(state.editor.controls.drop.at.value, isNull);
      await gesture.moveTo(_at(state, 31));
      await gesture.up();
      await tester.pump();
      expect(_text(state), _short);
      expect(_range(state), (6, 10), reason: 'the selection is left alone');
    });

    testWidgets('a press at the end of the selection starts a new one', (
      tester,
    ) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 10);
      await tester.pump();
      final gesture = await tester.startGesture(
        _at(state, 10),
        kind: PointerDeviceKind.mouse,
      );
      expect(_range(state), (10, 10));
      await gesture.moveTo(_at(state, 16));
      await tester.pump();
      expect(_range(state), (10, 16));
      await gesture.up();
    });

    testWidgets('a double click inside the selection takes the word', (
      tester,
    ) async {
      final state = await _pump(tester, _short);
      state.editor.selectRange(6, 22);
      await tester.pump();
      await _click(tester, _at(state, 13));
      final gesture = await tester.startGesture(
        _at(state, 13),
        kind: PointerDeviceKind.mouse,
      );
      expect(_range(state), (11, 16));
      await gesture.up();
    });

    testWidgets('a drag held past the edge scrolls to a drop out of sight', (
      tester,
    ) async {
      final state = await _pump(tester, _long());
      state.editor.selectRange(6, 11);
      await tester.pump();
      final text = _text(state);
      final gesture = await tester.startGesture(
        _at(state, 7),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(const Offset(100, 650));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(state.scrollOffset, greaterThan(0));
      final target = state.editor.controls.drop.at.value;
      expect(target, isNotNull);
      expect(
        state.editor.buffer.lineOf(target!),
        greaterThan(23),
        reason: 'a place that was below the pane',
      );
      await gesture.up();
      await tester.pump();
      expect(_text(state).length, text.length);
      expect(_text(state), isNot(text));
      expect(state.selection.end - state.selection.start, 5);
    });
  });
}
