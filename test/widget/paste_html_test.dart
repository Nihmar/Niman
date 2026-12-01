// #1397: with Convert HTML on paste on, a plain paste whose clipboard carries
// a web page's HTML goes in as Markdown, with a snackbar whose Undo puts the
// plain text back; off, with web capture off, for HTML that says nothing the
// text does not, and for spreadsheet cells, a paste is what it always was.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/capture/paste/clipboard_html.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  late String? plain;
  late ClipboardHtml? html;

  setUp(() {
    plain = 'Hello world';
    html = const ClipboardHtml('<p>Hello <b>world</b></p>');
  });

  Future<void> open(
    WidgetTester tester, {
    bool convert = true,
    bool captureOn = true,
    String note = '',
  }) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' =>
          plain == null ? null : <String, dynamic>{'text': plain},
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
            path: '/notes/pages.md',
            options: NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: true,
              convertHtmlOnPaste: convert,
            ),
            onPasteAsMarkdown: captureOn ? (_) {} : null,
            toolbarTop: true,
            services: NoteServices(
              readNote: (_) async => note,
              writeNote: (_, _) async {},
              readClipboardFiles: () async => const [],
              readClipboardHtml: () async => html,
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

  Future<void> paste(WidgetTester tester) async {
    editor(tester).placeCaret(text(tester).length);
    await tester.pump();
    await editor(tester).paste();
    await tester.pumpAndSettle();
  }

  testWidgets('the HTML goes in as Markdown, with Undo', (tester) async {
    await open(tester);
    await paste(tester);
    expect(text(tester), 'Hello **world**');
    expect(find.text(AppStrings.pastedAsMarkdown), findsOne);

    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect(text(tester), 'Hello world', reason: 'the plain text, as it was');
    expect(editor(tester).undo(), isTrue);
    expect(text(tester), '', reason: 'one undo step, nothing else is left');
  });

  testWidgets('the page the browser named is linked, as Paste as Markdown', (
    tester,
  ) async {
    html = ClipboardHtml(
      '<title>Docs</title><p>Hello <b>world</b></p>',
      source: Uri.parse('https://example.com/docs'),
    );
    await open(tester);
    await paste(tester);
    expect(text(tester), contains('Hello **world**'));
    expect(text(tester), contains('[Docs](<https://example.com/docs>)'));
    expect(
      find.text(AppStrings.pastedAsMarkdownWithLink('example.com')),
      findsOne,
    );
  });

  testWidgets('with the setting off the plain text is pasted', (tester) async {
    await open(tester, convert: false);
    await paste(tester);
    expect(text(tester), 'Hello world');
    expect(find.text(AppStrings.pastedAsMarkdown), findsNothing);
  });

  testWidgets('with web capture off the plain text is pasted', (tester) async {
    await open(tester, captureOn: false);
    await paste(tester);
    expect(text(tester), 'Hello world');
  });

  testWidgets('HTML that comes to the text it came with is not converted', (
    tester,
  ) async {
    html = const ClipboardHtml('<span>Hello world</span>');
    await open(tester);
    await paste(tester);
    expect(text(tester), 'Hello world');
    expect(find.text(AppStrings.pastedAsMarkdown), findsNothing);
  });

  testWidgets('no HTML on the clipboard pastes the plain text', (tester) async {
    html = null;
    await open(tester);
    await paste(tester);
    expect(text(tester), 'Hello world');
  });

  testWidgets('spreadsheet cells are still a table', (tester) async {
    plain = 'Name\tQty\r\nApples\t3\r\nPears\t12\r\n';
    html = const ClipboardHtml(
      '<table><tr><td>Name</td><td>Qty</td></tr>'
      '<tr><td>Apples</td><td>3</td></tr></table>',
    );
    await open(tester);
    await paste(tester);
    expect(text(tester), startsWith('| Name | Qty |'));
    expect(find.text(AppStrings.pastedAsTable), findsOne);
  });
}
