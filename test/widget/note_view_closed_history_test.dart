// A note closed in the session and opened again with the text it ended at has
// its undo back (#1406): through the real view, the real reads and saves.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late ClosedNoteHistories store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_closed_history');
    store = ClosedNoteHistories();
    File(p.join(dir.path, 'a.md')).writeAsStringSync('first');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Widget app(String? name) => MaterialApp(
    home: Scaffold(
      body: name == null
          ? const SizedBox()
          : NoteView(
              key: ValueKey(name),
              path: p.join(dir.path, name),
              options: const NoteEditorOptions(
                showLineNumbers: false,
                autofocusEditor: false,
              ),
              services: NoteServices(
                libraryRoot: dir.path,
                closedHistories: store,
              ),
            ),
    ),
  );

  /// Real isolates and file writes: real waits, and a frame after each.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var turn = 0; turn < 100 && !done(); turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(done(), isTrue, reason: 'waited for it');
  }

  MarkdownSourceViewState source(WidgetTester tester) =>
      tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

  testWidgets('a closed tab comes back with its undo', (tester) async {
    await tester.pumpWidget(app('a.md'));
    await until(
      tester,
      () => find.byType(MarkdownSourceView).evaluate().isNotEmpty,
    );
    source(tester).replaceText(5, 5, ', second');
    await tester.pump();

    // The tab closes: the editor goes, its note is saved, its undo is kept.
    await tester.pumpWidget(app(null));
    await until(tester, () => store.has(dir.path, 'a.md'));
    await until(
      tester,
      () =>
          File(p.join(dir.path, 'a.md')).readAsStringSync() == 'first, second',
    );

    await tester.pumpWidget(app('a.md'));
    await until(
      tester,
      () => find.byType(MarkdownSourceView).evaluate().isNotEmpty,
    );

    expect(source(tester).widget.buffer.text, 'first, second');
    expect(source(tester).canUndo, isTrue, reason: 'undo goes past the reopen');
    expect(store.has(dir.path, 'a.md'), isFalse, reason: 'the note has it');
    source(tester).undo();
    expect(source(tester).widget.buffer.text, 'first');

    // The undone text is written as the tab closes: the folder goes only
    // once that write has landed, or the delete meets its file.
    await tester.pumpWidget(app(null));
    await until(
      tester,
      () => File(p.join(dir.path, 'a.md')).readAsStringSync() == 'first',
    );
  });
}
