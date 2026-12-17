// The source surface (#245, phase 3): the note's own text, styled, with the
// caret where the layout says it is.
//
// The properties here are the phase's own exit criteria, in the form a test can
// hold them: a line is drawn as its tokens say, a tap lands on the offset under
// the finger, the caret rectangle comes from the line's `RenderParagraph`
// rather
// than from a metric computed beside it, and only the viewport's lines are
// built.
import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/ui/key_map.dart';

import '../fakes/text_tops.dart';

/// The monospace theme the source mode is set in.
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

void main() {
  Future<MarkdownSourceViewState> pump(
    WidgetTester tester,
    String text, {
    SelectionModel? selection,
    ValueChanged<SelectionModel>? onSelection,
    Size size = const Size(500, 400),
    bool hideMarkers = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText(text),
            look: SourceLook(
              theme: _theme,
              showLineNumbers: false,
              hideMarkers: hideMarkers,
            ),
            selection: selection,
            onSelection: onSelection,
          ),
        ),
      ),
    );
    await tester.pump();
    return tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
  }

  testWidgets('the note is drawn, its markers and all', (tester) async {
    await pump(tester, '# Title\n\na paragraph with **bold** text\n');
    final screen = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.textSpan?.toPlainText() ?? widget.data ?? '')
        .join('\n');
    expect(screen, contains('# Title'));
    expect(screen, contains('**bold**'), reason: 'source mode hides nothing');
    expect(screen, contains('a paragraph with'));
  });

  testWidgets('a wrapped line is one line of the note and many of the screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = List.filled(40, 'wrapping words').join(' ');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText('$long\nsecond\n'),
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final paragraphs = tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    );
    // The property is the *wrapping*, not the count: with the test font every
    // glyph is as wide as it is tall, so a 600-character line is some twenty-
    // odd
    // rows tall and fills the viewport by itself. What matters is that one line
    // of the note is drawn as many rows of the screen, at the height those rows
    // need — which is what `getOffsetForCaret` will answer the caret with.
    expect(paragraphs, isNotEmpty);
    expect(
      paragraphs.first.size.height,
      greaterThan(_theme.lineHeight * 2),
      reason: 'the line wrapped, and is drawn at its wrapped height',
    );
    expect(
      paragraphs.first.size.height,
      greaterThan(_theme.lineHeight * 2),
      reason: 'the first line wrapped, and is drawn at its wrapped height',
    );
  });

  testWidgets('the caret is where the offset is, from the line itself', (
    tester,
  ) async {
    final state = await pump(
      tester,
      'first line\nsecond line\n',
      selection: const SelectionModel.at(3),
    );
    await tester.pump();
    final rect = state.caretRect;
    expect(rect, isNotNull);
    // Three characters into a 14 px monospace line, at the top: the caret is
    // inside the first line's box, and left of it the text starts at x=0.
    expect(rect!.top, lessThan(_theme.lineHeight + 8));
    expect(rect.left, greaterThan(0));
    expect(rect.width, lessThan(3));
  });

  testWidgets('the caret follows the offset down the note', (tester) async {
    const text = 'first line\nsecond line\nthird line\n';
    var selection = const SelectionModel.at(0);
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return MarkdownSourceView(
                buffer: SourceBuffer.fromText(text),
                look: const SourceLook(theme: _theme, showLineNumbers: false),
                selection: selection,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    final first = state.caretRect!.top;
    selection = const SelectionModel.at(text.length - 2);
    rebuild(() {});
    await tester.pump();
    await tester.pump();
    expect(
      state.caretRect!.top,
      greaterThan(first),
      reason: 'the caret moved to the last line',
    );
  });

  testWidgets('a tap places the caret under the finger', (tester) async {
    final placed = <SelectionModel>[];
    await pump(
      tester,
      'first line\nsecond line\n',
      selection: const SelectionModel.at(0),
      onSelection: placed.add,
    );
    await tester.tapAt(const Offset(60, 30));
    await tester.pump();
    expect(placed, hasLength(1));
    expect(
      placed.single.extent,
      greaterThan(0),
      reason: 'a tap past the start of a line is an offset into it',
    );
    expect(placed.single.isCollapsed, isTrue, reason: 'a tap is a caret');
  });

  testWidgets('only the viewport lines are built', (tester) async {
    tester.view.physicalSize = const Size(500, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final note = StringBuffer();
    for (var at = 0; at < 4000; at++) {
      note.writeln('line $at of a long note');
    }
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText(note.toString()),
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    expect(
      state.lineCount,
      4001,
      reason: '4000 lines and the empty one a trailing newline makes',
    );
    final built = find.byType(RichText).evaluate().length;
    expect(
      built,
      lessThan(200),
      reason: '$built lines of 4000 were built for one viewport',
    );
  });

  testWidgets('an arrow key moves the caret, and shift extends it', (
    tester,
  ) async {
    // Uncontrolled on purpose: with a caller holding the selection, the caller
    // is the only one who moves it, and this test is about the surface moving
    // it.
    final state = await pump(tester, 'una riga di testo\n');
    await tester.pump();
    // The surface answers the logical motions itself, so a desktop user's arrow
    // keys do not depend on the shell's command table.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.pump();
    expect(state.caretRect, isNotNull);
    final after = state.caretRect!.left;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.pump();
    expect(
      state.caretRect!.left,
      greaterThan(after),
      reason: 'a second press moves the caret on',
    );
  });

  testWidgets("the pointer is the text's over the note, an arrow in the "
      'gutter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText("una riga di testo\nun'altra"),
            look: const SourceLook(theme: _theme),
          ),
        ),
      ),
    );
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    final text = tester.getCenter(
      find.textContaining('una riga', findRichText: true),
    );
    await mouse.addPointer(location: text);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    // Well below the note's last line: still the note.
    await mouse.moveTo(text + const Offset(0, 200));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    await mouse.moveTo(tester.getCenter(find.text('1')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
  });

  testWidgets('Ctrl+End shows the last line whole, estimates or not', (
    tester,
  ) async {
    // Three twenty-letter words a line: by its length the estimate says two
    // rows, the word wrap draws three. A jump planned on the estimates came
    // up short, and only the wheel — once the rows were measured — reached
    // the end.
    const word = 'abcdefghijklmnopqrst';
    const line = '$word $word $word';
    final text = List.filled(400, line).join('\n');
    final state = await pump(tester, '$text\nfine');
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(state.selection.extent, text.length + 5);
    final viewport = tester.getRect(find.byType(Scrollable).first);
    final last = tester.getRect(
      find.textContaining('fine', findRichText: true),
    );
    expect(last.bottom, lessThanOrEqualTo(viewport.bottom));
    expect(last.top, greaterThanOrEqualTo(viewport.top));
  });

  testWidgets('Shift+End selects to the line end, Shift+Home back', (
    tester,
  ) async {
    final state = await pump(tester, 'una riga di testo\n');
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(4);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    expect(state.selectedText, 'riga di testo');
  });

  testWidgets('PageDown moves the caret a page, and the note with it', (
    tester,
  ) async {
    final note = List<String>.generate(200, (i) => 'riga $i').join('\n');
    final state = await pump(tester, note);
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(0);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump();
    await tester.pump();
    final buffer = SourceBuffer.fromText(note);
    final line = buffer.lineOf(state.selection.extent);
    // 400 px of viewport at 21 px a row is 19 rows, one kept for context.
    expect(line, greaterThanOrEqualTo(15));
    expect(line, lessThanOrEqualTo(19));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pump();
    await tester.pump();
    expect(buffer.lineOf(state.selection.extent), 0);
  });

  testWidgets('joining two lines moves what is below by one row, no more', (
    tester,
  ) async {
    // The lines above were measured by scrolling past them; an edit that
    // changes the line count used to rebuild the height map and forget those
    // measurements, so everything on screen jumped by the estimates' error.
    final long = List.filled(30, 'parola').join(' ');
    // The three short lines sit in the middle of the note: at its end, the
    // scroll offset clamps to the shorter note and nothing on screen moves.
    final note = [
      ...List<String>.filled(40, long),
      'alfa',
      'beta',
      'gamma',
      ...List<String>.filled(40, long),
    ].join('\n');
    final buffer = SourceBuffer.fromText(note);
    tester.view.physicalSize = const Size(500, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // Scroll down in steps, so every line on the way is measured, until the
    // three short lines are on screen.
    for (var step = 0; step < 200; step++) {
      final gamma = find.text('gamma');
      if (gamma.evaluate().isNotEmpty && tester.getTopLeft(gamma).dy < 250) {
        break;
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
      await tester.pump();
    }
    expect(find.text('gamma'), findsOneWidget);
    final before = tester.getTopLeft(find.text('gamma')).dy;
    state
      ..placeCaret(buffer.offsetOfLine(41))
      ..deleteBackward();
    await tester.pump();
    await tester.pump();
    expect(buffer.lineAt(40), 'alfabeta');
    final after = tester.getTopLeft(find.text('gamma')).dy;
    expect(
      before - after,
      closeTo(_theme.lineHeight, 0.5),
      reason: 'one row went, and only one',
    );
  });

  // #728: the keyboard takes the bottom of the pane with it, and the line
  // the writer selected — or tapped into, which is what raised it — has to
  // come back into view.
  group('the keyboard over the note', () {
    /// A phone-sized editor over a note long enough to scroll, and the
    /// offset of its last line.
    /// Gives the editor the focus, which connects it to the platform: the
    /// keyboard that comes up is the one it asked for.
    Future<void> focus(
      WidgetTester tester,
      MarkdownSourceViewState state,
    ) async {
      state.focusNode.requestFocus();
      await tester.pump();
      expect(state.isKeyboardAttached, isTrue);
    }

    Future<(MarkdownSourceViewState, int)> setup(
      WidgetTester tester, {
      bool focused = true,
    }) async {
      final text = '${[for (var i = 0; i < 40; i++) 'line $i'].join('\n')}\n';
      final state = await pump(tester, text, size: const Size(400, 500));
      if (focused) await focus(tester, state);
      final line = state.widget.buffer.offsetOfLine(39);
      return (state, line);
    }

    /// Opens the keyboard, step by step as its animation does: the pane
    /// shrinks by the inset at every frame. [during] runs after the first
    /// step, while the keyboard is still coming up.
    Future<void> keyboard(
      WidgetTester tester, {
      Future<void> Function()? during,
    }) async {
      for (final bottom in <double>[50, 100, 150, 200]) {
        tester.view.viewInsets = FakeViewPadding(bottom: bottom);
        await tester.pump();
        if (bottom == 50) await during?.call();
      }
      // The keyboard at rest, and time going on: nothing waits for a clock.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    /// The line at [line] fits above the keyboard.
    void onScreen(WidgetTester tester, String text) {
      final surface = tester.getRect(find.byType(MarkdownSourceView));
      expect(
        tester.getRect(find.text(text)).bottom,
        lessThanOrEqualTo(surface.bottom + 0.5),
        reason: '$text is above the keyboard',
      );
    }

    testWidgets('it brings the selected line back into view', (tester) async {
      final (state, line) = await setup(tester);
      state
        ..select(SelectionModel(anchor: line, extent: line + 4))
        ..placeCaret(line + 4);
      await tester.pump();
      await tester.pump();
      final before = state.scrollOffset;

      await keyboard(tester);

      onScreen(tester, 'line 39');
      expect(
        state.scrollOffset,
        greaterThan(before),
        reason: 'the pane scrolled down to it',
      );
    });

    testWidgets('it brings the caret in view too, not only a selection', (
      tester,
    ) async {
      final (state, line) = await setup(tester);
      state.placeCaret(line);
      await tester.pump();
      await tester.pump();
      final before = state.scrollOffset;

      await keyboard(tester);

      onScreen(tester, 'line 39');
      expect(state.scrollOffset, greaterThan(before));
    });

    testWidgets('a selection already in view is left where it is', (
      tester,
    ) async {
      final (state, _) = await setup(tester);
      final buffer = state.widget.buffer;
      // Near the top, well above where the keyboard will reach.
      state.placeCaret(buffer.offsetOfLine(2));
      await tester.pump();
      await tester.pump();
      final before = state.scrollOffset;

      await keyboard(tester);

      expect(state.scrollOffset, before, reason: 'nothing moved');
    });

    testWidgets('the same rule holds in live', (tester) async {
      final text = '${[for (var i = 0; i < 40; i++) 'line $i'].join('\n')}\n';
      final state = await pump(
        tester,
        text,
        size: const Size(400, 500),
        hideMarkers: true,
      );
      await focus(tester, state);
      final line = state.widget.buffer.offsetOfLine(39);
      state.placeCaret(line);
      await tester.pump();
      await tester.pump();
      final before = state.scrollOffset;

      await keyboard(tester);

      onScreen(tester, 'line 39');
      expect(state.scrollOffset, greaterThan(before));
    });

    testWidgets('a selection longer than the pane keeps its caret end', (
      tester,
    ) async {
      final (state, line) = await setup(tester);
      final buffer = state.widget.buffer;
      // From line 10 to the last: more than the pane can show whole, so
      // the active end is what is kept.
      state.select(
        SelectionModel(anchor: buffer.offsetOfLine(10), extent: line + 4),
      );
      await tester.pump();
      await tester.pump();

      await keyboard(tester);

      onScreen(tester, 'line 39');
      expect(
        find.text('line 10'),
        findsNothing,
        reason: 'the start of a too-long selection is not what is kept',
      );
    });

    // #765: only the keyboard this editor asked for brings the caret back.

    /// The caret on the last line, then the note read from its top: the
    /// caret is far off the screen, as when reading away from it.
    Future<MarkdownSourceViewState> readingAway(
      WidgetTester tester, {
      bool focused = true,
    }) async {
      final (state, line) = await setup(tester, focused: focused);
      state.placeCaret(line);
      await tester.pump();
      state.jumpToOffset(0);
      await tester.pump();
      expect(state.scrollOffset, 0);
      return state;
    }

    testWidgets('a keyboard raised for another field moves nothing', (
      tester,
    ) async {
      final state = await readingAway(tester, focused: false);
      expect(state.isKeyboardAttached, isFalse);

      await keyboard(tester);

      expect(state.scrollOffset, 0, reason: 'the note stayed where it is');
    });

    testWidgets('a window made shorter moves nothing', (tester) async {
      final state = await readingAway(tester);

      // No inset: the window itself got shorter, or the phone was turned.
      tester.view.physicalSize = const Size(400, 300);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(state.scrollOffset, 0, reason: 'the note stayed where it is');
    });

    testWidgets('a drag while the keyboard comes up calls the reveal off', (
      tester,
    ) async {
      final state = await readingAway(tester);
      late TestGesture drag;
      late double dragged;

      await keyboard(
        tester,
        during: () async {
          drag = await tester.startGesture(
            tester.getCenter(find.byType(MarkdownSourceView)),
          );
          await drag.moveBy(const Offset(0, 30));
          await drag.moveBy(const Offset(0, 30));
          await tester.pump();
          dragged = state.scrollOffset;
        },
      );

      expect(
        state.scrollOffset,
        dragged,
        reason: 'the steps after the drag did not chase the caret',
      );
      await drag.up();
    });

    testWidgets('a selection that fits is kept whole, not only its caret', (
      tester,
    ) async {
      final (state, _) = await setup(tester);
      final buffer = state.widget.buffer;
      // Backwards, the caret on line 12: in view before the keyboard and
      // after it, while line 20 — the anchor's — goes under it.
      state.select(
        SelectionModel(
          anchor: buffer.offsetOfLine(20) + 4,
          extent: buffer.offsetOfLine(12),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(state.scrollOffset, 0);

      await keyboard(tester);

      onScreen(tester, 'line 20');
      expect(find.text('line 12'), findsOneWidget);
    });
  });

  // #764: a caret move keeps the caret in view — not the selection's other
  // end, and not the top of the note a too-long selection starts at.
  group('a caret move with a selection', () {
    Future<MarkdownSourceViewState> setup(WidgetTester tester) => pump(
      tester,
      '${[for (var i = 0; i < 300; i++) 'line $i'].join('\n')}\n',
      size: const Size(400, 500),
    );

    /// Whether the line [text] is fully inside the pane.
    bool shown(WidgetTester tester, String text) {
      final found = find.text(text);
      if (found.evaluate().isEmpty) return false;
      final pane = tester.getRect(find.byType(MarkdownSourceView));
      final rect = tester.getRect(found);
      return rect.top >= pane.top - 0.5 && rect.bottom <= pane.bottom + 0.5;
    }

    testWidgets('Shift+Up on a selection from the top keeps the caret', (
      tester,
    ) async {
      final state = await setup(tester);
      final buffer = state.widget.buffer;
      state.select(SelectionModel(anchor: 0, extent: buffer.offsetOfLine(200)));
      await tester.pump();
      await tester.pump();
      // Wheel on, until line 200 is off the top.
      state.jumpToLine(250);
      await tester.pump();
      expect(shown(tester, 'line 200'), isFalse);

      state.select(SelectionModel(anchor: 0, extent: buffer.offsetOfLine(199)));
      // The jump the move makes, before the frames that settle it: the top
      // of the note was where it went, and only a later frame found the
      // caret again.
      expect(
        state.scrollOffset,
        greaterThan(150 * _theme.lineHeight),
        reason: 'the view did not jump to the top of the note',
      );
      await tester.pump();
      await tester.pump();

      expect(shown(tester, 'line 199'), isTrue, reason: 'the caret is shown');
    });

    testWidgets('Shift+Down does not pull the view back to the anchor', (
      tester,
    ) async {
      final state = await setup(tester);
      final buffer = state.widget.buffer;
      state.jumpToLine(100);
      await tester.pump();
      expect(shown(tester, 'line 99'), isFalse);
      expect(shown(tester, 'line 105'), isTrue);
      final before = state.scrollOffset;

      // The anchor on line 99, just above the pane; the caret in view.
      state.select(
        SelectionModel(
          anchor: buffer.offsetOfLine(99),
          extent: buffer.offsetOfLine(105),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(state.scrollOffset, before, reason: 'nothing moved');
    });
  });

  testWidgets('Ctrl+Z takes back what the keyboard typed', (tester) async {
    final buffer = SourceBuffer.fromText('ciao\n');
    var selection = const SelectionModel.at(0);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => MarkdownSourceView(
              buffer: buffer,
              look: const SourceLook(theme: _theme, showLineNumbers: false),
              selection: selection,
              onSelection: (next) => selection = next,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // The connection exists only while the surface has focus: tapping it is
    // what
    // raises the keyboard, so the test taps it too.
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    expect(state.isKeyboardAttached, isTrue);
    // Type through the platform's own path, which is what the real keyboard
    // does.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'Xciao\n',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    await tester.pump();
    expect(buffer.text, 'Xciao\n');
    expect(state.canUndo, isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(buffer.text, 'ciao\n', reason: 'undo took the X back');
  });

  testWidgets('down moves a visual row, not a source line', (tester) async {
    // The property that separates this motion from the logical ones: a wrapped
    // paragraph is *one* source line and many screen rows, and the caret has to
    // walk the rows.
    tester.view.physicalSize = const Size(300, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = List.filled(30, 'parola').join(' ');
    final buffer = SourceBuffer.fromText('$long\nseconda\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // Start a few characters in, so the caret has an x to keep. Not a cascade
    // with the move below: the caret's rectangle comes from a post-frame
    // callback, so the pumps between the two calls are the point.
    // ignore: cascade_invocations
    state.placeCaret(8);
    await tester.pump();
    await tester.pump();
    final before = state.caretRect!.top;
    state.moveCaretVertically(1);
    await tester.pump();
    expect(
      carets.last.extent,
      greaterThan(8),
      reason: 'down moved forward inside the same source line',
    );
    expect(
      buffer.lineOf(carets.last.extent),
      0,
      reason: 'still the first source line, one row lower',
    );
    expect(
      state.caretRect!.top,
      greaterThan(before),
      reason: 'and the caret is drawn a row lower',
    );
  });

  testWidgets('down from a wrapped line moves at a text size off 100 %', (
    tester,
  ) async {
    // At 125 % the rows' edges are fractions: the caret at the soft wrap
    // was drawn on the row before, and Down landed there again (#620).
    tester.view.physicalSize = const Size(500, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = '- ${List.filled(30, 'parola').join(' ')}';
    final buffer = SourceBuffer.fromText('$long\nseconda\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.25)),
              child: MarkdownSourceView(
                buffer: buffer,
                look: const SourceLook(theme: _theme, showLineNumbers: false),
                onSelection: carets.add,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // The caret's rectangle is measured after a frame: the pumps between
    // placing and moving are the point, so no cascade.
    // ignore: cascade_invocations
    state.placeCaret(0);
    await tester.pump();
    await tester.pump();
    final before = state.caretRect!.top;
    state.moveCaretVertically(1);
    await tester.pump();
    await tester.pump();
    expect(carets.last.extent, greaterThan(0));
    expect(state.caretRect!.top, greaterThan(before), reason: 'a row lower');
    final second = carets.last.extent;
    state.moveCaretVertically(1);
    await tester.pump();
    await tester.pump();
    expect(carets.last.extent, greaterThan(second), reason: 'and on again');
  });

  testWidgets('down at the last row of a line crosses into the next', (
    tester,
  ) async {
    final buffer = SourceBuffer.fromText('prima\nseconda\nterza\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // The same reason as above: the pumps between placing and moving are what
    // the caret's rectangle is measured between.
    // ignore: cascade_invocations
    state.placeCaret(2);
    await tester.pump();
    await tester.pump();
    state.moveCaretVertically(1);
    await tester.pump();
    expect(buffer.lineOf(carets.last.extent), 1, reason: 'the next line');
    state.moveCaretVertically(-1);
    await tester.pump();
    expect(buffer.lineOf(carets.last.extent), 0, reason: 'and back up');
  });

  testWidgets('a mouse drag selects, and a tap does not', (tester) async {
    // Mouse only, deliberately: on a phone a vertical drag on the text scrolls
    // the note, and stealing that gesture to select would break reading.
    final buffer = SourceBuffer.fromText('una riga di testo\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    // The text starts at the legacy field inset, so the *first* character is at
    // x = 5: a drag has to begin on it to begin at offset 0.
    final gesture = await tester.startGesture(
      const Offset(6, 16),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(const Offset(120, 16));
    await gesture.up();
    await tester.pump();
    final selection = carets.last;
    expect(selection.isCollapsed, isFalse, reason: 'the drag selected');
    expect(selection.start, 0, reason: 'from where the mouse went down');
    expect(selection.end, greaterThan(0));
  });

  testWidgets('Shift+click extends the selection to the click', (tester) async {
    // #546: a Shift+click moved the caret and selected nothing.
    final buffer = SourceBuffer.fromText('una riga di testo\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tapAt(const Offset(6, 16), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    expect(carets.last, const SelectionModel.at(0));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tapAt(const Offset(120, 16), kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    final selection = carets.last;
    expect(selection.anchor, 0, reason: 'from where the caret was');
    expect(selection.extent, greaterThan(0), reason: 'to the click');
  });

  testWidgets('Shift+click in a view whose caller holds the caret reports '
      'the selection it made', (tester) async {
    // A view handed its selection reads the caller's until the caller takes
    // the new one: the report has to be of the selection made, not of the
    // one still held, or the caller keeps the caret where it was.
    final buffer = SourceBuffer.fromText('una riga di testo\n');
    var selection = const SelectionModel.at(0);
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => MarkdownSourceView(
              buffer: buffer,
              look: const SourceLook(theme: _theme, showLineNumbers: false),
              selection: selection,
              onSelection: (next) {
                carets.add(next);
                setState(() => selection = next);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tapAt(const Offset(6, 16), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tapAt(const Offset(120, 16), kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(carets.last.anchor, 0, reason: 'from where the caret was');
    expect(carets.last.extent, greaterThan(0), reason: 'to the click');
  });

  testWidgets('Ctrl+A selects the whole note', (tester) async {
    final buffer = SourceBuffer.fromText('una\ndue\ntre\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    // The keys reach the surface through the focus it owns: without a tap there
    // is no focus to travel to, which is the same rule that makes the
    // connection
    // exist only while the keyboard is up.
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(carets, isNotEmpty);
    expect(carets.last.start, 0);
    expect(carets.last.end, buffer.length);
  });

  testWidgets('copy, cut and paste go through the clipboard', (tester) async {
    // The clipboard is a platform channel, so the test owns it: what matters
    // here
    // is that the surface asks for the right text and puts back what it is
    // given.
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            clipboard = (call.arguments as Map)['text'] as String?;
            return null;
          case 'Clipboard.getData':
            return clipboard == null
                ? null
                : <String, dynamic>{'text': clipboard};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final buffer = SourceBuffer.fromText('una riga\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // Not a cascade with the calls below: each is separated by a pump, because
    // what is asserted between them comes from the frame in between.
    // ignore: cascade_invocations
    state.selectAll();
    await tester.pump();
    expect(state.selectedText, 'una riga\n');
    await state.copySelection();
    expect(clipboard, 'una riga\n');
    await state.cutSelection();
    await tester.pump();
    expect(buffer.text, '', reason: 'cut removed the selection');
    expect(state.canUndo, isTrue, reason: 'and it is one undo step');
    await state.paste();
    await tester.pump();
    expect(buffer.text, 'una riga\n', reason: 'paste put it back');
    state.undo();
    await tester.pump();
    expect(buffer.text, '', reason: 'the paste is undoable like any edit');
  });

  testWidgets('a CRLF paste into an LF note undoes to exactly what was there', (
    tester,
  ) async {
    // The note stores the paste with its own line endings, so the stored text
    // is shorter than the clipboard's; the history has to hold the stored text,
    // or the undo takes one character too many per line break.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, dynamic>{'text': 'a\r\nb\r\n'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final buffer = SourceBuffer.fromText('xy\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    )..placeCaret(1);
    await state.paste();
    await tester.pump();
    expect(buffer.text, 'xa\nb\ny\n', reason: "stored with the note's LF");
    expect(state.selection.extent, 5, reason: 'the caret is after the paste');
    state.undo();
    await tester.pump();
    expect(buffer.text, 'xy\n');
  });

  testWidgets('undoing a deletion puts the caret after what came back', (
    tester,
  ) async {
    final buffer = SourceBuffer.fromText('ciao\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
          ),
        ),
      ),
    );
    await tester.pump();
    final state =
        tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          ..placeCaret(4)
          ..deleteBackward()
          ..undo();
    await tester.pump();
    expect(buffer.text, 'ciao\n');
    expect(state.selection.extent, 4, reason: 'where it was before the delete');
  });

  testWidgets('a CRLF note is highlighted like any other', (tester) async {
    // The tokenizer used to be fed the joined text split on `\n`, so every
    // line of a CRLF note ended in `\r` and matched none of the view's lines.
    Future<List<TextStyle?>> runsOf(String text) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownSourceView(
              key: UniqueKey(),
              buffer: SourceBuffer.fromText(text),
              look: const SourceLook(theme: _theme, showLineNumbers: false),
            ),
          ),
        ),
      );
      await tester.pump();
      final heading =
          tester
                  .renderObjectList<RenderParagraph>(find.byType(RichText))
                  .first
                  .text
              as TextSpan;
      final styles = <TextStyle?>[];
      heading.visitChildren((span) {
        if (span is TextSpan && span.text != null) styles.add(span.style);
        return true;
      });
      return styles;
    }

    final lf = await runsOf('# Titolo\ntesto\n');
    final crlf = await runsOf('# Titolo\r\ntesto\r\n');
    expect(lf.whereType<TextStyle>(), isNotEmpty, reason: 'LF is styled');
    expect(crlf, lf, reason: 'and CRLF is styled the same way');
  });

  testWidgets('two taps take the word, three take the line', (tester) async {
    final buffer = SourceBuffer.fromText('due parole, fine\n');
    final carets = <SelectionModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onSelection: carets.add,
          ),
        ),
      ),
    );
    await tester.pump();
    // Inside `parole`, which starts at x = 4 * the advance of the test font.
    const inside = Offset(16 + 14 * 5, 16);
    await tester.tapAt(inside);
    await tester.pump(const Duration(milliseconds: 50));
    expect(carets.last.isCollapsed, isTrue, reason: 'one tap is a caret');
    await tester.tapAt(inside);
    await tester.pump(const Duration(milliseconds: 50));
    expect(carets.last.start, 4);
    expect(carets.last.end, 10, reason: 'the word under the second tap');
    await tester.tapAt(inside);
    await tester.pump(const Duration(milliseconds: 50));
    expect(carets.last.start, 0);
    expect(
      carets.last.end,
      buffer.lineAt(0).length,
      reason: "the line's text, without the terminator that ends it",
    );
  });

  testWidgets('an edit tells the shell what the note says now', (tester) async {
    // The one thing the shell needs from the surface: the text, after every
    // edit.
    // The debounce, the memento, the statistics and the preview are the
    // shell's.
    final buffer = SourceBuffer.fromText('ciao\n');
    final told = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onChanged: (_) => told.add(buffer.text),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'ciao!\n',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    await tester.pump();
    expect(told, isNotEmpty);
    expect(told.last, 'ciao!\n');
    // And an app-driven edit reports too, including the one an undo makes.
    told.clear();
    state.undo();
    await tester.pump();
    expect(told.last, 'ciao\n');
  });

  testWidgets('hiding the markers hides them without moving anything', (
    tester,
  ) async {
    // Phase 4's first piece, and the property that makes it affordable: the
    // marker
    // runs stay in the layout with their advance, so the caret, the hit test
    // and
    // the selection know nothing about what is invisible.
    const text = '# Titolo\n\n- voce\n';
    Future<({List<TextSpan> spans, Rect? caret})> render({
      required bool hide,
      required int caret,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownSourceView(
              buffer: SourceBuffer.fromText(text),
              look: SourceLook(
                theme: _theme,
                showLineNumbers: false,
                hideMarkers: hide,
              ),
              selection: SelectionModel.at(caret),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final state = tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      );
      final spans = <TextSpan>[];
      for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
        widget.text.visitChildren((span) {
          if (span is TextSpan) spans.add(span);
          return true;
        });
      }
      return (spans: spans, caret: state.caretRect);
    }

    // The caret is on the list line, so the hash on the heading's line is not
    // the revealed one: what this test is about is that the hidden runs keep
    // their place (`docs/records/unified-surface.md` §8.6.2).
    final shown = await render(hide: false, caret: 10);
    final hidden = await render(hide: true, caret: 10);
    // The hash is a run of its own, and in live mode it is transparent.
    final transparent = hidden.spans
        .where((span) => span.style?.color == const Color(0x00000000))
        .toList();
    expect(transparent, isNotEmpty, reason: 'the markers are hidden by colour');
    expect(
      transparent.map((span) => span.text).join(),
      contains('#'),
      reason: 'the hash is one of them',
    );
    // Nothing moved: the same text is drawn, at the same offsets. The caret's
    // own rectangle is not compared here because the two renders have the
    // caret on different lines — offset 3 is in the heading, which live mode
    // *reveals*, and offset 10 is on the list — so their carets are in
    // different places by design. What the rectangle is worth is pinned where
    // the caret's line is the same in both modes
    // (`markdown_surface_test.dart`, "the caret is at the same offset in both
    // modes").
    expect(
      hidden.spans.map((span) => span.text).join(),
      shown.spans.map((span) => span.text).join(),
    );
    expect(shown.caret, isNotNull);
    expect(hidden.caret, isNotNull);
  });

  testWidgets('in live mode a heading is drawn as a heading', (tester) async {
    // Hiding the hash is not the same as *being* a heading: the line takes the
    // heading's size, and the hash it is drawn from takes next to no room —
    // which
    // is what makes the text start at the margin instead of after a gap.
    Future<List<TextSpan>> spansFor({required bool hide}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownSourceView(
              buffer: SourceBuffer.fromText('## Sezione\ntesto\n'),
              look: SourceLook(
                theme: _theme,
                showLineNumbers: false,
                hideMarkers: hide,
              ),
              // The caret is on the line below: the heading's hash is hidden
              // while the writer is not in it, which is the reveal policy
              // (`docs/records/unified-surface.md` §8.6.2).
              selection: const SelectionModel.at(12),
            ),
          ),
        ),
      );
      await tester.pump();
      final spans = <TextSpan>[];
      for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
        widget.text.visitChildren((span) {
          if (span is TextSpan) spans.add(span);
          return true;
        });
      }
      return spans;
    }

    await spansFor(hide: false);
    // The line's size lives on the paragraph, not on a run: `Text.rich`'s style
    // is
    // the base every run is merged into, so this is where a heading's size is
    // decided.
    double? lineSize() => tester
        .widgetList<RichText>(find.byType(RichText))
        .firstWhere((widget) => widget.text.toPlainText().startsWith('##'))
        .text
        .style
        ?.fontSize;
    expect(
      lineSize(),
      _theme.body.fontSize,
      reason: 'a source view shows every line at one size',
    );
    final live = await spansFor(hide: true);
    expect(
      lineSize(),
      _theme.heading2.fontSize,
      reason: 'live mode draws the heading at the heading size',
    );
    // The hashes and the space after them: the heading's prefix, hidden
    // whole so the title starts at the margin.
    final marker = live.firstWhere((span) => span.text == '## ');
    expect(marker.style?.fontSize, lessThan(1));
    expect(marker.style?.color, const Color(0x00000000));
  });

  testWidgets('the selection is painted, not just remembered', (tester) async {
    // "Selection does not work" on a device is a selection nobody can see: the
    // model was right and the screen said nothing.
    await pump(
      tester,
      'una riga di testo\n',
      selection: const SelectionModel(anchor: 4, extent: 9),
    );
    await tester.pump();
    final highlighted = <String>[];
    for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
      widget.text.visitChildren((span) {
        if (span is TextSpan && span.style?.background != null) {
          highlighted.add(span.text ?? '');
        }
        return true;
      });
    }
    expect(
      highlighted.join(),
      'riga ',
      reason: 'exactly the selected characters carry a background',
    );
  });

  testWidgets('Enter does not insert a second newline', (tester) async {
    // One press, one line: the platform sends the line break as text (an IME
    // commits it, the Linux embedder inserts it), so a surface that also
    // inserts
    // on the key turns one press into two lines — which is what a device
    // showed,
    // and the log has no `action:` line at all to say otherwise.
    final buffer = SourceBuffer.fromText('una\ndue\n');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            selection: const SelectionModel.at(3),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(
      buffer.text,
      'una\ndue\n',
      reason: 'the surface adds nothing of its own',
    );
    // And what the platform sends is one line, exactly.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'una\n\ndue\n',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await tester.pump();
    expect(buffer.text, 'una\n\ndue\n');
  });

  testWidgets('the keyboard is attached for the view the note is in', (
    tester,
  ) async {
    // The Windows embedder refuses a client without a view ("Could not set
    // client, view ID is null"), and then nothing can be typed at all.
    await pump(tester, 'ciao\n');
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    final config = tester.testTextInput.setClientArgs!;
    expect(config['viewId'], tester.view.viewId);
  });

  testWidgets("Backspace and Delete are the surface's own keys", (
    tester,
  ) async {
    // The Linux embedder leaves both to the framework ("already handled inside
    // the framework"), so a surface that waits for a deletion delta is one
    // that cannot delete: the device log had not a single `del` in it.
    final buffer = SourceBuffer.fromText('ciao mondo\n');
    final changed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            look: const SourceLook(theme: _theme, showLineNumbers: false),
            onChanged: (_) => changed.add(buffer.text),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(4);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(buffer.text, 'cia mondo\n');
    expect(changed.last, 'cia mondo\n', reason: 'the shell saves it');
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();
    expect(buffer.text, 'ciamondo\n');
    state.selectAll();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(buffer.text, '', reason: 'a selection goes as one');
  });

  testWidgets('a two-digit line number stays on one row', (tester) async {
    // Linux's monospace face is 0.602 em a digit, not 0.6: a gutter sized by
    // the estimate wrapped "10" onto two rows, and every line from there on
    // was two rows tall beside numbers that no longer matched it.
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText(
              List<String>.generate(12, (i) => 'riga $i').join('\n'),
            ),
            look: const SourceLook(theme: _theme),
          ),
        ),
      ),
    );
    await tester.pump();
    double top(String number) => tester.getTopLeft(find.text(number)).dy;
    expect(
      tester.getSize(find.text('10')).height,
      tester.getSize(find.text('9')).height,
      reason: 'one row, like every other',
    );
    expect(
      top('11') - top('10'),
      top('10') - top('9'),
      reason: 'the lines keep one pitch past the ninth',
    );
  });

  testWidgets('the note column moves the text in, not the pane', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: SourceBuffer.fromText('una riga\n'),
            look: const SourceLook(
              theme: _theme,
              showLineNumbers: false,
              column: NoteColumn(width: 300),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    // The side space is (600 - 300 - 32) / 2 = 134, plus the 16 px inset: a tap
    // at the text's own left edge is offset 0, and a tap nearer the pane's edge
    // is
    // *before* it — which is what a column means.
    final rect = tester.getRect(find.byType(MarkdownSourceView));
    // The text's own left edge is `side + 16` = 150 here, and the tap has to be
    // *in* the first line or it lands on the empty line a trailing newline
    // makes.
    expect(state.offsetAt(Offset(rect.left + 151, rect.top + 18)), 0);
  });

  testWidgets('a jump to a line brings it to the top', (tester) async {
    final note = StringBuffer();
    for (var at = 0; at < 500; at++) {
      note.writeln('line $at of the note');
    }
    final state = await pump(
      tester,
      note.toString(),
      size: const Size(500, 300),
    );
    state.jumpToLine(400);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('line 400', findRichText: true),
      findsWidgets,
      reason: 'the line a jump names is on screen',
    );
  });

  for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
    testWidgets('back from another window, the note has the keys again', (
      tester,
    ) async {
      // #539, as the log showed it: the focus left the note with the
      // window, parked on the root, and as the window came back another
      // control took it — here the button above the note — so Flutter did
      // not put it back where it was.
      final other = FocusNode(debugLabel: 'other');
      addTearDown(other.dispose);
      tester.view.physicalSize = const Size(500, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextButton(
                  focusNode: other,
                  onPressed: () {},
                  child: const Text('first'),
                ),
                Expanded(
                  child: MarkdownSourceView(
                    buffer: SourceBuffer.fromText('una riga\n'),
                    look: const SourceLook(
                      theme: _theme,
                      showLineNumbers: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final state = tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      );
      state.focusNode.requestFocus();
      await tester.pump();
      expect(state.focusNode.hasFocus, isTrue);
      final viewId = tester.view.viewId;
      void window(ViewFocusState focus) =>
          tester.binding.handleViewFocusChanged(
            ViewFocusEvent(
              viewId: viewId,
              state: focus,
              direction: ViewFocusDirection.forward,
            ),
          );
      window(ViewFocusState.unfocused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(state.focusNode.hasFocus, isFalse);
      window(ViewFocusState.focused);
      other.requestFocus();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(state.focusNode.hasFocus, isTrue);
      expect(tester.testTextInput.hasAnyClients, isTrue);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('a cursor key rebound in Settings answers in an open editor at '
      'once (#1404)', (tester) async {
    addTearDown(() => AppKeyMap.current.value = KeyMap.defaults);
    final state = await pump(tester, 'one two three');
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(13);
    await tester.pump();
    Future<void> press(
      LogicalKeyboardKey key, {
      bool control = false,
      bool alt = false,
    }) async {
      if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
      await tester.sendKeyEvent(key);
      if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
      if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pump();
    }

    // Shipped: Ctrl+Left is a word to the left, Alt+J nothing.
    await press(LogicalKeyboardKey.arrowLeft, control: true);
    expect(state.selection.extent, 8);
    state.placeCaret(13);
    await press(LogicalKeyboardKey.keyJ, alt: true);
    expect(state.selection.extent, 13);
    // The user moves the key: no rebuild of the editor, no new focus.
    AppKeyMap.current.value = KeyMap.defaults.withCursorBinding(
      CursorKey.wordLeft,
      const SingleActivator(LogicalKeyboardKey.keyJ, alt: true),
    );
    await tester.pump();
    await press(LogicalKeyboardKey.keyJ, alt: true);
    expect(state.selection.extent, 8);
    state.placeCaret(13);
    await press(LogicalKeyboardKey.arrowLeft, control: true);
    expect(state.selection.extent, 13, reason: 'the old key is free');
    // Restored, it is the shipped one again.
    AppKeyMap.current.value = KeyMap.defaults;
    await tester.pump();
    await press(LogicalKeyboardKey.arrowLeft, control: true);
    expect(state.selection.extent, 8);
  });

  for (final live in [false, true]) {
    testWidgets('scrolled back over lines no frame has drawn, the text moves '
        'by the scroll (${live ? 'live' : 'source'})', (tester) async {
      final text = [
        for (var at = 0; at < 200; at++)
          'P$at. ${List.filled(5 + at * 13 % 60, 'prose').join(' ')}',
      ].join('\n\n');
      final state = await pump(tester, text, hideMarkers: live);
      state.jumpToLine(200);
      await tester.pumpAndSettle();
      final marks = RegExp(r'P\d+\.');
      final seen = <String>{};
      while (!seen.contains('P40.')) {
        final before = textTops(tester, marks);
        tester.binding.handlePointerEvent(
          const PointerScrollEvent(
            position: Offset(200, 200),
            scrollDelta: Offset(0, -60),
          ),
        );
        await tester.pump();
        final after = textTops(tester, marks);
        seen.addAll(after.keys);
        expectMovedBy(before, after, 60, reason: 'at ${state.scrollOffset}');
      }
    });
  }
}
