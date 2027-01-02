// A table in `live`: the read view's grid over the table's own source, the
// caret's row on the grid too — only its run's marks show — and the caret
// kept out of the room between the cells.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/touch_selection.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/live_inline_math.dart';
import 'package:niman/src/markdown/render/live_table_grid.dart';
import 'package:niman/src/markdown/render/live_tables.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/templates/check_state.dart';

const String _note =
    'caret\n\n| a | b |\n|---|---|\n| **one** | two |\n\nafter';

/// Pumps [_note] in `live`, the caret held at [caret] — or left to the view,
/// with none — and hands back the view. [buffer] draws the note in a buffer
/// of the caller's, so two pumps can share one revision — a caret moved over
/// the same text, not a new note — and [theme] one theme, so the two share
/// the styles the table was measured with as well.
Future<MarkdownSourceViewState> _pump(
  WidgetTester tester,
  int? caret, {
  bool numbers = false,
  SourceBuffer? buffer,
  MarkdownTheme? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => MarkdownSurface(
            buffer: buffer ?? SourceBuffer.fromText(_note),
            mode: MarkdownSurfaceMode.live,
            theme: theme ?? markdownThemeOf(context),
            selection: caret == null ? null : SelectionModel.at(caret),
            showLineNumbers: numbers,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

final SourceBuffer _buffer = SourceBuffer.fromText(_note);

/// A two-column table whose first cell cannot fit a phone's pane.
const String _longTable =
    '| head | second |\n|---|---|\n'
    '| a first cell far too long for the pane, and still going further |'
    ' second |';

/// The reported four-column table (#1108): short first and last columns,
/// long prose in the middle.
const String _wideTable =
    '| Area | Word-Smith 1.8.6 | Niman 0.2.4 | Ahead |\n'
    '|---|---|---|---|\n'
    "| Markdown surface | Obsidian's (source + Live Preview) | "
    "Niman's own: source, live and read, one widget | Tie |\n"
    '| Table over notes | The Organizer: any frontmatter key as a column, '
    'computed readings, filters | none (a table inside a note only) | '
    'Word-Smith |\n';

/// Pumps [note] in `live` at the pane the test set, and hands back the view.
Future<MarkdownSourceViewState> _pumpNote(
  WidgetTester tester,
  String note,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => MarkdownSurface(
            buffer: SourceBuffer.fromText(note),
            mode: MarkdownSurfaceMode.live,
            theme: markdownThemeOf(context),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// Types [typed] at [at] in [buffer], the way the platform reports an edit:
/// the note whole, the caret after what was typed.
Future<void> _typeAt(
  WidgetTester tester,
  SourceBuffer buffer,
  int at,
  String typed,
) async {
  final text = buffer.text;
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text.replaceRange(at, at, typed),
      selection: TextSelection.collapsed(offset: at + typed.length),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// A table whose first cell holds an escaped pipe: one cell, so the cell
/// after it is `c` — the read view's own count.
const String _escaped = '| a \\| b | c |\n|---|---|\n| one | two |\n';

/// The same, with a second cell too long for a phone's pane: laid out in
/// columns fitted to it, its cells wrapped inside them.
const String _escapedLong =
    '| a \\| b | a second cell far too long for the pane, and still going |\n'
    '|---|---|\n'
    '| one | two |\n';

/// Pumps [note] in the read view, for the cell count `live` has to agree with.
Future<void> _pumpReadView(WidgetTester tester, String note) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownReadView(
          buffer: SourceBuffer.fromText(note),
          parser: ReadParser(),
          mathCache: MathCache(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Where [text] starts on line [line] of [_note], plus [plus].
int _at(int line, String text, [int plus = 0]) =>
    _buffer.offsetOfLine(line) + _buffer.lineAt(line).indexOf(text) + plus;

/// The paragraph of the line whose drawn text holds [text].
RenderParagraph _row(WidgetTester tester, String text) => tester
    .renderObjectList<RenderParagraph>(find.byType(RichText))
    .firstWhere((p) => p.text.toPlainText().contains(text));

/// How wide the table's grid is: the columns the rows in view were laid out
/// with, which the caret's own row widens.
double _tableWidth(WidgetTester tester) =>
    _grids(tester)
        .map((row) => row.edges.last)
        .reduce((most, width) => width > most ? width : most);

List<LiveTableRow> _grids(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is LiveTableGridPainter,
      ),
    )
    .map((paint) => (paint.painter! as LiveTableGridPainter).row)
    .toList();

void main() {
  testWidgets('a table that fits the pane is one line, however long its '
      'cells', (tester) async {
    tester.view.physicalSize = const Size(1200, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpNote(tester, _longTable);

    final paragraphs = tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    );
    final header = paragraphs.firstWhere(
      (p) => p.text.toPlainText().contains('head'),
    );
    final row = paragraphs.firstWhere(
      (p) => p.text.toPlainText().contains('far too long'),
    );
    // The cells after the long one stay on its line: a soft-wrapped row
    // dropped them wherever the wrap left the pen, in the wrong columns.
    expect(row.size.height, closeTo(header.size.height, 0.5));
  });

  // A formula is drawn as wide as it is typeset, and its source is wider: a
  // column measured from the source put every cell after it short of its own.
  for (final (pane, width) in const [
    ('that fits', 1200.0),
    ('fitted', 320.0),
  ]) {
    testWidgets('a formula keeps the cells after it in their columns, in a '
        'table $pane', (tester) async {
      tester.view.physicalSize = Size(width, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final cache = MathCache();
      addTearDown(cache.dispose);
      // Spaces in the formula: no place its room may break at.
      const note =
          'caret\n\n'
          '| sym | what | unit |\n|---|---|---|\n'
          '| plain | mass | kilo |\n'
          r'| $R_\theta + \frac{a}{b}$ | angle | grad |'
          '\n\nafter';
      final buffer = SourceBuffer.fromText(note);
      Future<void> pump([int? caret]) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => MarkdownSurface(
                  buffer: buffer,
                  mode: MarkdownSurfaceMode.live,
                  theme: markdownThemeOf(context),
                  mathCache: cache,
                  selection: caret == null ? null : SelectionModel.at(caret),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump();
      expect(
        cache.boxFor(r'R_\theta + \frac{a}{b}', displayMode: false),
        isNotNull,
      );

      double leftOf(String text) {
        final paragraph = _row(tester, text);
        final at = paragraph.text.toPlainText().indexOf(text);
        final box = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + 1),
        );
        return paragraph.localToGlobal(Offset(box.first.left, 0)).dx;
      }

      expect(leftOf('angle'), closeTo(leftOf('mass'), 0.5));
      expect(leftOf('grad'), closeTo(leftOf('kilo'), 0.5));
      expect(leftOf('grad'), closeTo(leftOf('unit'), 0.5));
      // The formula is drawn, whole: a row broken in its source drew none.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is InlineMathPainter,
        ),
        findsOne,
      );
      // Every row stands on the same columns, the ones without a formula too.
      final grids = _grids(tester);
      for (final row in grids) {
        expect(row.edges, grids.first.edges);
      }
      // And the column is as wide as what is drawn in it: the word, not the
      // formula's source.
      if (pane == 'that fits') {
        expect(leftOf('mass') - leftOf('plain'), lessThan(150));
        // The caret in the formula shows its source, and the column holds it.
        await pump(note.indexOf('theta'));
        expect(_row(tester, 'theta'), isNotNull);
        expect(leftOf('angle'), closeTo(leftOf('mass'), 0.5));
        expect(leftOf('mass') - leftOf('plain'), greaterThan(150));
      }
    });
  }

  testWidgets('a table too wide for the pane wraps its cells inside them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpNote(tester, _longTable);

    const pane = 320.0;
    final pieces = tester
        .renderObjectList<RenderParagraph>(find.byType(RichText))
        // The table's own text: a handle's glyph is an icon font's, and the
        // surface overlays more than the note.
        .where((p) => RegExp('[A-Za-z]').hasMatch(p.text.toPlainText()))
        .toList();
    // Every word of the table is drawn, and nothing reaches past the pane:
    // the columns were fitted to it instead of the row being clipped.
    for (final word in <String>[
      'head',
      'second',
      'first',
      'cell',
      'long',
      'pane',
      'still',
      'further',
    ]) {
      expect(
        pieces.any((p) => p.text.toPlainText().contains(word)),
        isTrue,
        reason: word,
      );
    }
    for (final piece in pieces) {
      final box = piece.localToGlobal(Offset.zero) & piece.size;
      expect(
        box.right,
        lessThanOrEqualTo(pane + 0.5),
        reason:
            '"${piece.text.toPlainText()}" at '
            '${box.left}..${box.right}, ${box.top}..${box.bottom}',
      );
    }
    // The long cell wraps: its last word is drawn below the header row.
    final head = tester.getRect(
      find.textContaining('head', findRichText: true),
    );
    final tail = tester.getRect(
      find.textContaining('further', findRichText: true),
    );
    expect(
      tail.top,
      greaterThan(head.bottom),
      reason: 'the long cell continues on a later visual line',
    );
    // The columns are kept: the second cell stands where the header set it.
    final seconds = <double>[
      for (final piece in pieces)
        if (piece.text.toPlainText().contains('second'))
          piece.localToGlobal(Offset.zero).dx,
    ];
    expect(seconds.length, 2, reason: 'header and body, one column each');
    expect(seconds.first, closeTo(seconds.last, 0.5));
  });

  // The test font draws every glyph a square of its size, so the widest words
  // of this table do not fit a 360 dp pane together: it is the branch that
  // shares the room by level that is held here, not the one that fits the
  // words. `table_fit_parity_test.dart` holds the read view to `live`'s widths.
  testWidgets('a narrow pane shares its room by the words, not the cells', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpNote(tester, _wideTable);

    final edges = _grids(tester).first.edges;
    final width = edges.last;
    expect(width, lessThanOrEqualTo(360.5), reason: 'the table fits the pane');
    final columns = [
      for (var at = 0; at < edges.length - 1; at++) edges[at + 1] - edges[at],
    ];
    // The short first column keeps a fair share: sharing by the widest cells
    // gave it ~9 % because the prose columns' whole cells are long (#1108).
    expect(
      columns.first,
      greaterThanOrEqualTo(0.15 * width),
      reason: 'the first column is not squeezed to a token',
    );
    // No column swallows the pane: the widest is within a small factor of
    // the narrowest, where the widest words allow.
    expect(
      columns.reduce((a, b) => a > b ? a : b) /
          columns.reduce((a, b) => a < b ? a : b),
      lessThanOrEqualTo(3.0),
    );

    // The read view fits the same table to the pane: every header column
    // stands inside it (#1108).
    await _pumpReadView(tester, _wideTable);
    for (final text in ['Area', 'Word-Smith 1.8.6', 'Niman 0.2.4', 'Ahead']) {
      final rect = tester.getRect(
        find.textContaining(text, findRichText: true).first,
      );
      expect(rect.right, lessThanOrEqualTo(360.5), reason: text);
    }
  });

  testWidgets('a tap in a wrapped row lands in the cell it was on', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await _pumpNote(tester, _longTable);
    final buffer = state.widget.buffer;
    // The tail of the long cell is on a later visual line of the row.
    final tail = find.textContaining('further', findRichText: true);
    final box = tester.getRect(tail);
    expect(box.right, lessThanOrEqualTo(320.5));
    await tester.tapAt(box.center);
    await tester.pump();

    final line = buffer.lineOf(state.selection.extent);
    expect(line, 2, reason: 'the tap was on the table, not a line about it');
    final text = buffer.lineAt(line);
    final local = state.selection.extent - buffer.offsetOfLine(line);
    final piece = tester.widget<RichText>(tail).text.toPlainText();
    final start = text.indexOf(piece);
    expect(start, greaterThanOrEqualTo(0));
    expect(local, inInclusiveRange(start, start + piece.length));
    // And the caret is drawn where the tap was: on the piece's own line.
    final caret = state.caretRect;
    expect(caret, isNotNull);
    expect(caret!.top, lessThan(box.bottom + 1));
    expect(caret.bottom, greaterThan(box.top - 1));
  });

  testWidgets("a caret in a wrapped row's room is drawn at its cell's edge", (
    tester,
  ) async {
    // Typing a space after a cell's text leaves the caret in the room round
    // the cells, which no piece of a wrapped row holds. It is drawn on its
    // side of the pipe, at the nearer edge of that side's cell — where an
    // unwrapped row, the room spread evenly between the two cells' text,
    // draws it too — not in the row's first piece.
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await _pumpNote(tester, _longTable);
    final buffer = state.widget.buffer;
    final text = buffer.lineAt(2);
    Future<Rect> caretAt(int column) async {
      state.placeCaret(buffer.offsetOfLine(2) + column);
      await tester.pump();
      return state.caretRect!;
    }

    final firstEnd = text.indexOf('further') + 'further'.length;
    final secondStart = text.indexOf('second');
    final secondEnd = secondStart + 'second'.length;
    // Before the pipe: the first cell's end, on its last visual line.
    expect(await caretAt(firstEnd + 1), await caretAt(firstEnd));
    // After the pipe: the second cell's start.
    expect(await caretAt(secondStart - 1), await caretAt(secondStart));
    // Past the last cell, the closing pipe included: the last cell's end.
    expect(await caretAt(secondEnd + 1), await caretAt(secondEnd));
    expect(await caretAt(text.length), await caretAt(secondEnd));
    // Before the row's first cell: its start.
    expect(await caretAt(0), await caretAt(text.indexOf('a first')));
  });

  testWidgets('a space typed at a cell’s end is one space wide', (
    tester,
  ) async {
    // The spaces round a cell's text are drawn as the room that puts the next
    // cell on its column, one run as wide as the whole column's remainder. A
    // space typed at the end of a cell's text is one of them — the cell's
    // text is trimmed — so it used to take its share of that room: on a table
    // whose column is much wider than the cell, one press of the space bar
    // moved the caret most of the way across the column (#1160). The
    // writer's own spaces stand as wide as a space does now, and the room is
    // the pipe's, where no cell's text is.
    const note =
        'x\n\n| a | b |\n|---|---|\n'
        '| Aria | one |\n'
        '| a cell far longer than the one above it | two |\n\n';
    final state = await _pumpNote(tester, note);
    // The platform's own text path is the one a keystroke takes.
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    const line = 4;
    final buffer = state.widget.buffer;
    final lineStart = buffer.offsetOfLine(line);
    int columnOf(String word) => buffer.lineAt(line).indexOf(word);
    Future<Rect> caretAt(int column) async {
      state.placeCaret(lineStart + column);
      await tester.pump();
      return state.caretRect!;
    }

    final end = columnOf('Aria') + 'Aria'.length;
    // The test's face is fixed-width: a space's step is a letter's.
    final letter =
        (await caretAt(end - 1)).left - (await caretAt(end - 2)).left;
    final cellEnd = await caretAt(end);
    final second = await caretAt(columnOf('one'));
    // Each press of the space bar at the cell's end moves the caret one
    // space, and the cell after it keeps its column.
    await _typeAt(tester, buffer, lineStart + end, ' ');
    expect(
      (await caretAt(end + 1)).left - cellEnd.left,
      closeTo(letter, 0.01),
      reason: 'one space typed at the cell\u2019s end is one space wide',
    );
    await _typeAt(tester, buffer, lineStart + end + 1, ' ');
    expect(
      (await caretAt(end + 2)).left - cellEnd.left,
      closeTo(2 * letter, 0.01),
      reason: 'a second space is a second space',
    );
    await _typeAt(tester, buffer, lineStart + end + 2, ' ');
    expect(
      (await caretAt(end + 3)).left - cellEnd.left,
      closeTo(3 * letter, 0.02),
      reason: 'three spaces, three characters',
    );
    expect(
      (await caretAt(columnOf('one'))).left,
      closeTo(second.left, 0.01),
      reason: 'the next cell keeps its column',
    );
  });

  testWidgets(
    'a space typed at the end of a row written without its closing pipe '
    'is one space wide',
    (tester) async {
      // A row written without its closing pipe has no pipe for the room to
      // stand in, and the room used to end the line: a space typed at the
      // last cell's end took the whole remainder of the column (#1160). Its
      // spaces keep their own width now, and the room ends the line past
      // them, where no cell stands.
      const note =
          'x\n\n| a | a wide header |\n|---|---|\n'
          '| Aria | one\n'
          '| a cell | a much longer second one\n\n';
      final state = await _pumpNote(tester, note);
      await tester.tap(find.byType(MarkdownSourceView));
      await tester.pump();
      const line = 4;
      final buffer = state.widget.buffer;
      final lineStart = buffer.offsetOfLine(line);
      Future<Rect> caretAt(int column) async {
        state.placeCaret(lineStart + column);
        await tester.pump();
        return state.caretRect!;
      }

      final end = buffer.lineAt(line).indexOf('one') + 'one'.length;
      final letter =
          (await caretAt(end - 1)).left - (await caretAt(end - 2)).left;
      final cellEnd = await caretAt(end);
      await _typeAt(tester, buffer, lineStart + end, ' ');
      expect(
        (await caretAt(end + 1)).left - cellEnd.left,
        closeTo(letter, 0.01),
        reason: 'one space typed at the row\u2019s last cell is one space',
      );
    },
  );

  testWidgets('in source, a table too wide for the pane is its text', (
    tester,
  ) async {
    // Source draws a table's row as the one paragraph it is, soft-wrapped:
    // the caret is measured in that paragraph wherever it is on the row,
    // not in pieces of a fitted layout only live draws.
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MarkdownSurface(
              buffer: SourceBuffer.fromText(_longTable),
              mode: MarkdownSurfaceMode.source,
              theme: markdownThemeOf(context),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    final state = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    final buffer = state.widget.buffer;
    final text = buffer.lineAt(2);
    for (final word in <String>['first', 'further', 'second']) {
      state.placeCaret(buffer.offsetOfLine(2) + text.indexOf(word));
      await tester.pump();
      expect(state.caretRect, isNotNull, reason: word);
    }
  });

  testWidgets("a row's pipes are drawn as room, on the caret's row too", (
    tester,
  ) async {
    await _pump(tester, 0);
    // At rest the pipes and the spaces round the cells are room, drawn as
    // nothing, and so are a cell's marks.
    expect(_row(tester, 'one').text.toPlainText(), isNot(contains('|')));
    final restTwo = tester.getTopLeft(
      find.textContaining('two', findRichText: true),
    );
    await _pump(tester, _at(2, 'b'));
    expect(
      _row(tester, 'one').text.toPlainText(),
      isNot(contains('|')),
      reason: 'another row of the table is drawn as it was',
    );
    // The caret on a row keeps it on the grid: its pipes are still room.
    final state = await _pump(tester, _at(4, 'two', 1));
    expect(state.selection.extent, _at(4, 'two', 1));
    expect(_row(tester, 'one').text.toPlainText(), isNot(contains('|')));
    expect(
      tester.getTopLeft(find.textContaining('two', findRichText: true)).dx,
      closeTo(restTwo.dx, 0.5),
      reason: 'a cell with no mark showing stays on its column',
    );
  });

  testWidgets('a caret move measures the row it enters, and nothing else', (
    tester,
  ) async {
    // The work a table costs, at the widget: a reveal change is the caret's
    // own row showing its run's marks and no other row moving, so that row —
    // and nothing of the table — is measured again. Pinned to the number of
    // measurements, not to a wall-clock (#494).
    tester.view.physicalSize = const Size(1200, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // One buffer and one theme over both pumps: the caret moves over a text
    // that was not edited and styles that did not change, so the reveal is
    // all the second pump brings.
    final buffer = SourceBuffer.fromText(_note);
    final rest = await _pump(tester, _at(0, 'caret'), buffer: buffer);
    final atRest = _tableWidth(tester);

    LiveTables.measurements = 0;
    await _pump(
      tester,
      _at(4, '**one**', 3),
      buffer: buffer,
      theme: rest.widget.look.theme,
    );
    // The caret's row's two cells, and none of the rows around it.
    expect(LiveTables.measurements, 2, reason: "the caret's row alone");
    // The marks its run shows widen that row's cell, and the table with it:
    // the row really was measured again, not merely skipped.
    expect(_tableWidth(tester), greaterThan(atRest));
  });

  testWidgets('the delimiter row takes no room with the line numbers on', (
    tester,
  ) async {
    double gap() =>
        _row(tester, 'one').localToGlobal(Offset.zero).dy -
        _row(tester, 'b').localToGlobal(Offset.zero).dy;
    await _pump(tester, 0);
    final without = gap();
    await _pump(tester, 0, numbers: true);
    expect(gap(), closeTo(without, 0.5), reason: 'its number kept its row');
    expect(find.text('4'), findsNothing, reason: 'the delimiter row is line 4');
  });

  testWidgets('the delimiter row takes no room, caret or not', (tester) async {
    await _pump(tester, 0);
    expect(_row(tester, '---').size.height, lessThan(1));
    await _pump(tester, _buffer.offsetOfLine(3) + 1);
    expect(_row(tester, '---').size.height, lessThan(1));
  });

  testWidgets('an escaped pipe is one cell, in live and in the read view', (
    tester,
  ) async {
    // The caret stepped cell by cell through every pipe, the read view's row
    // by the pipes that are not escaped: `| a \| b | c |` was three cells to
    // `live` and two to the reader (#361).
    final state = await _pumpNote(tester, _escaped);
    final buffer = state.widget.buffer;
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(buffer.offsetOfLine(0) + buffer.lineAt(0).indexOf('a'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      state.selectedText,
      'c',
      reason: r'the cell after `a \| b`, not the `b` a split would make',
    );

    // And the read view reads the row as two cells, the escaped pipe standing
    // in the first one's text: the count `live` now steps by.
    await _pumpReadView(tester, _escaped);
    final grid = tester.widget<Table>(
      find.descendant(of: find.byType(BlockView), matching: find.byType(Table)),
    );
    expect(grid.children.first.children, hasLength(2));
    expect(
      tester
          .widgetList<RichText>(
            find.descendant(
              of: find.byType(Table),
              matching: find.byType(RichText),
            ),
          )
          .first
          .text
          .toPlainText(),
      'a | b',
      reason: 'the escaped pipe is the cell text, not an edge',
    );
  });

  testWidgets('an escaped pipe is one cell in a row fitted to the pane', (
    tester,
  ) async {
    // The same row in a pane it does not fit: its cells are wrapped inside
    // their fitted columns, and cut from the same ranges — so the pipe is
    // still one cell's text there, and the step still skips it.
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await _pumpNote(tester, _escapedLong);
    final buffer = state.widget.buffer;
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    state.placeCaret(buffer.offsetOfLine(0) + buffer.lineAt(0).indexOf('a'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      state.selectedText,
      'a second cell far too long for the pane, and still going',
    );
    // The row is laid out in fitted columns, its cells wrapped inside them:
    // the last cell's last word is drawn, and inside the pane. (A phrase
    // straddles the wrap, so its words are asked for one by one.)
    expect(
      find.textContaining('going', findRichText: true),
      findsOneWidget,
      reason: 'the fitted row is drawn, its last cell inside the pane',
    );
    expect(
      tester.getRect(find.textContaining('going', findRichText: true)).right,
      lessThanOrEqualTo(320.5),
    );
  });

  group('the caret stays in the cells', () {
    Future<int> move(WidgetTester tester, int from, CaretMotion motion) async {
      final state = await _pump(tester, null);
      state.placeCaret(from);
      await tester.pump();
      state.moveCaretBy(motion);
      await tester.pump();
      return state.selection.extent;
    }

    testWidgets('right, past a cell, is the next cell', (tester) async {
      expect(
        await move(tester, _at(2, 'a', 1), CaretMotion.characterRight),
        _at(2, 'b'),
      );
    });

    testWidgets('right, past a row, skips the delimiter row', (tester) async {
      expect(
        await move(tester, _at(2, 'b', 1), CaretMotion.characterRight),
        _at(4, '**one'),
      );
    });

    testWidgets('left, before a row, is the row above', (tester) async {
      expect(
        await move(tester, _at(4, '**one'), CaretMotion.characterLeft),
        _at(2, 'b', 1),
      );
    });

    testWidgets('Home and End are the first and the last cell', (tester) async {
      expect(
        await move(tester, _at(4, 'two'), CaretMotion.lineStart),
        _at(4, '**one'),
      );
      expect(
        await move(tester, _at(4, '**one'), CaretMotion.lineEnd),
        _at(4, 'two', 3),
      );
    });

    testWidgets('out of the table, nothing changes', (tester) async {
      expect(await move(tester, 1, CaretMotion.characterRight), 2);
    });

    testWidgets('a deletion stops at its cell', (tester) async {
      final state = await _pump(tester, null);
      state.placeCaret(_at(4, 'two'));
      await tester.pump();
      state.deleteBackward();
      await tester.pump();
      expect(state.widget.buffer.lineAt(4), '| **one** | two |');
      state.placeCaret(_at(4, 'two', 3));
      await tester.pump();
      state
        ..deleteForward()
        ..deleteBackward(word: true);
      await tester.pump();
      expect(state.widget.buffer.lineAt(4), '| **one** |  |');
    });
  });

  group('the caret rectangle of a wrapped row', () {
    /// A wrapped row whose first cell is long enough to take several visual
    /// lines, and whose last word carries a template mistake.
    const note =
        '| a first cell far too long for the pane, and {{titlex}} | second |\n'
        '|---|---|\n'
        '| one | two |\n';

    /// Pumps [note] in `live` at a phone's pane, the caret at [caret].
    Future<MarkdownSourceViewState> pump(
      WidgetTester tester,
      int? caret, {
      TemplateCheck? check,
    }) async {
      tester.view.physicalSize = const Size(320, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final buffer = SourceBuffer.fromText(note);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => MarkdownSourceView(
                buffer: buffer,
                look: SourceLook(
                  theme: markdownThemeOf(context),
                  showLineNumbers: false,
                  hideMarkers: true,
                ),
                behaviour: const SourceBehaviour(templateCommands: true),
                services: SourceServices(templateCheck: check),
                selection: caret == null ? null : SelectionModel.at(caret),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      );
    }

    testWidgets('the handles hang from the piece the selection is in', (
      tester,
    ) async {
      // A wrapped row is one paragraph per piece of every visual line, so the
      // caret's rectangle is its own piece's: a word in the long cell's tail
      // is on a later visual line, and the handles belong there — not on the
      // row's first piece, where a caret clamped into the line's paragraph
      // landed (#494).
      final state = await pump(tester, null);
      final buffer = state.widget.buffer;
      final tail = find.textContaining('{{titlex}}', findRichText: true);
      await tester.longPressAt(tester.getRect(tail).center);
      await tester.pumpAndSettle();

      final piece = tester.getRect(tail);
      final text = buffer.lineAt(0);
      final local = state.selection.start - buffer.offsetOfLine(0);
      final shown = tester.widget<RichText>(tail).text.toPlainText();
      final start = text.indexOf(shown);
      expect(
        local,
        inInclusiveRange(start, start + shown.length),
        reason: 'the press took a word of the piece it landed in',
      );

      final handles = tester.widget<TouchSelectionOverlay>(
        find.byType(TouchSelectionOverlay),
      );
      expect(handles.start, isNotNull);
      expect(handles.end, isNotNull);
      expect(handles.start!.top, greaterThan(piece.top - 2));
      expect(handles.start!.bottom, lessThan(piece.bottom + 2));
      expect(handles.end!.top, greaterThan(piece.top - 2));
      expect(handles.end!.bottom, lessThan(piece.bottom + 2));
      // And along it: both ends stand within the piece's own box.
      expect(handles.start!.left, greaterThanOrEqualTo(piece.left - 1.5));
      expect(handles.end!.right, lessThanOrEqualTo(piece.right + 1.5));
    });

    testWidgets('the template hint marks the piece the problem stands in', (
      tester,
    ) async {
      final check = TemplateCheck();
      addTearDown(check.dispose);
      final buffer = SourceBuffer.fromText(note);
      final at = buffer.lineAt(0).indexOf('{{titlex}}') + 2;
      final state = await pump(tester, at, check: check);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byKey(const Key('template-hint')), findsOneWidget);
      expect(
        state.caretSpot.value.line,
        0,
        reason: 'the caret is on the table row the problem is drawn in',
      );
      // The card hangs under the span's own box, which is on the row's last
      // visual line: marked from the line's first piece, it stood whole
      // visual lines higher (#494).
      final piece = tester.getRect(
        find.textContaining('{{titlex}}', findRichText: true),
      );
      final card = tester.getRect(find.byKey(const Key('template-hint')));
      expect(card.top, closeTo(piece.bottom + 7, 4));
    });
  });

  group('Tab goes from cell to cell', () {
    Future<MarkdownSourceViewState> at(WidgetTester tester, int offset) async {
      final state = await _pump(tester, null);
      await tester.tap(find.byType(MarkdownSourceView));
      await tester.pump();
      state.placeCaret(offset);
      await tester.pump();
      return state;
    }

    Future<void> tab(WidgetTester tester, {bool shift = false}) async {
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
    }

    testWidgets('forward, the next cell’s text selected', (tester) async {
      final state = await at(tester, _at(2, 'a'));
      await tab(tester);
      expect(state.selectedText, 'b');
      // Past the header's last cell: the first row's first cell, the
      // delimiter row passed over.
      await tab(tester);
      expect(state.selectedText, '**one**');
    });

    testWidgets('back, and past the first row to the header', (tester) async {
      final state = await at(tester, _at(4, 'one'));
      await tab(tester, shift: true);
      expect(state.selectedText, 'b');
    });

    testWidgets('past the last cell, a new row', (tester) async {
      final state = await at(tester, _at(4, 'two'));
      await tab(tester);
      expect(
        state.widget.buffer.text,
        'caret\n\n| a | b |\n|---|---|\n| **one** | two |\n|  |  |\n\nafter',
      );
      expect(state.widget.buffer.lineOf(state.selection.extent), 5);
    });
  });
}
