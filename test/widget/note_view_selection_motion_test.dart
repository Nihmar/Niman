// The motions and selection steps of #1390 and #1398 in the note view, in
// both its editors: the source pane and the WYSIWYG pane, which is the same
// surface in `live`.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';

const String _words =
    'parola parola parola parola parola parola parola '
    'parola parola parola parola parola parola parola parola parola';
const String _note =
    '# Title\n\nSome **bold *it* more** and `code`. Next.\n\n'
    '$_words\n\nlast\n';

Future<(GlobalKey, MarkdownSourceViewState)> _pump(
  WidgetTester tester, {
  required bool wysiwyg,
}) async {
  tester.view.physicalSize = const Size(500, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: VisualDensity.compact),
      home: Scaffold(
        body: NoteView(
          key: key,
          path: '/notes/a.md',
          options: const NoteEditorOptions(
            showLineNumbers: false,
            autofocusEditor: false,
          ),
          toolbarTop: true,
          showWysiwyg: wysiwyg,
          services: NoteServices(
            readNote: (_) async => _note,
            writeNote: (_, _) async {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byType(MarkdownSourceView));
  await tester.pump();
  return (
    key,
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView)),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> _chord(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool control = false,
}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await _settle(tester);
}

void main() {
  for (final wysiwyg in <bool>[false, true]) {
    final editor = wysiwyg ? 'WYSIWYG' : 'source';

    testWidgets('Expand and Shrink selection run in the $editor pane', (
      tester,
    ) async {
      final (key, surface) = await _pump(tester, wysiwyg: wysiwyg);
      final handle = key.currentState! as NoteViewHandle;
      final at = _note.indexOf('*it*') + 2;
      surface.placeCaret(at);
      await _settle(tester);
      String selected() =>
          _note.substring(surface.selection.start, surface.selection.end);
      final steps = <String>[];
      for (var i = 0; i < 4; i++) {
        handle.expandSelection();
        await _settle(tester);
        steps.add(selected());
      }
      expect(steps, ['it', '*it*', 'bold *it* more', '**bold *it* more**']);
      for (var i = 2; i >= 0; i--) {
        handle.shrinkSelection();
        await _settle(tester);
        expect(selected(), steps[i]);
      }
      handle.shrinkSelection();
      await _settle(tester);
      expect(surface.selection, SelectionModel.at(at));
    });

    testWidgets('Home and End go to the edges of the row in the $editor pane', (
      tester,
    ) async {
      final (_, surface) = await _pump(tester, wysiwyg: wysiwyg);
      final start = _note.indexOf(_words);
      final end = start + _words.length;
      surface.placeCaret(start + 60);
      await _settle(tester);
      await _chord(tester, LogicalKeyboardKey.end);
      final rowEnd = surface.selection.extent;
      expect(rowEnd, greaterThan(start + 60));
      expect(rowEnd, lessThan(end), reason: 'the end of the row, not the line');
      await _chord(tester, LogicalKeyboardKey.end);
      expect(surface.selection.extent, end, reason: 'then the line');
      surface.placeCaret(start + 60);
      await _settle(tester);
      await _chord(tester, LogicalKeyboardKey.home);
      final rowStart = surface.selection.extent;
      expect(rowStart, greaterThan(start));
      expect(rowStart, lessThanOrEqualTo(start + 60));
      await _chord(tester, LogicalKeyboardKey.home);
      expect(surface.selection.extent, start, reason: 'then the line');
    });

    testWidgets(
      'Ctrl+Up and Ctrl+Down move by paragraph in the $editor pane',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        final (_, surface) = await _pump(tester, wysiwyg: wysiwyg);
        surface.placeCaret(_note.indexOf('Some') + 3);
        await _settle(tester);
        await _chord(tester, LogicalKeyboardKey.arrowDown, control: true);
        expect(surface.selection, SelectionModel.at(_note.indexOf(_words)));
        await _chord(tester, LogicalKeyboardKey.arrowUp, control: true);
        expect(surface.selection, SelectionModel.at(_note.indexOf('Some')));
      },
    );
  }
}
