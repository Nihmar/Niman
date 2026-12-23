// The frontmatter fields panel (#157) in the **live editor**: the same rows
// the read pane shows, at the top of the editor, above the note's first line.
// These drive the editor through `NoteView` and the note's own buffer — no
// widget class from the panel is imported — so they say what the panel does to
// the file, not how it is built. The read pane's own cases are in
// `frontmatter_fields_test.dart`; together the two hold that one widget serves
// both surfaces.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';

/// The note the editor is handed.
const String _note =
    '---\n'
    'title: Enciclopedia\n'
    'tags: [Celestia, worldbuilding]\n'
    'date: 2026-09-01\n'
    'pinned: false\n'
    '---\n'
    '\n'
    'Body text.\n';

/// A note view over [note] with the **editor** on stage, not the read pane.
Widget _app(
  String note, {
  bool typewriter = false,
  bool panelInSource = true,
  bool live = false,
  bool read = false,
}) => MaterialApp(
  home: Scaffold(
    body: NoteView(
      path: '/tmp/niman-frontmatter-editor-test.md',
      options: NoteEditorOptions(
        showLineNumbers: true,
        autofocusEditor: false,
        typewriter: typewriter,
        frontmatterPanelInSource: panelInSource,
      ),
      showWysiwyg: live,
      showPreview: read,
      services: NoteServices(
        readNote: (_) async => note,
        writeNote: (_, _) async {},
      ),
    ),
  ),
);

/// The note as the editor holds it now.
String _text(WidgetTester tester) => tester
    .state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView, skipOffstage: false),
    )
    .widget
    .buffer
    .text;

/// The editor on stage.
MarkdownSourceViewState _editorOf(WidgetTester tester) =>
    tester.state(find.byType(MarkdownSourceView, skipOffstage: false));

/// The editor's scroll.
ScrollController _scrollOf(WidgetTester tester) =>
    tester.widget<MarkdownSurface>(find.byType(MarkdownSurface)).controller!;

/// Where the line at [offset] is drawn on the screen.
double _lineTop(WidgetTester tester, int offset) =>
    _editorOf(tester).caretRectAt(offset)!.top;

/// Where every line drawn now is on the screen, by its number.
Map<int, double> _lineTops(WidgetTester tester) {
  final editor = _editorOf(tester);
  final buffer = editor.widget.buffer;
  return {
    for (var line = 0; line < buffer.lineCount; line++)
      line: ?editor.caretRectAt(buffer.offsetOfLine(line))?.top,
  };
}

/// Opens the field dialog and fills it in.
Future<void> _fillField(
  WidgetTester tester, {
  String? key,
  String? type,
  String? value,
}) async {
  if (key != null) {
    await tester.enterText(find.byKey(const Key('frontmatter-key-field')), key);
  }
  if (type != null) {
    await tester.tap(find.byKey(const Key('frontmatter-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(type).last);
    await tester.pumpAndSettle();
  }
  if (value != null) {
    await tester.enterText(
      find.byKey(const Key('frontmatter-value-field')),
      value,
    );
  }
  await tester.tap(find.byKey(const Key('frontmatter-save')));
  await tester.pumpAndSettle();
}

/// Opens the fields panel through its handle: the panel opens closed (#157).
Future<void> _openPanel(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('frontmatter-collapse-toggle')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the editor shows the same rows above the note', (tester) async {
    await tester.pumpWidget(_app(_note));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('frontmatter-fields')),
      findsOneWidget,
      reason: 'the live editor shows the note frontmatter as a panel',
    );
    await _openPanel(tester);
    // One row per key, the key's own type chip, and the add row last.
    expect(find.byKey(const Key('frontmatter-field-title')), findsOneWidget);
    expect(find.byKey(const Key('frontmatter-type-title')), findsOneWidget);
    expect(find.byKey(const Key('frontmatter-field-pinned')), findsOneWidget);
    expect(find.byKey(const Key('frontmatter-add')), findsOneWidget);
    // The note's own first line is still there, under the panel.
    expect(_text(tester), _note);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a field edit in the editor writes the note', (tester) async {
    await tester.pumpWidget(_app(_note));
    await tester.pumpAndSettle();

    await _openPanel(tester);
    await tester.tap(find.byKey(const Key('frontmatter-value-title')));
    await tester.pumpAndSettle();
    await _fillField(tester, value: 'Nuova');

    final parsed = parseFrontmatter(_text(tester))!;
    expect(parsed.title, 'Nuova');
    expect(_text(tester), contains('title: Nuova\n'));

    // One edit, undoable like any other.
    final editor = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView, skipOffstage: false),
    );
    expect(editor.undo(), isTrue);
    expect(_text(tester), _note);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a field edit keeps the caret on the body character it was on', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_note));
    await tester.pumpAndSettle();
    final editor = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView, skipOffstage: false),
    );
    final caret = _note.indexOf('text.');
    editor.select(SelectionModel.at(caret));
    await tester.pumpAndSettle();

    await _openPanel(tester);
    await tester.tap(find.byKey(const Key('frontmatter-value-title')));
    await tester.pumpAndSettle();
    await _fillField(tester, value: 'A much longer title');

    final grew = _text(tester).length - _note.length;
    expect(grew, greaterThan(0));
    expect(editor.selection.extent, caret + grew);
    expect(_text(tester).substring(editor.selection.extent), 'text.\n');
  });

  testWidgets('adding and removing a field in the editor', (tester) async {
    await tester.pumpWidget(_app(_note));
    await tester.pumpAndSettle();

    await _openPanel(tester);
    await tester.tap(find.byKey(const Key('frontmatter-add')));
    await tester.pumpAndSettle();
    await _fillField(tester, key: 'people', type: 'list', value: 'Ada, Grace');

    expect(_text(tester), contains('people: [Ada, Grace]\n'));
    expect(parseFrontmatter(_text(tester))!.fields['people'], ['Ada', 'Grace']);
    expect(
      find.byKey(const Key('frontmatter-chip-people-Ada')),
      findsOneWidget,
      reason: 'a list is drawn as a list in the editor too',
    );

    await tester.tap(find.byKey(const Key('frontmatter-remove-pinned')));
    await tester.pumpAndSettle();
    expect(_text(tester), isNot(contains('pinned:')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the raw YAML is one toggle away in the editor', (tester) async {
    await tester.pumpWidget(_app(_note));
    await tester.pumpAndSettle();
    await _openPanel(tester);
    expect(find.byKey(const Key('frontmatter-toggle-pinned')), findsOneWidget);

    await tester.tap(find.byKey(const Key('frontmatter-raw-toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('frontmatter-raw')), findsOneWidget);
    expect(
      find.byKey(const Key('frontmatter-toggle-pinned')),
      findsNothing,
      reason: 'the fields give way to the source they were read from',
    );

    await tester.tap(find.byKey(const Key('frontmatter-raw-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('frontmatter-toggle-pinned')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a block the parser refuses shows no rows in the editor', (
    tester,
  ) async {
    const malformed =
        '---\n'
        'title: [unclosed\n'
        '---\n'
        '\n'
        'Body text.\n';
    await tester.pumpWidget(_app(malformed));
    await tester.pumpAndSettle();
    await _openPanel(tester);

    expect(find.byKey(const Key('frontmatter-panel-error')), findsOneWidget);
    expect(
      find.byKey(const Key('frontmatter-add')),
      findsNothing,
      reason: 'a block the parser refused is not one to add keys to',
    );
    expect(find.byKey(const Key('frontmatter-raw')), findsOneWidget);
    expect(find.byKey(const Key('frontmatter-toggle-pinned')), findsNothing);
    // Nothing the panel draws changed the note: the YAML is left as written.
    expect(_text(tester), malformed);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a library that wants no panel in source mode has it in the '
      'others', (tester) async {
    final panel = find.byKey(const Key('frontmatter-fields'));
    await tester.pumpWidget(_app(_note, panelInSource: false));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    final top = _lineTop(tester, 0);
    expect(top, lessThan(40), reason: 'the text takes the room');

    await tester.pumpWidget(_app(_note, panelInSource: false, live: true));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);

    await tester.pumpWidget(_app(_note, panelInSource: false, read: true));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);

    await tester.pumpWidget(_app(_note, panelInSource: false));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(_lineTop(tester, 0), top);
    expect(tester.takeException(), isNull);
  });

  // The panel is the note's head and scrolls with it (#157). It used to sit
  // over the editor and leave as the note was scrolled: the editor grew into
  // its room, and the text jumped by the panel's height, there and back.
  testWidgets('the text moves by what is scrolled and no more, past the panel '
      'and back', (tester) async {
    await tester.pumpWidget(_app('$_note${'Body text.\n' * 80}'));
    await tester.pumpAndSettle();
    await _openPanel(tester);
    final scroll = _scrollOf(tester);
    final panel = tester.getRect(find.byKey(const Key('frontmatter-fields')));

    final way = [for (var y = 0.0; y <= 600; y += 40) y];
    var last = 0.0;
    for (final y in [...way, ...way.reversed]) {
      final before = _lineTops(tester);
      scroll.jumpTo(y);
      await tester.pumpAndSettle();
      expect(scroll.offset, y);
      final after = _lineTops(tester);
      final both = before.keys.toSet().intersection(after.keys.toSet());
      expect(both, isNotEmpty);
      for (final line in both) {
        expect(
          after[line]! - before[line]!,
          moreOrLessEquals(last - y, epsilon: 0.5),
          reason: 'line $line, scrolled from $last to $y',
        );
      }
      last = y;
    }
    expect(
      tester.getRect(find.byKey(const Key('frontmatter-fields'))),
      panel,
      reason: 'back at the top the panel is as it was left: open, in place',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a note barely longer than its pane does not bounce', (
    tester,
  ) async {
    await tester.pumpWidget(_app('$_note${'Body text.\n' * 16}'));
    await tester.pumpAndSettle();
    await _openPanel(tester);
    final scroll = _scrollOf(tester);
    final end = scroll.position.maxScrollExtent;
    expect(end, greaterThan(0));

    scroll.jumpTo(end);
    await tester.pumpAndSettle();
    expect(scroll.position.maxScrollExtent, end);
    expect(scroll.offset, end);
  });

  // #522: the caret going from the head to the body put the panel away, and
  // the text under the caret went up by it.
  testWidgets('typewriter: the caret crossing the head leaves the text where '
      'it is', (tester) async {
    await tester.pumpWidget(_app(_note, typewriter: true));
    await tester.pumpAndSettle();
    final editor = _editorOf(tester);
    final body = _note.indexOf('Body');
    editor
      ..requestKeyboard()
      ..placeCaret(0);
    await tester.pumpAndSettle();
    final top = _lineTop(tester, body);
    final offset = _scrollOf(tester).offset;

    editor.placeCaret(body);
    await tester.pumpAndSettle();
    expect(
      _lineTop(tester, body) - top,
      moreOrLessEquals(offset - _scrollOf(tester).offset, epsilon: 0.5),
      reason: 'the text moves only by what typewriter mode scrolled',
    );
    expect(find.byKey(const Key('frontmatter-fields')), findsOneWidget);
  });
}
