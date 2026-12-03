// #1397: a URL pasted over a line of selected text makes the text a link to
// it, with the snackbar's Paste as text to take it back; Ctrl+K over the
// same selection, with the URL on the clipboard, writes the link too; in
// code, over a URL, over several lines, a paste is the text it always was.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';

const String _url = 'https://example.com/docs';

void main() {
  late String? clipboard;

  setUp(() => clipboard = _url);

  Future<void> open(WidgetTester tester, String note) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' =>
          clipboard == null ? null : <String, dynamic>{'text': clipboard},
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteView(
            path: '/notes/links.md',
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: true,
            ),
            toolbarTop: true,
            services: NoteServices(
              readNote: (_) async => note,
              writeNote: (_, _) async {},
              readClipboardFiles: () async => const [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  MarkdownSourceViewState editor(WidgetTester tester) =>
      tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

  String text(WidgetTester tester) => editor(tester).widget.buffer.text;

  Future<void> pasteOver(WidgetTester tester, int from, int to) async {
    editor(tester).select(SelectionModel(anchor: from, extent: to));
    await tester.pump();
    await editor(tester).paste();
    await tester.pumpAndSettle();
  }

  testWidgets('a URL over a word makes the word a link', (tester) async {
    await open(tester, 'Read the docs now.');
    await pasteOver(tester, 'Read the '.length, 'Read the docs'.length);
    expect(text(tester), 'Read the [docs]($_url) now.');
    expect(find.text(AppStrings.pastedAsLink), findsOne);
  });

  testWidgets('Paste as text puts the URL where the word was', (tester) async {
    await open(tester, 'Read the docs now.');
    await pasteOver(tester, 'Read the '.length, 'Read the docs'.length);
    await tester.tap(find.text(AppStrings.pasteAsText));
    await tester.pumpAndSettle();
    expect(text(tester), 'Read the $_url now.');
    // One undo takes the text out, not the link back in.
    expect(editor(tester).undo(), isTrue);
    expect(text(tester), 'Read the docs now.');
  });

  testWidgets('one undo takes the link out', (tester) async {
    await open(tester, 'Read the docs now.');
    await pasteOver(tester, 'Read the '.length, 'Read the docs'.length);
    expect(editor(tester).undo(), isTrue);
    expect(text(tester), 'Read the docs now.');
  });

  testWidgets('with no selection the URL is pasted as it is', (tester) async {
    await open(tester, 'Read.');
    await pasteOver(tester, 5, 5);
    expect(text(tester), 'Read.$_url');
    expect(find.text(AppStrings.pastedAsLink), findsNothing);
  });

  testWidgets('over a URL, the URL replaces it', (tester) async {
    await open(tester, 'See https://old.example.org/x.');
    await pasteOver(tester, 4, 'See https://old.example.org/x'.length);
    expect(text(tester), 'See $_url.');
  });

  testWidgets('over several lines, the URL replaces them', (tester) async {
    await open(tester, 'one\ntwo');
    await pasteOver(tester, 0, 'one\ntwo'.length);
    expect(text(tester), _url);
  });

  testWidgets('in code the URL stays text', (tester) async {
    await open(tester, '```\ncode\n```\n');
    await pasteOver(tester, 4, 8);
    expect(text(tester), '```\n$_url\n```\n');
    expect(find.text(AppStrings.pastedAsLink), findsNothing);
  });

  testWidgets('text that is no URL replaces the selection', (tester) async {
    clipboard = 'not a url';
    await open(tester, 'Read the docs now.');
    await pasteOver(tester, 'Read the '.length, 'Read the docs'.length);
    expect(text(tester), 'Read the not a url now.');
  });

  group('Ctrl+K', () {
    Future<void> ctrlK(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    Future<void> select(WidgetTester tester, int from, int to) async {
      editor(tester).focusNode.requestFocus();
      await tester.pump();
      editor(tester).select(SelectionModel(anchor: from, extent: to));
      await tester.pump();
    }

    testWidgets('writes the link with the URL on the clipboard', (
      tester,
    ) async {
      await open(tester, 'Read the docs now.');
      await select(tester, 'Read the '.length, 'Read the docs'.length);
      await ctrlK(tester);
      expect(text(tester), 'Read the [docs]($_url) now.');
      expect(editor(tester).undo(), isTrue);
      expect(text(tester), 'Read the docs now.', reason: 'one undo step');
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('without a URL on the clipboard it wraps as it did', (
      tester,
    ) async {
      clipboard = 'plain words';
      await open(tester, 'Read the docs now.');
      await select(tester, 'Read the '.length, 'Read the docs'.length);
      await ctrlK(tester);
      expect(text(tester), 'Read the [[docs]] now.');
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('on a caret it wraps as it did', (tester) async {
      await open(tester, 'Read.');
      await select(tester, 5, 5);
      await ctrlK(tester);
      expect(text(tester), 'Read.[[]]');
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  });
}
