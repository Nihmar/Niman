// Go to line and the steps through the headings (#1395), on a note open in the
// editor: where the caret lands, what is clamped, and what the view shows.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';

Widget _note(String text, Key key, {bool preview = false}) => MaterialApp(
  home: Scaffold(
    body: NoteView(
      key: key,
      path: '/n/a.md',
      options: const NoteEditorOptions(
        showLineNumbers: true,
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

MarkdownSourceViewState _source(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

/// A note of a heading every ten lines: `# H0` on line 0, `## H1` on line
/// 10 and so on, level 1 on the even ones.
String _note60() {
  final out = StringBuffer();
  for (var line = 0; line < 60; line++) {
    if (line % 10 == 0) {
      out.writeln('${line % 20 == 0 ? '#' : '##'} Head ${line ~/ 10}');
    } else {
      out.writeln('text $line');
    }
  }
  return out.toString();
}

void main() {
  late GlobalKey<State<NoteView>> key;

  setUp(() => key = GlobalKey<State<NoteView>>());

  NoteViewHandle handle() => key.currentState! as NoteViewHandle;

  Future<void> open(WidgetTester tester, String text) async {
    await tester.pumpWidget(_note(text, key));
    await tester.pumpAndSettle();
  }

  testWidgets('Go to line puts the caret on the line and column', (
    tester,
  ) async {
    await open(tester, _note60());
    handle().goToLine((line: 25, column: 3));
    await tester.pumpAndSettle();
    final source = _source(tester);
    final buffer = source.widget.buffer;
    final offset = source.selection.extent;
    expect(buffer.lineOf(offset), 24);
    expect(offset - buffer.offsetOfLine(24), 2);
    expect(handle().caretPlace, (line: 25, column: 3, lines: 61));
  });

  testWidgets('Go to line clamps into the note, and shows the clamp', (
    tester,
  ) async {
    await open(tester, _note60());
    handle().goToLine((line: 9999, column: 9999));
    await tester.pumpAndSettle();
    final place = handle().caretPlace!;
    expect(place.line, 61);
    expect(place.column, 1, reason: 'the last line is empty');
    expect(handle().clampLineTarget((line: 3, column: 99)), (
      line: 3,
      column: 7,
    ));
    handle().goToLine((line: 0, column: null));
    await tester.pumpAndSettle();
    expect(handle().caretPlace!.line, 1);
  });

  testWidgets('Go to line brings a far line into the view', (tester) async {
    final text = [for (var i = 0; i < 400; i++) 'line $i'].join('\n');
    await open(tester, text);
    handle().goToLine((line: 300, column: null));
    await tester.pumpAndSettle();
    expect(find.text('line 299', findRichText: true), findsOneWidget);
  });

  testWidgets('Next and Previous heading step through the outline', (
    tester,
  ) async {
    await open(tester, _note60());
    final source = _source(tester);
    int caretLine() => source.widget.buffer.lineOf(source.selection.extent);
    expect(caretLine(), 0);
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(caretLine(), 10);
    handle().stepHeading(1);
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(caretLine(), 30);
    handle().stepHeading(-1);
    await tester.pumpAndSettle();
    expect(caretLine(), 20);
    // From the middle of a section: the next one below, the one above.
    handle().goToLine((line: 45, column: null));
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(caretLine(), 50);
    handle().goToLine((line: 45, column: null));
    handle().stepHeading(-1);
    await tester.pumpAndSettle();
    expect(caretLine(), 40);
  });

  testWidgets("the caret goes to the heading's text, not its hashes", (
    tester,
  ) async {
    await open(tester, _note60());
    final source = _source(tester);
    handle().goToHeading(10);
    await tester.pumpAndSettle();
    final buffer = source.widget.buffer;
    expect(source.selection.extent - buffer.offsetOfLine(10), 3);
    expect(source.selection.isCollapsed, isTrue);
  });

  testWidgets('there is nothing past the first and the last heading', (
    tester,
  ) async {
    await open(tester, _note60());
    final source = _source(tester);
    handle().goToLine((line: 55, column: null));
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(source.widget.buffer.lineOf(source.selection.extent), 54);
    handle().goToLine((line: 1, column: null));
    handle().stepHeading(-1);
    await tester.pumpAndSettle();
    expect(source.widget.buffer.lineOf(source.selection.extent), 0);
  });

  testWidgets("the headings are the editor's as they are now, edit included", (
    tester,
  ) async {
    await open(tester, 'a\nb\n\nc');
    final source = _source(tester);
    expect(handle().headings, isEmpty);
    source.replaceText(0, 1, '# New');
    expect(handle().headings.map((h) => (h.line, h.text)), [(0, 'New')]);
    source.placeCaret(source.widget.buffer.length);
    handle().stepHeading(-1);
    await tester.pumpAndSettle();
    expect(source.selection.extent, 2);
  });

  testWidgets('a note shown only as its preview has no caret to move', (
    tester,
  ) async {
    await tester.pumpWidget(_note(_note60(), key, preview: true));
    await tester.pumpAndSettle();
    expect(handle().caretPlace, isNull);
    handle().goToLine((line: 5, column: null));
    handle().stepHeading(1);
    await tester.pumpAndSettle();
    expect(find.byType(MarkdownSourceView), findsNothing);
  });
}
