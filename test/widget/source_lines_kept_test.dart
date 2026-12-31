// The lines an edit leaves as they were are not drawn again: a key typed builds
// the line it is typed in, a line added moves the ones below without laying
// them out — and what is on screen is what a view that had drawn nothing before
// would put there.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/caret_spot_builder.dart';
import 'package:niman/src/markdown/render/live_table_grid.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_line.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:path/path.dart' as p;

/// Lines of every kind, for the edits to put in and take out.
const List<String> _lines = <String>[
  '# A heading',
  '## Another **one**',
  'A paragraph with **bold**, `code` and a [link](u).',
  r'One with a formula, $a + b$, long enough to be wrapped on two rows.',
  '',
  '',
  '- an item',
  '- [ ] a task',
  '  1. a numbered one inside',
  '> a quote',
  '> [!note] A callout',
  '```dart',
  'final x = 1; // code',
  '```',
  r'$$',
  'x^2',
  '| a | b |',
  '|---|---|',
  '| one | **two** |',
  '---',
  '[^1]: a footnote',
  'Its citation[^1].',
  '::: columns',
  '::: column',
  ':::',
];

/// The text each line is drawn with, styles and all, and where.
Map<int, List<Object>> _drawn(WidgetTester tester) {
  final out = <int, List<Object>>{};
  for (final line in find.byType(SourceLine).evaluate()) {
    final index = (line.widget as SourceLine).index;
    final texts = out[index] = <Object>[];
    void visit(RenderObject object) {
      if (object is RenderParagraph) {
        texts
          // As written out: two paints of the same colour are not equal.
          ..add(object.text.toStringDeep())
          // To a hundredth: a height is a sum, taken in another order.
          ..add('${object.localToGlobal(Offset.zero)} ${object.size}');
      }
      object.visitChildren(visit);
    }

    visit(line.renderObject!);
  }
  return out;
}

void main() {
  late StateSetter redraw;
  late Future<String?> Function(String) resolver;

  Future<MarkdownSourceViewState> pumpOne(
    WidgetTester tester,
    SourceBuffer buffer,
    MarkdownSurfaceMode mode,
  ) async {
    final math = MathCache();
    resolver = (_) async => null;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              redraw = setState;
              return MarkdownSurface(
                buffer: buffer,
                mode: mode,
                theme: markdownThemeOf(context),
                mathCache: math,
                embedResolver: resolver,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return tester.state(find.byType(MarkdownSourceView));
  }

  /// The lines built by what [edit] does, whole or in what of them follows the
  /// caret.
  Future<List<int>> builtBy(WidgetTester tester, VoidCallback edit) async {
    final built = <int>[];
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget case SourceLine(:final index)) built.add(index);
      if (element.widget is CaretSpotBuilder) {
        final line = element.findAncestorWidgetOfExactType<SourceLine>()!;
        built.add(line.index);
      }
    };
    edit();
    await tester.pump();
    debugOnRebuildDirtyWidget = null;
    return built;
  }

  for (final mode in MarkdownSurfaceMode.values) {
    group(mode.name, () {
      testWidgets('a key typed builds the line it is typed in', (tester) async {
        final state = await pumpOne(
          tester,
          SourceBuffer.fromText('# zero\none\n\n- two\n\nlast **line**'),
          mode,
        );
        state.placeCaret(8);
        await tester.pump();
        final built = await builtBy(tester, () => state.replaceText(8, 8, 'x'));
        expect(built.toSet(), {1});
      });

      testWidgets('a line added or taken out lays out no other again', (
        tester,
      ) async {
        final buffer = SourceBuffer.fromText('# zero\none\n\n- two\n\nlast');
        final state = await pumpOne(tester, buffer, mode);
        RenderParagraph last() => tester.renderObject<RenderParagraph>(
          find.text('last', findRichText: true),
        );
        final before = last();
        final top = tester.getTopLeft(find.text('last', findRichText: true));
        state.replaceText(10, 10, '\nnew');
        await tester.pump();
        expect(last(), same(before));
        expect(
          tester.getTopLeft(find.text('last', findRichText: true)).dy,
          greaterThan(top.dy),
        );
        state.undo();
        await tester.pump();
        expect(last(), same(before));
        expect(tester.getTopLeft(find.text('last', findRichText: true)), top);
      });

      testWidgets('what is kept is what would be drawn anew', (tester) async {
        final random = Random(7);
        String some(int lines) => List.generate(
          lines,
          (_) => _lines[random.nextInt(_lines.length)],
        ).join('\n');
        final buffer = SourceBuffer.fromText(some(60));
        final state = await pumpOne(tester, buffer, mode);
        for (var round = 0; round < 80; round++) {
          // Near the top, where it is on screen.
          final reach = min(buffer.length, 300);
          final at = random.nextInt(reach + 1);
          final end = min(buffer.length, at + random.nextInt(60));
          final what = random.nextInt(8);
          switch (what) {
            case 0:
              state.replaceText(at, at, '\n');
            case 1:
              state.replaceText(at, at, '\n${some(1 + random.nextInt(4))}\n');
            case 2:
              state.replaceText(at, at, '\n${some(70)}\n');
            case 3:
              state.replaceText(at, end, '');
            case 4:
              state.undo();
            case 5:
              state.redo();
            case 6:
              final line = '\n'.allMatches(buffer.text.substring(0, at)).length;
              state.toggleFold(line);
              await tester.pump();
              state.toggleFold(line);
            case _:
              state.replaceText(at, at, 'x');
          }
          await tester.pump();
          // Once the caret has been followed to where it went.
          await tester.pump(const Duration(milliseconds: 400));
          state.jumpToOffset(0);
          await tester.pump();
          await tester.pump();
          final where = 'round $round, edit $what';
          final kept = _drawn(tester);
          final shown = kept.keys.toList()..sort();
          // A run of lines, with no hole but in columns side by side, each of
          // which draws as far as the screen reaches.
          final columns = state.editor.layout.hosts.layouts;
          for (var at = shown.first; at < shown.last; at++) {
            if (columns.any(
              (block) => at >= block.run.start && at < block.run.end,
            )) {
              continue;
            }
            expect(kept, contains(at), reason: where);
          }
          for (final line in tester.widgetList<SourceLine>(
            find.byType(SourceLine),
          )) {
            expect(line.styled.text, buffer.lineAt(line.index), reason: where);
          }
          // Another function of the same answers: every line is drawn from
          // something new, and is built.
          resolver = (_) async => null;
          final built = await builtBy(tester, () => redraw(() {}));
          expect(built.toSet(), containsAll(shown), reason: where);
          expect(_drawn(tester), kept, reason: where);
        }
      });
    });
  }

  group('a table in live', () {
    const mode = MarkdownSurfaceMode.live;
    const table = '| wide enough | b |\n|---|---|\n| c | d |\n| e | f |';

    testWidgets('a key typed in a cell builds its row', (tester) async {
      final buffer = SourceBuffer.fromText(table);
      final state = await pumpOne(tester, buffer, mode);
      final at = buffer.offsetOfLine(2) + 3;
      state.placeCaret(at);
      await tester.pump();
      final built = await builtBy(tester, () => state.replaceText(at, at, 'x'));
      expect(built.toSet(), {2});
    });

    testWidgets('a cell made the widest builds every row', (tester) async {
      final buffer = SourceBuffer.fromText(table);
      final state = await pumpOne(tester, buffer, mode);
      final at = buffer.offsetOfLine(2) + 3;
      double column() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<LiveTableGridPainter>()
          .last
          .row
          .edges[1];
      final before = column();
      final built = await builtBy(
        tester,
        () => state.replaceText(at, at, ' and wider than the head'),
      );
      expect(built.toSet(), containsAll(<int>[0, 2, 3]));
      expect(column(), greaterThan(before));
    });

    testWidgets('what is kept follows the caret and the pane', (tester) async {
      final random = Random(7);
      const cells = [
        'a',
        '**bold** words',
        '',
        '`code`',
        'long words here now',
      ];
      String row() {
        final row = List.generate(3, (_) => cells[random.nextInt(5)]);
        return '| ${row.join(' | ')} |';
      }

      final buffer = SourceBuffer.fromText(
        [
          '[a]',
          '',
          row(),
          '|---|:-:|--:|',
          for (var i = 0; i < 9; i++) row(),
        ].join('\n'),
      );
      final state = await pumpOne(tester, buffer, mode);
      addTearDown(tester.view.reset);
      for (var round = 0; round < 120; round++) {
        final what = random.nextInt(9);
        final line = random.nextInt(buffer.lineCount);
        final at =
            buffer.offsetOfLine(line) +
            random.nextInt(buffer.lineLengthAt(line) + 1);
        switch (what) {
          case 0:
            state.replaceText(at, at, '\n${row()}\n');
          case 1 || 2:
            state.replaceText(at, at, 'x');
          case 3:
            state.replaceText(at, min(buffer.length, at + 4), '');
          case 4:
            state.undo();
          case 5:
            tester.view.physicalSize = Size(
              300.0 + 100 * random.nextInt(8),
              1000,
            );
          case 6:
            state.replaceText(buffer.length, buffer.length, '\n\n[a]: b');
          case _:
            state.placeCaret(at);
        }
        await tester.pump();
        // Once the caret has been followed to where it went.
        await tester.pump(const Duration(milliseconds: 400));
        state.jumpToOffset(0);
        await tester.pump();
        await tester.pump();
        final kept = _drawn(tester);
        resolver = (_) async => null;
        await builtBy(tester, () => redraw(() {}));
        expect(_drawn(tester), kept, reason: 'round $round, edit $what');
      }
    });
  });

  test('every field a line is drawn from is compared', () {
    String read(String name) =>
        File(p.join('lib', 'src', 'markdown', 'render', name))
            .readAsStringSync();
    final fields = RegExp(r'^  final [^;=]+ (\w+);', multiLine: true)
        .allMatches(read('source_line.dart'))
        .map((match) => match[1]!)
        .where((name) => !_calledBack.contains(name))
        .toSet();
    expect(fields, hasLength(greaterThan(35)));
    final compared = read('source_lines_kept.dart');
    expect(
      fields.where((name) => !compared.contains(RegExp('a\\.$name\\b'))),
      isEmpty,
      reason:
          'a line drawn from a field SourceLinesKept.drawAlike does not look '
          'at stays as it was when the field changes',
    );
  });
}

/// What a line calls rather than draws from.
const Set<String> _calledBack = <String>{
  'pieceKey',
  'onFold',
  'onFoldDown',
  'onDiagramDown',
  'onDiagramLine',
};
