// The iOS floating cursor and the platform magnifier on the source surface
// (#1399): the space bar held down as a trackpad moves the caret and draws a
// floating one, and a finger dragging a handle, or the caret, is shown the
// platform's loupe.
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/touch_selection.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_floating_cursor.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';

import '../fakes/fake_embedder.dart';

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

/// Column [column] of line [line], as the view lays the text out (14 px a
/// glyph, a 5 px inset, an 8 px top margin, 21 px rows).
Offset _at(int line, int column) =>
    Offset(5 + column * 14.0 + 7, 8 + line * 21.0 + 10);

/// Which unified mode a body is being run in: the same tests, twice.
enum _Mode { source, live }

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester,
  String text, {
  bool live = false,
  bool typewriter = false,
}) async {
  tester.view.physicalSize = const Size(700, 500);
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
            hideMarkers: live,
          ),
          behaviour: SourceBehaviour(typewriter: typewriter),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// What the iOS keyboard sends while the space bar is a trackpad.
Future<void> _floating(
  WidgetTester tester,
  String state, [
  Offset at = Offset.zero,
]) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.textInput.name,
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('TextInputClient.updateFloatingCursor', <dynamic>[
        -1,
        'FloatingCursorDragState.$state',
        <String, dynamic>{'X': at.dx, 'Y': at.dy},
      ]),
    ),
    (_) {},
  );
  await tester.pump();
}

final Finder _floatingCaret = find.byKey(SourceFloatingCursor.caretKey);

void main() {
  /// The same test in `source` and in `live` (#246).
  void both(
    String name,
    Future<void> Function(WidgetTester tester, _Mode mode) body,
  ) {
    for (final mode in _Mode.values) {
      testWidgets('$name (${mode.name})', (tester) => body(tester, mode));
    }
  }

  group('the floating cursor', () {
    both('moves the caret and draws a floating one, which settles on release', (
      tester,
      mode,
    ) async {
      final state = await _pump(
        tester,
        'una parola sola\nseconda riga qui\nterza\n',
        live: mode == _Mode.live,
      );
      await tester.tapAt(_at(0, 2));
      await tester.pump();
      expect(state.selection.extent, 2);
      expect(_floatingCaret, findsNothing);

      await _floating(tester, 'start');
      expect(_floatingCaret, findsOneWidget);
      expect(state.selection.extent, 2, reason: 'nothing moved yet');

      // Five glyphs to the right, then a row down.
      await _floating(tester, 'update', const Offset(5 * 14.0, 0));
      expect(state.selection.extent, 7);
      await _floating(tester, 'update', const Offset(5 * 14.0, 21));
      const line1 = 'una parola sola\n'.length;
      expect(state.selection.extent, line1 + 7);
      expect(_floatingCaret, findsOneWidget);
      final caret = state.caretRect!;
      final drawn = tester.getRect(_floatingCaret);
      expect(drawn.center.dy, closeTo(caret.center.dy, 1));
      expect(drawn.center.dx, closeTo(caret.center.dx, 7));

      await _floating(tester, 'end');
      await tester.pumpAndSettle();
      expect(_floatingCaret, findsNothing);
      expect(state.selection.isCollapsed, isTrue);
      expect(state.selection.extent, line1 + 7);
    });

    both('is kept inside the visible note', (tester, mode) async {
      const text = 'una parola sola\nseconda riga qui\nterza\n';
      final state = await _pump(tester, text, live: mode == _Mode.live);
      await tester.tapAt(_at(0, 2));
      await tester.pump();
      await _floating(tester, 'start');
      await _floating(tester, 'update', const Offset(-5000, -5000));
      expect(state.selection.extent, 0);
      final note = tester.getRect(find.byType(CustomScrollView));
      expect(note.contains(tester.getCenter(_floatingCaret)), isTrue);
      await _floating(tester, 'update', const Offset(5000, 5000));
      expect(state.selection.extent, text.length);
      expect(note.contains(tester.getCenter(_floatingCaret)), isTrue);
      await _floating(tester, 'end');
      await tester.pumpAndSettle();
      expect(_floatingCaret, findsNothing);
    });

    both('a start and an end with no move leaves the caret where it was', (
      tester,
      mode,
    ) async {
      final state = await _pump(
        tester,
        'una parola sola\n',
        live: mode == _Mode.live,
      );
      await tester.tapAt(_at(0, 4));
      await tester.pump();
      await _floating(tester, 'start');
      await _floating(tester, 'end');
      await tester.pumpAndSettle();
      expect(_floatingCaret, findsNothing);
      expect(state.selection.extent, 4);
    });

    both('follows typewriter mode and the reveal down a long note', (
      tester,
      mode,
    ) async {
      final text = List<String>.generate(80, (at) => 'riga $at').join('\n');
      final state = await _pump(
        tester,
        text,
        live: mode == _Mode.live,
        typewriter: true,
      );
      await tester.tapAt(_at(0, 2));
      await tester.pump();
      await _floating(tester, 'start');
      // The finger runs down further than the pane is tall, a row at a time.
      for (var row = 1; row <= 60; row++) {
        await _floating(tester, 'update', Offset(0, row * 21.0));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      final line = '\n'
          .allMatches(text.substring(0, state.selection.extent))
          .length;
      expect(line, greaterThan(20), reason: 'the caret went down the note');
      final pane = tester.getRect(find.byType(CustomScrollView));
      expect(
        pane.contains(state.caretRect!.center),
        isTrue,
        reason: 'the caret is on screen',
      );
      expect(
        (state.caretRect!.center.dy - pane.top) / pane.height,
        closeTo(0.5, 0.06),
        reason: 'typewriter mode keeps the row in the middle',
      );
      await _floating(tester, 'end');
      await tester.pumpAndSettle();
      expect(_floatingCaret, findsNothing);
    });
  });

  testWidgets("Android's space-bar swipe moves the caret through the IME", (
    tester,
  ) async {
    final platform = FakeEmbedder(tester, EmbedderProfile.android)..install();
    final state = await _pump(tester, 'una parola sola\nseconda riga\n');
    await tester.tapAt(_at(0, 2));
    await tester.pump();
    expect(platform.attached, isTrue);
    // Gboard sends the caret it swiped to as a selection with no text change.
    for (final offset in <int>[5, 9, 20, 3]) {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.textInput.name,
        const JSONMethodCodec().encodeMethodCall(
          MethodCall('TextInputClient.updateEditingStateWithDeltas', <dynamic>[
            -1,
            <String, dynamic>{
              'deltas': <Map<String, dynamic>>[
                <String, dynamic>{
                  'oldText': platform.text,
                  'deltaStart': -1,
                  'deltaEnd': -1,
                  'deltaText': '',
                  'selectionBase': offset,
                  'selectionExtent': offset,
                  'composingBase': -1,
                  'composingExtent': -1,
                },
              ],
            },
          ]),
        ),
        (_) {},
      );
      await tester.pump();
      expect(state.selection.extent, offset);
      expect(state.selection.isCollapsed, isTrue);
    }
  });

  group('the magnifier', () {
    final magnifier = find.byType(TextMagnifier);

    /// Presses on the end handle of the word under a long press.
    Future<TestGesture> grabEndHandle(
      WidgetTester tester, {
      PointerDeviceKind kind = PointerDeviceKind.touch,
      int line = 0,
    }) async {
      await tester.longPressAt(_at(line, 6));
      await tester.pumpAndSettle();
      final handle = tester.getCenter(
        find.byKey(const ValueKey(SelectionHandle.end)),
      );
      return await tester.startGesture(handle, kind: kind);
    }

    both('follows a handle dragged by a finger, and goes on release', (
      tester,
      mode,
    ) async {
      final state = await _pump(
        tester,
        'una parola sola\n',
        live: mode == _Mode.live,
      );
      expect(magnifier, findsNothing);
      final gesture = await grabEndHandle(tester);
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      expect(magnifier, findsOneWidget);
      final first = tester.getTopLeft(magnifier);
      await gesture.moveBy(const Offset(3 * 14.0, 0));
      await tester.pump();
      expect(state.selection.end, greaterThan(11));
      expect(magnifier, findsOneWidget);
      expect(
        tester.getTopLeft(magnifier).dx,
        greaterThan(first.dx),
        reason: 'it moves with the drag',
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(magnifier, findsNothing);
      expect(find.byKey(const ValueKey(SelectionHandle.end)), findsOneWidget);
    });

    testWidgets('is over the caret line, above the finger', (tester) async {
      final state = await _pump(
        tester,
        '\n\n\n\n\n\nuna parola sola\nseconda riga\n',
      );
      final gesture = await grabEndHandle(tester, line: 6);
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      final caret = state.caretRectAt(state.selection.end)!;
      final loupe = tester.getRect(magnifier);
      expect(loupe.bottom, lessThan(caret.top + 1));
      expect(loupe.center.dx, closeTo(caret.center.dx, 40));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('goes when the drag is cancelled', (tester) async {
      await _pump(tester, 'una parola sola\n');
      final gesture = await grabEndHandle(tester);
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      expect(magnifier, findsOneWidget);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(magnifier, findsNothing);
    });

    testWidgets('is shown while a long press is dragged on, and goes', (
      tester,
    ) async {
      final state = await _pump(tester, 'una parola sola\n');
      final gesture = await tester.startGesture(_at(0, 6));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveTo(_at(0, 12));
      await tester.pump();
      expect(magnifier, findsOneWidget);
      expect(state.selectedText, 'parola sola');
      await gesture.up();
      await tester.pumpAndSettle();
      expect(magnifier, findsNothing);
    });

    testWidgets('is never shown for a mouse', (tester) async {
      await _pump(tester, 'una parola sola\n');
      final gesture = await grabEndHandle(
        tester,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      expect(magnifier, findsNothing);
      expect(find.byType(CupertinoTextMagnifier), findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    for (final platform in <TargetPlatform>[
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    ]) {
      testWidgets('is not built on ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await _pump(tester, 'una parola sola\n');
        final gesture = await grabEndHandle(tester);
        await gesture.moveBy(const Offset(14, 0));
        await tester.pump();
        expect(magnifier, findsNothing);
        expect(find.byType(CupertinoTextMagnifier), findsNothing);
        await gesture.up();
        await tester.pumpAndSettle();
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets("is Cupertino's on iOS", (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await _pump(tester, 'una parola sola\n');
      final gesture = await grabEndHandle(tester);
      await gesture.moveBy(const Offset(14, 0));
      await tester.pump();
      expect(find.byType(CupertinoTextMagnifier), findsOneWidget);
      expect(magnifier, findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoTextMagnifier), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
