// The overview ruler along the editor's scrollbar (#1402): the find bar's
// matches, the words the spelling flags, the headings and the caret's line,
// each at its fraction of the track, a note's folded lines taking no room, and
// nothing on a platform that has no scrollbar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_matches.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/ruler_painter.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';

const MarkdownTheme _theme = MarkdownTheme(
  body: TextStyle(fontSize: 14, height: 1.5, fontFamily: 'monospace'),
  heading1: TextStyle(fontSize: 40, height: 1.6, fontFamily: 'monospace'),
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

/// Eighty lines, a heading on the 1st and the 41st, a misspelling on the 31st.
String get _note => [
  for (var i = 0; i < 80; i++)
    if (i == 0 || i == 40)
      '# Heading $i'
    else if (i == 30)
      'a wrold here'
    else
      'line number $i of text',
].join('\n');

final class _Checker implements SpellChecker {
  const new();

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) => word != 'wrold';

  @override
  List<String> suggest(String word) => const <String>[];

  @override
  void dispose() {}
}

/// Matches that start on [lines], the one on [current] the current one.
final class _Matches extends ChangeNotifier implements SourceMatches {
  new(this.buffer, this.lines, this.current);

  final SourceBuffer buffer;
  final List<int> lines;
  final int current;

  @override
  bool get visible => true;

  @override
  Iterable<(int, int, bool)> within(int start, int end) =>
      const <(int, int, bool)>[];

  @override
  (int, int)? scopeWithin(int start, int end) => null;

  @override
  ({bool any, bool current}) startingWithin(int start, int end) {
    bool starts(int line) {
      final at = buffer.offsetOfLine(line);
      return at >= start && at < end;
    }

    return (any: lines.any(starts), current: starts(current));
  }
}

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.linux,
  SourceServices services = const SourceServices(),
  SourceBuffer? buffer,
}) async {
  tester.view.physicalSize = const Size(900, 500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: MarkdownSourceView(
          key: UniqueKey(),
          buffer: buffer ?? SourceBuffer.fromText(_note),
          look: const SourceLook(theme: _theme, showLineNumbers: false),
          services: services,
        ),
      ),
    ),
  );
  await tester.pump();
  // The headings and the spelling are read a moment after the note is shown.
  await tester.pump(const Duration(milliseconds: 600));
  // The spelling's pass hands the frame back between its slices.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// What the ruler paints: each rectangle with its colour, in order.
final class _Drawn {
  const new(this.marks);

  final List<(Rect, Color)> marks;

  bool has(Rect rect, Color color) => marks.any(
    (mark) => mark.$1 == rect && mark.$2.toARGB32() == color.toARGB32(),
  );
}

/// A canvas that keeps the rectangles drawn on it.
final class _Recorder implements Canvas {
  final List<(Rect, Color)> marks = <(Rect, Color)>[];

  @override
  void drawRect(Rect rect, Paint paint) => marks.add((rect, paint.color));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The ruler, painted onto a canvas of its own.
_Drawn _ruler(WidgetTester tester) {
  final widget = tester.widget<CustomPaint>(
    find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is RulerPainter,
    ),
  );
  final recorder = _Recorder();
  widget.painter!.paint(recorder, const Size(900, 500));
  return _Drawn(recorder.marks);
}

/// The mark of [lane] (0 headings, 1 find, 2 spelling, 3 across all of them)
/// [pixel] rows down the track.
Rect _mark(
  MarkdownSourceViewState state,
  int pixel, {
  int lane = 0,
  double height = 2,
}) {
  final track = state.editor.layout.scrollbarTrack()!;
  final width = track.width / 3;
  return Rect.fromLTWH(
    track.left + (lane == 3 ? 0 : lane) * width,
    track.top + pixel,
    lane == 3 ? track.width : width,
    height,
  );
}

/// The pixel row that [line] falls on: where its row's top stands over the
/// note's height on the scrollbar's scale.
int _pixel(MarkdownSourceViewState state, int line) {
  final layout = state.editor.layout;
  final track = layout.scrollbarTrack()!;
  final row = state.editor.folds.rowOf(line);
  return (layout.heights.offsetOf(row) *
          track.height.floor() /
          layout.scrollExtent())
      .floor();
}

Color _scheme(WidgetTester tester, Color Function(ColorScheme) of) =>
    of(Theme.of(tester.element(find.byType(MarkdownSourceView))).colorScheme);

void main() {
  testWidgets('headings are marked at their fraction of the track', (
    tester,
  ) async {
    final state = await _pump(tester);
    for (final line in [0, 40]) {
      expect(
        _ruler(tester).has(_mark(state, _pixel(state, line)), _theme.markerDim),
        isTrue,
        reason: 'line $line',
      );
    }
    expect(
      _ruler(tester).has(_mark(state, _pixel(state, 20)), _theme.markerDim),
      isFalse,
    );
  });

  testWidgets('the caret line crosses the track, and follows the caret', (
    tester,
  ) async {
    final state = await _pump(tester);
    final primary = _scheme(tester, (scheme) => scheme.primary);
    expect(_ruler(tester).has(_mark(state, 0, lane: 3), primary), isTrue);
    final line60 = SourceBuffer.fromText(_note).offsetOfLine(60);
    state.select(SelectionModel.at(line60));
    await tester.pump();
    final drawn = _ruler(tester);
    expect(
      drawn.has(_mark(state, _pixel(state, 60), lane: 3), primary),
      isTrue,
    );
    expect(drawn.has(_mark(state, 0, lane: 3), primary), isFalse);
  });

  testWidgets('a caret that only moves redraws the ruler', (tester) async {
    final state = await _pump(tester);
    final primary = _scheme(tester, (scheme) => scheme.primary);
    state.moveCaretBy(CaretMotion.documentEnd);
    await tester.pump();
    final drawn = _ruler(tester);
    expect(
      drawn.has(_mark(state, _pixel(state, 79), lane: 3), primary),
      isTrue,
    );
    expect(drawn.has(_mark(state, 0, lane: 3), primary), isFalse);
  });

  testWidgets('the find matches are marked, the current one stronger', (
    tester,
  ) async {
    final buffer = SourceBuffer.fromText(_note);
    final matches = _Matches(buffer, const [10, 50, 70], 50);
    addTearDown(matches.dispose);
    final state = await _pump(
      tester,
      buffer: buffer,
      services: SourceServices(findMatches: matches),
    );
    for (final line in [10, 50, 70]) {
      expect(
        _ruler(tester).has(
          _mark(state, _pixel(state, line), lane: 1),
          const Color(0xFFFFB300),
        ),
        isTrue,
        reason: 'line $line',
      );
    }
    expect(
      _ruler(tester).has(
        _mark(state, _pixel(state, 50), lane: 1, height: 4),
        const Color(0xFFFF8F00),
      ),
      isTrue,
    );
  });

  testWidgets('a word the spelling flags is marked, on any line', (
    tester,
  ) async {
    final check = EditorSpellCheck(createChecker: (_) => const _Checker());
    addTearDown(check.dispose);
    final state = await _pump(
      tester,
      services: SourceServices(spellCheck: check),
    );
    expect(
      _ruler(tester).has(
        _mark(state, _pixel(state, 30), lane: 2),
        _scheme(tester, (scheme) => scheme.error),
      ),
      isTrue,
    );
  });

  testWidgets('folded lines take no room on the track', (tester) async {
    final state = await _pump(tester);
    state.toggleFold(0);
    await tester.pump();
    // The heading folds the 39 lines under it: 41 rows are left, and the
    // second heading is the 2nd of them.
    expect(
      _ruler(tester).has(_mark(state, _pixel(state, 40)), _theme.markerDim),
      isTrue,
    );
  });

  testWidgets(
    'marks stand where scrolling to their line puts the thumb, wrapped '
    'paragraphs and tall headings alike',
    (tester) async {
      tester.view.physicalSize = const Size(900, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Every fifth line a heading; the rest paragraphs of 1 to 12 wrapped
      // rows.
      final note = [
        for (var i = 0; i < 90; i++)
          if (i % 5 == 0)
            '# Heading $i'
          else
            List.filled(8 + (i * 37) % 110, 'word').join(' '),
      ].join('\n\n');
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.linux),
          home: Scaffold(
            body: MarkdownSourceView(
              buffer: SourceBuffer.fromText(note),
              look: const SourceLook(
                theme: _theme,
                showLineNumbers: false,
                hideMarkers: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final state = tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      );
      final layout = state.editor.layout;
      final track = layout.scrollbarTrack()!;
      final height = track.height.floor();
      // Heading lines are every tenth line of the note with its blank lines.
      final headings = [for (var i = 0; i < 90; i += 5) i * 2];
      final tops = <double>[
        for (final mark in _ruler(tester).marks)
          if (mark.$2.toARGB32() == _theme.markerDim.toARGB32() &&
              mark.$1.left == track.left)
            mark.$1.top - track.top,
      ];
      expect(tops, isNotEmpty);
      var checked = 0;
      var rowBased = 0;
      for (final line in headings) {
        final position = layout.scroll.position;
        // Scrolled to the line, before any frame measures anything more.
        state.jumpToLine(line);
        final offset = position.pixels;
        if (offset >= position.maxScrollExtent) continue;
        final expected = offset / layout.scrollExtent() * height;
        checked++;
        expect(
          tops.any((top) => (top - expected).abs() <= 1.01),
          isTrue,
          reason: 'line $line: thumb at $expected, marks at $tops',
        );
        // Where the row index would have put it is nowhere near, for some.
        final byRow = line / 179 * height;
        if ((byRow - expected).abs() > 5) rowBased++;
      }
      expect(checked, greaterThan(6));
      expect(rowBased, greaterThan(3), reason: 'the note tells the two apart');
    },
  );

  testWidgets('a phone has no scrollbar, so no ruler', (tester) async {
    await _pump(tester, platform: TargetPlatform.android);
    expect(_ruler(tester).marks, isEmpty);
  });

  testWidgets('a note that fits its pane has none either', (tester) async {
    await _pump(tester, buffer: SourceBuffer.fromText('# one\ntwo'));
    expect(_ruler(tester).marks, isEmpty);
  });

  testWidgets("marks take no pointer: a click on the track is the bar's", (
    tester,
  ) async {
    await _pump(tester);
    expect(
      find.ancestor(
        of: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is RulerPainter,
        ),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });
}
