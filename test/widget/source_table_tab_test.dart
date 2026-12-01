// #1407: in a table, Tab goes to the next cell and Shift+Tab to the one
// before, its text selected, `source` as much as `live`; past the last cell
// Tab adds a row; Format table pads the columns to their widest cell, one
// undo step, the caret kept in its cell.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';

const String _table = '| a | b |\n| --- | --- |\n| uno | 2 |\n| due | 1 |';

Future<(MarkdownSourceViewState, SourceBuffer)> _pump(
  WidgetTester tester,
  String text, {
  required bool live,
  int? caret,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final buffer = SourceBuffer.fromText(text);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => MarkdownSourceView(
            buffer: buffer,
            look: SourceLook(
              theme: markdownThemeOf(context),
              showLineNumbers: false,
              hideMarkers: live,
            ),
            behaviour: const SourceBehaviour(autofocus: true),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final view = tester.state<MarkdownSourceViewState>(
    find.byType(MarkdownSourceView),
  );
  if (caret != null) {
    view.placeCaret(caret);
    await tester.pump();
  }
  return (view, buffer);
}

Future<void> _tab(WidgetTester tester, {bool shift = false}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

/// The selected text.
String _selected(MarkdownSourceViewState view, SourceBuffer buffer) {
  final at = view.selection;
  return buffer.text.substring(at.start, at.end);
}

void main() {
  for (final live in [false, true]) {
    final mode = live ? 'live' : 'source';
    group(mode, () {
      testWidgets('Tab goes to the next cell, its text selected', (
        tester,
      ) async {
        final (view, buffer) = await _pump(
          tester,
          _table,
          live: live,
          caret: _table.indexOf('uno') + 1,
        );
        await _tab(tester);
        expect(_selected(view, buffer), '2');
        expect(view.selection.start, _table.indexOf('2'));
      });

      testWidgets("Tab from a row's last cell goes to the next row", (
        tester,
      ) async {
        final (view, buffer) = await _pump(
          tester,
          _table,
          live: live,
          caret: _table.indexOf('2'),
        );
        await _tab(tester);
        expect(_selected(view, buffer), 'due');
      });

      testWidgets('Shift+Tab goes back, over the rows too', (tester) async {
        final (view, buffer) = await _pump(
          tester,
          _table,
          live: live,
          caret: _table.indexOf('due'),
        );
        await _tab(tester, shift: true);
        expect(_selected(view, buffer), '2');
        await _tab(tester, shift: true);
        expect(_selected(view, buffer), 'uno');
        // From the header's first cell, there is nowhere to go.
        view.placeCaret(2);
        await tester.pump();
        await _tab(tester, shift: true);
        expect(buffer.text, _table);
      });

      testWidgets('Tab past the last cell adds a row, one undo step', (
        tester,
      ) async {
        final (view, buffer) = await _pump(
          tester,
          _table,
          live: live,
          caret: _table.lastIndexOf('1'),
        );
        await _tab(tester);
        expect(buffer.text, '$_table\n|  |  |');
        final row = buffer.text.lastIndexOf('|  |  |');
        expect(view.selection.start, inInclusiveRange(row, row + 3));
        expect(view.undo(), isTrue);
        expect(buffer.text, _table);
      });

      testWidgets('outside a table Tab indents, as it did', (tester) async {
        final (_, buffer) = await _pump(
          tester,
          'one\n\n$_table',
          live: live,
          caret: 0,
        );
        await _tab(tester);
        expect(buffer.text, startsWith('  one'));
      });
    });
  }

  testWidgets('in source, Tab over several lines indents them', (tester) async {
    final (view, buffer) = await _pump(tester, _table, live: false);
    view.select(const SelectionModel(anchor: 2, extent: 40));
    await tester.pump();
    await _tab(tester);
    expect(buffer.text, startsWith('  | a | b |\n  | --- | --- |'));
  });

  group('Format table', () {
    const loose =
        '| Name | Qty |\n| :-- | --: |\n| Apples | 3 |\n| Pear | 12 |';
    const tidy =
        '| Name   | Qty |\n'
        '| :----- | --: |\n'
        '| Apples |   3 |\n'
        '| Pear   |  12 |';

    for (final live in [false, true]) {
      testWidgets(
        'pads the columns, keeping the alignment (${live ? 'live' : 'source'})',
        (tester) async {
          final (view, buffer) = await _pump(
            tester,
            'Before\n\n$loose\n\nAfter',
            live: live,
            caret: 'Before\n\n'.length + loose.indexOf('Pear') + 2,
          );
          view.runLineCommand(LineCommand.formatTable);
          await tester.pump();
          expect(buffer.text, 'Before\n\n$tidy\n\nAfter');
          // The caret stays two characters into "Pear".
          final pear = buffer.text.indexOf('Pear');
          expect(view.selection, SelectionModel.at(pear + 2));
          expect(view.undo(), isTrue);
          expect(buffer.text, 'Before\n\n$loose\n\nAfter', reason: 'one step');
        },
      );
    }

    testWidgets('a table padded already is left, and leaves no undo step', (
      tester,
    ) async {
      final (view, buffer) = await _pump(tester, tidy, live: false, caret: 4);
      view.runLineCommand(LineCommand.formatTable);
      await tester.pump();
      expect(buffer.text, tidy);
      expect(view.undo(), isFalse);
    });

    testWidgets('outside a table nothing happens', (tester) async {
      final (view, buffer) = await _pump(
        tester,
        'plain\n\n$loose',
        live: false,
        caret: 2,
      );
      view.runLineCommand(LineCommand.formatTable);
      await tester.pump();
      expect(buffer.text, 'plain\n\n$loose');
    });

    testWidgets('Chinese cells count two columns', (tester) async {
      const wide = '| 名 | n |\n| --- | --- |\n| 漢字 | 1 |';
      final (view, buffer) = await _pump(tester, wide, live: false, caret: 3);
      view.runLineCommand(LineCommand.formatTable);
      await tester.pump();
      expect(
        buffer.text,
        '| 名   | n   |\n'
        '| ---- | --- |\n'
        '| 漢字 | 1   |',
      );
    });
  });
}
