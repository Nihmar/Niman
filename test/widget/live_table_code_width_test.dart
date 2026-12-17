// A table's cells are measured in the style they are drawn in (#1497): inline
// code is monospace in `live`, so a cell with much of it is as wide as the
// monospace face makes it, and what is drawn in a column stays inside it.
//
// The test font gives every glyph the same width, so the proportional and
// the monospace face measure alike. The note's face is Roboto, loaded from
// the Flutter cache, and the code's is the test font, a good deal wider.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/live_table_grid.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:path/path.dart' as p;

const String _cell =
    'Own highlighter. `flutter_quill`, `re_editor`, `flutter_markdown_plus`, '
    '`markdown`, `katex`, `katex_dart`, `flutter_highlight` all go.';

const String _note =
    '| Package | Decision | Notes |\n'
    '|---|---|---|\n'
    '| editor | keep | $_cell |\n';

/// The note's face, and the code's: a narrow face, and a heavy one a good
/// deal wider, so a cell measured in the first and drawn in the second spills.
const String _noteFace = 'RobotoCondensed';
const String _codeFace = 'RobotoBlack';

/// The face files, by family, in the Flutter cache.
const Map<String, String> _faces = <String, String>{
  _noteFace: 'robotocondensed-regular.ttf',
  _codeFace: 'roboto-black.ttf',
};

MarkdownTheme _theme({String? code}) {
  TextStyle style(double size) =>
      TextStyle(fontSize: size, fontFamily: _noteFace);
  return MarkdownTheme(
    body: style(14),
    heading1: style(25),
    heading2: style(21),
    heading3: style(18),
    heading4: style(16),
    heading5: style(14),
    heading6: style(13),
    code: TextStyle(fontSize: 14, fontFamily: code ?? _codeFace),
    quote: style(14),
    tableCell: style(14),
    tableHeader: style(14),
    link: style(14),
    wikilink: style(14),
    tag: style(14),
    marker: style(14),
    codeHighlight: const <String, TextStyle>{},
    rule: const Color(0xFF888888),
    codeBackground: const Color(0xFFEEEEEE),
    quoteBar: const Color(0xFFCCCCCC),
    tableBorder: const Color(0xFFCCCCCC),
    markerDim: const Color(0xFF999999),
    blockSpacing: 10,
    listIndentPerLevel: 22,
    quoteIndentPerLevel: 12,
    codePadding: 8,
    quoteBarWidth: 3,
    ruleThickness: 1,
    tableCellPadding: const EdgeInsets.all(4),
    lineHeight: 21,
  );
}

Future<void> _pump(WidgetTester tester, MarkdownTheme theme) async {
  tester.view.physicalSize = const Size(380, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        // The material text style has a letter spacing the cells are not
        // measured with; a table is checked against its own faces here.
        body: DefaultTextStyle(
          style: const TextStyle(letterSpacing: 0),
          child: MarkdownSurface(
            buffer: SourceBuffer.fromText(_note),
            mode: MarkdownSurfaceMode.live,
            theme: theme,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  expect(find.byType(MarkdownSourceView), findsOneWidget);
}

/// The pieces drawn in each grid row, with the width of the column each is
/// in, as the room its text has.
List<(String, double, double)> _pieces(WidgetTester tester, EdgeInsets pad) {
  final out = <(String, double, double)>[];
  final grids = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is LiveTableGridPainter,
  );
  for (final grid in grids.evaluate()) {
    final paint = grid.widget as CustomPaint;
    final painter = paint.painter! as LiveTableGridPainter;
    final origin = tester.getTopLeft(find.byWidget(paint));
    final edges = painter.row.edges;
    final texts = find.descendant(
      of: find.byWidget(paint),
      matching: find.byType(RichText),
    );
    for (final element in texts.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      if (paragraph.text.toPlainText().trim().isEmpty) continue;
      final left =
          paragraph.localToGlobal(Offset.zero).dx -
          origin.dx -
          painter.left -
          pad.left;
      var column = 0;
      while (column < edges.length - 2 && edges[column + 1] <= left + 0.5) {
        column++;
      }
      final room = edges[column + 1] - edges[column] - pad.horizontal;
      out.add((paragraph.text.toPlainText(), paragraph.size.width, room));
    }
  }
  return out;
}

void main() {
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'] ?? '';
    final dir = p.join(root, 'bin', 'cache', 'artifacts', 'material_fonts');
    for (final MapEntry(key: family, value: name) in _faces.entries) {
      // The cache spells its files in lower case on one host and in title
      // case on another.
      final file =
          <String>[name, '${name[0].toUpperCase()}${name.substring(1)}']
              .map((candidate) => File(p.join(dir, candidate)))
              .where((file) => file.existsSync())
              .firstOrNull;
      if (file == null) {
        throw StateError('$name is not in the Flutter cache ($dir)');
      }
      final loader = FontLoader(family)
        ..addFont(
          file.readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
        );
      await loader.load();
    }
  });

  testWidgets('what is drawn in a column of a fitted table is no wider than '
      'the column, inline code included', (tester) async {
    await _pump(tester, _theme());
    final pieces = _pieces(tester, const EdgeInsets.all(4));
    expect(
      pieces.map((piece) => piece.$1).join(' '),
      contains('flutter_highlight'),
      reason: 'the cell with the code is drawn',
    );
    for (final (text, width, room) in pieces) {
      expect(
        width,
        lessThanOrEqualTo(room + 0.5),
        reason: '"$text" is $width wide in a column with room for $room',
      );
    }
  });

  testWidgets('the columns follow the code face: a theme with another one '
      'measures the cell again', (tester) async {
    await _pump(tester, _theme());
    // Where the last row's cells break: what the code face's width moves,
    // the columns being the pane's.
    List<int> breaks() => [
      for (final line
          in (tester
                      .widgetList<CustomPaint>(
                        find.byWidgetPredicate(
                          (widget) =>
                              widget is CustomPaint &&
                              widget.painter is LiveTableGridPainter,
                        ),
                      )
                      .last
                      .painter!
                  as LiveTableGridPainter)
              .row
              .wrapped)
        for (final piece in line.pieces) piece.end,
    ];
    final heavy = breaks();
    await _pump(tester, _theme(code: _noteFace));
    expect(
      breaks(),
      isNot(heavy),
      reason: 'the cell was measured again with the code face of the new theme',
    );
    for (final (text, width, room) in _pieces(
      tester,
      const EdgeInsets.all(4),
    )) {
      expect(width, lessThanOrEqualTo(room + 0.5), reason: text);
    }
  });
}
