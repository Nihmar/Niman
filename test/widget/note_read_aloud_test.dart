// A note read aloud (#1476): from the caret in the editor, from the top in the
// read view, in the note's language, with the engine and the controls a book
// is read with.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';

import '../fakes/fake_read_aloud_engine.dart';

const String _it = '''
---
lang: it
---
# Titolo

Primo paragrafo. Seconda frase.

Secondo paragrafo.

Terzo paragrafo.
''';

Widget _note(Key key, {String text = _it, bool preview = false}) => MaterialApp(
  home: Scaffold(
    body: NoteView(
      key: key,
      path: '/n/Viaggio.md',
      options: const NoteEditorOptions(
        showLineNumbers: false,
        autofocusEditor: false,
        linkPreview: false,
      ),
      services: NoteServices(
        readNote: (_) async => text,
        writeNote: (_, _) async {},
      ),
      showPreview: preview,
    ),
  ),
);

void main() {
  late GlobalKey<State<NoteView>> key;
  late FakeReadAloudEngine engine;

  setUp(() {
    key = GlobalKey<State<NoteView>>();
    engine = FakeReadAloudEngine();
    final platform = ReadAloudEngine.platform;
    ReadAloudEngine.platform = engine;
    addTearDown(() => ReadAloudEngine.platform = platform);
  });

  NoteViewHandle handle() => key.currentState! as NoteViewHandle;

  Future<void> open(
    WidgetTester tester, {
    String text = _it,
    bool preview = false,
  }) async {
    await tester.pumpWidget(_note(key, text: text, preview: preview));
    await tester.pumpAndSettle();
  }

  Future<void> readAloud(WidgetTester tester) async {
    await handle().readAloud();
    await tester.pumpAndSettle();
  }

  testWidgets('starts at the paragraph the caret is in, in the editor', (
    tester,
  ) async {
    await open(tester);
    handle().goToLine((line: 9, column: 3));
    await tester.pump();
    await readAloud(tester);
    expect(engine.spoken.first.text, 'Secondo paragrafo.');
    expect(engine.spoken.first.flush, isTrue);
  });

  testWidgets('starts at the top of the read view, in the preview', (
    tester,
  ) async {
    await open(tester, preview: true);
    await readAloud(tester);
    expect(engine.spoken.first.text, 'Titolo');
    // The sentence the voice has reached is marked in the view.
    engine.start(1);
    await tester.pump();
    final view = tester.widget<MarkdownReadView>(find.byType(MarkdownReadView));
    expect(view.marks, hasLength(1));
    expect(view.marks.single.line, 3);
  });

  testWidgets('reads a long paragraph a sentence at a time, then the next', (
    tester,
  ) async {
    await open(tester);
    handle().goToLine((line: 7, column: 1));
    await tester.pump();
    await readAloud(tester);
    expect(engine.spoken.map((u) => u.text).take(2), [
      'Primo paragrafo.',
      'Seconda frase.',
    ]);
  });

  testWidgets("is in the note's language, else the app's", (tester) async {
    await open(tester);
    await readAloud(tester);
    expect(engine.voicesAsked.last, 'it');
    expect(engine.languages.first, 'it');

    await tester.pumpWidget(const SizedBox());
    final plain = FakeReadAloudEngine();
    ReadAloudEngine.platform = plain;
    key = GlobalKey<State<NoteView>>();
    await open(tester, text: '# Title\n\nSome text.\n');
    await readAloud(tester);
    expect(plain.languages.first, AppLanguages.resolved.id);
  });

  testWidgets('shows the controls over the footer, and they stop it', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('read-aloud-track')), findsNothing);
    await readAloud(tester);
    expect(find.byKey(const Key('read-aloud-track')), findsOneWidget);
    await tester.tap(find.byTooltip('Stop reading'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('read-aloud-track')), findsNothing);
    expect(engine.stops, greaterThan(0));
  });

  testWidgets('stops when the note changes under the voice', (tester) async {
    await open(tester);
    await readAloud(tester);
    expect(find.byKey(const Key('read-aloud-track')), findsOneWidget);
    handle().insertAtCaret('edited ');
    await tester.pump();
    // The voice reaches the next sentence: it is the note as it was.
    engine.start(2);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('read-aloud-track')), findsNothing);
  });

  testWidgets('does nothing where the platform has no voice', (tester) async {
    ReadAloudEngine.platform = null;
    await open(tester);
    await readAloud(tester);
    expect(engine.spoken, isEmpty);
    expect(find.byKey(const Key('read-aloud-track')), findsNothing);
  });

  testWidgets('is stopped when the note is closed', (tester) async {
    await open(tester);
    await readAloud(tester);
    final stops = engine.stops;
    await tester.pumpWidget(const SizedBox());
    expect(engine.stops, greaterThan(stops));
  });
}
