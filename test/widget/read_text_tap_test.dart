// A tap on the read view's text that nothing else takes (`onTapText`): the
// one a book answers by hiding and showing its controls. It is given only
// what no link, mark, selection, scroll or mouse click already has.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katex_dart/katex_dart.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/markdown/render/read_text_tap.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/preview/math_cache.dart';

/// A cache that renders in-line, as the preview's own tests do.
MathCache _syncCache() => MathCache(
  renderer: (tex, {required displayMode}) =>
      renderToBox(tex, options: KatexOptions(displayMode: displayMode)),
);

/// A note long enough to scroll in a 400x600 pane: the first paragraph is a
/// link, the rest are plain.
String _note() {
  final buffer = StringBuffer()
    ..writeln('[the link](u)')
    ..writeln();
  for (var at = 0; at < 60; at++) {
    buffer
      ..writeln('Paragraph $at is plain words and nothing more.')
      ..writeln('Its second line continues the paragraph.')
      ..writeln();
  }
  return buffer.toString();
}

/// What the view reported while a test ran.
final class _Heard {
  int taps = 0;
  final List<String?> links = [];
  final List<int> marks = [];
}

Future<MarkdownReadViewState> _pump(
  WidgetTester tester,
  _Heard heard, {
  bool listening = true,
  bool selectable = true,
  List<BlockMark> marks = const [],
}) async {
  tester.view.physicalSize = const Size(400, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownReadView(
          buffer: SourceBuffer.fromText(_note()),
          parser: ReadParser(),
          mathCache: _syncCache(),
          selectionActions: selectable ? const [] : null,
          onTapText: listening ? () => heard.taps++ : null,
          onTapLink: (text, href) => heard.links.add(href),
          marks: marks,
          onTapMark: (start, end, at) => heard.marks.add(start),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(MarkdownReadView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// The centre of the first line of the paragraph numbered [at].
Offset _paragraph(WidgetTester tester, int at) => tester.getCenter(
  find.textContaining('Paragraph $at is plain', findRichText: true),
);

void main() {
  for (final selectable in [true, false]) {
    final where = selectable ? 'with selection' : 'without selection';

    group('a tap on the text, $where', () {
      testWidgets('on plain text calls onTapText once', (tester) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        await tester.tapAt(_paragraph(tester, 1));
        await tester.pumpAndSettle();
        expect(heard.taps, 1);
        // The next one is another tap.
        await tester.tapAt(_paragraph(tester, 2));
        await tester.pumpAndSettle();
        expect(heard.taps, 2);
      });

      testWidgets("of a stylus is a tap's", (tester) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        await tester.tapAt(
          _paragraph(tester, 1),
          kind: PointerDeviceKind.stylus,
        );
        await tester.pumpAndSettle();
        expect(heard.taps, 1);
      });

      testWidgets('on a link follows it and is not heard', (tester) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        await tester.tapOnText(find.textRange.ofSubstring('the link'));
        await tester.pumpAndSettle();
        expect(heard.links, ['u']);
        expect(heard.taps, 0);
      });

      testWidgets('on a mark calls onTapMark and is not heard', (tester) async {
        final heard = _Heard();
        await _pump(
          tester,
          heard,
          selectable: selectable,
          marks: [(line: 2, chars: null, highlight: null)],
        );
        await tester.tapAt(_paragraph(tester, 0));
        await tester.pumpAndSettle();
        expect(heard.marks, [2]);
        expect(heard.taps, 0);
        // Beside it, the text is still the view's.
        await tester.tapAt(_paragraph(tester, 1));
        await tester.pumpAndSettle();
        expect(heard.taps, 1);
      });

      testWidgets('of a mouse is a click, and is not heard', (tester) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        await tester.tapAt(
          _paragraph(tester, 1),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(heard.taps, 0);
      });

      testWidgets('that drags the page scrolls it and is not heard', (
        tester,
      ) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        final from = _paragraph(tester, 1);
        await tester.dragFrom(from, const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(_position(tester).pixels, greaterThan(100));
        expect(heard.taps, 0);
      });

      testWidgets('with two fingers is a pinch, and is not heard', (
        tester,
      ) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        final at = _paragraph(tester, 1);
        final first = await tester.startGesture(at - const Offset(20, 0));
        final second = await tester.startGesture(at + const Offset(20, 0));
        await first.up();
        await second.up();
        await tester.pumpAndSettle();
        expect(heard.taps, 0);
      });

      testWidgets('that stops a fling stops it and is not heard', (
        tester,
      ) async {
        final heard = _Heard();
        await _pump(tester, heard, selectable: selectable);
        await tester.fling(
          find.byType(MarkdownReadView),
          const Offset(0, -300),
          2000,
        );
        await tester.pump(const Duration(milliseconds: 50));
        final position = _position(tester);
        expect(position.isScrollingNotifier.value, isTrue);

        // Whatever text is on the page now, at the middle of the pane.
        final at = tester.getCenter(find.byType(MarkdownReadView));
        await tester.tapAt(at);
        final stopped = position.pixels;
        await tester.pumpAndSettle();
        expect(position.pixels, stopped);
        expect(heard.taps, 0);

        // The page at rest, the same tap is a tap.
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        expect(heard.taps, 1);
      });
    });
  }

  testWidgets('a long press selects and is not heard', (tester) async {
    final heard = _Heard();
    final state = await _pump(tester, heard);
    await tester.longPressAt(_paragraph(tester, 1));
    await tester.pumpAndSettle();
    expect(state.selection, isNotNull);
    expect(heard.taps, 0);
  });

  testWidgets('with a selection, a tap clears it and is not heard', (
    tester,
  ) async {
    final heard = _Heard();
    final state = await _pump(tester, heard);
    await tester.longPressAt(_paragraph(tester, 1));
    await tester.pumpAndSettle();
    expect(state.selection, isNotNull);

    await tester.tapAt(_paragraph(tester, 3));
    await tester.pumpAndSettle();
    expect(state.selection, isNull);
    expect(heard.taps, 0);

    // The selection gone, the next tap is the view's.
    await tester.tapAt(_paragraph(tester, 3));
    await tester.pumpAndSettle();
    expect(heard.taps, 1);
  });

  testWidgets('without onTapText taps are as they were', (tester) async {
    final heard = _Heard();
    await _pump(tester, heard, listening: false);
    expect(find.byType(ReadTextTap), findsNothing);
    await tester.tapAt(_paragraph(tester, 1));
    await tester.tapOnText(find.textRange.ofSubstring('the link'));
    await tester.pumpAndSettle();
    expect(heard.links, ['u']);
    expect(heard.taps, 0);
  });
}
