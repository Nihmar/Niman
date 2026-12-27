// The `/` menu (#1465): a `/` at the start of an empty line lists the context
// menu's inserts, the words after it filter them, and Enter, Tab or a tap runs
// one on the line, the `/…` gone.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/editor/slash_menu_items.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/editor_menu.dart';
import 'package:niman/src/ui/strings.dart';

void main() {
  late SourceBuffer buffer;
  late MarkdownSurfaceController surface;
  late int diagrams;

  /// The note's own menu, its commands on [surface].
  ContextMenuPart menu() => editorMenu(
    active: const <ToolbarItem>{},
    headingLevel: 0,
    run: (command, {context = 0}) =>
        surface.applyLineCommand(command, context: context),
    onFootnote: () {},
    onDiagram: () => diagrams++,
  );

  Future<MarkdownSourceViewState> pump(
    WidgetTester tester,
    String text, {
    MarkdownSurfaceMode mode = MarkdownSurfaceMode.source,
    TargetPlatform platform = TargetPlatform.linux,
    bool withMenu = true,
  }) async {
    diagrams = 0;
    buffer = SourceBuffer.fromText(text);
    surface = MarkdownSurfaceController(buffer);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: platform),
        home: Scaffold(
          body: Builder(
            builder: (context) => MarkdownSurface(
              buffer: buffer,
              surface: surface,
              mode: mode,
              theme: markdownThemeOf(context),
              showLineNumbers: false,
              editorMenu: withMenu ? menu : null,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    return tester.state(find.byType(MarkdownSourceView));
  }

  /// The platform reports the whole note as [text], the caret at the `|`.
  Future<void> type(WidgetTester tester, String text) async {
    final caret = text.indexOf('|');
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text.replaceFirst('|', ''),
        selection: TextSelection.collapsed(offset: caret),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump();
  }

  test('the list is what the menu inserts, the small headings last', () {
    final ids = [for (final item in slashMenuItems(menu())) item.id];
    expect(ids.take(4), [
      'menu-heading-1',
      'menu-heading-2',
      'menu-heading-3',
      'menu-list',
    ]);
    expect(ids.last, 'menu-heading-6');
    expect(
      ids,
      containsAll(['menu-table', 'menu-callout', 'menu-diagram', 'menu-quote']),
    );
    // What is no insert, or cannot run, is not there.
    expect(ids, isNot(contains('menu-body')));
    expect(ids, isNot(contains('menu-link')));
    expect(ids, isNot(contains('menu-bold')));
  });

  test('a match by the start, then inside, then by the English id', () {
    ContextMenuAction item(String id, String label) => ContextMenuAction(
      id: 'menu-$id',
      label: label,
      icon: Icons.abc,
      onPressed: () {},
    );
    final items = [
      item('ordered-list', 'Elenco numerato'),
      item('table', 'Tabella'),
      item('quote', 'Citazione'),
      item('view', "Vista dell'età"),
    ];
    List<String> match(String query) => [
      for (final item in matchSlashItems(items, query)) item.label,
    ];
    expect(match('ta'), ['Tabella', 'Citazione', "Vista dell'età"]);
    expect(match('ETA'), ["Vista dell'età"]);
    expect(match('ordered l'), ['Elenco numerato']);
    expect(match('quote'), ['Citazione']);
    expect(match('home/alex'), isEmpty);
  });

  for (final mode in MarkdownSurfaceMode.values) {
    testWidgets('typed, filtered and run in ${mode.name}', (tester) async {
      final state = await pump(tester, 'One\n\nTwo\n', mode: mode);
      tester
          .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          .placeCaret(4);
      await tester.pump();
      await type(tester, 'One\n/|\nTwo\n');
      expect(state.isSlashMenuShown, isTrue);
      expect(find.byKey(const Key('slash-heading-1')), findsOneWidget);
      await type(tester, 'One\n/tab|\nTwo\n');
      expect(find.byKey(const Key('slash-heading-1')), findsNothing);
      expect(find.byKey(const Key('slash-table')), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(state.isSlashMenuShown, isFalse);
      expect(buffer.text, startsWith('One\n\n|'));
      expect(buffer.text, endsWith('|\n\nTwo\n'));
      expect(buffer.text, isNot(contains('/tab')));
    });
  }

  testWidgets('a callout and a heading land where the line was', (
    tester,
  ) async {
    await pump(tester, '');
    await type(tester, '/callout|');
    await press(tester, LogicalKeyboardKey.tab);
    expect(buffer.text, '> [!note]\n> ');
    expect(surface.selection.extent, buffer.length);

    await pump(tester, '');
    await type(tester, '/heading 2|');
    await press(tester, LogicalKeyboardKey.enter);
    expect(buffer.text, '## ');
    expect(surface.selection.extent, 3);
  });

  testWidgets('every row leaves no slash behind', (tester) async {
    for (final item in slashMenuItems(menu())) {
      final name = item.id.replaceFirst('menu-', '').replaceAll('-', ' ');
      await pump(tester, '');
      await type(tester, '/$name|');
      await press(tester, LogicalKeyboardKey.enter);
      expect(buffer.text, isNot(contains('/')), reason: name);
      if (name != 'diagram' && name != 'footnote') {
        expect(buffer.text, isNotEmpty, reason: name);
      }
    }
  });

  testWidgets('a command with a dialog runs on the emptied line', (
    tester,
  ) async {
    await pump(tester, '');
    await type(tester, '/${AppStrings.toolbarDiagram.substring(0, 4)}|');
    await press(tester, LogicalKeyboardKey.enter);
    expect(diagrams, 1);
    expect(buffer.text, isEmpty);
  });

  testWidgets('the arrows go round and scroll the row into sight', (
    tester,
  ) async {
    await pump(tester, '');
    await type(tester, '/|');
    expect(find.byKey(const Key('slash-heading-6')), findsNothing);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(find.byKey(const Key('slash-heading-6')), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(buffer.text, '## ');
  });

  testWidgets('a tap runs a row, on a phone too', (tester) async {
    await pump(tester, '', platform: TargetPlatform.android);
    await type(tester, '/quo|');
    await tester.tap(find.byKey(const Key('slash-quote')));
    await tester.pump();
    expect(buffer.text, '> ');
  });

  testWidgets('only at the start of an empty line', (tester) async {
    final state = await pump(tester, '');
    for (final text in ['and/|', '/|or', ' /|', '- /|', '/ |', '/usr|']) {
      await type(tester, text);
      expect(state.isSlashMenuShown, isFalse, reason: text);
    }
  });

  testWidgets('not in code, nor in the frontmatter', (tester) async {
    var state = await pump(tester, '```\n\n```\n');
    tester
        .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
        .placeCaret(4);
    await tester.pump();
    await type(tester, '```\n/|\n```\n');
    expect(state.isSlashMenuShown, isFalse);

    state = await pump(tester, '---\ntitle: x\n\n---\n');
    tester
        .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
        .placeCaret(13);
    await tester.pump();
    await type(tester, '---\ntitle: x\n/|\n---\n');
    expect(state.isSlashMenuShown, isFalse);
  });

  testWidgets('Escape keeps it closed until the slash goes', (tester) async {
    final state = await pump(tester, '');
    await type(tester, '/|');
    await press(tester, LogicalKeyboardKey.escape);
    expect(state.isSlashMenuShown, isFalse);
    await type(tester, '/t|');
    expect(state.isSlashMenuShown, isFalse);
    expect(buffer.text, '/t');
    await type(tester, '|');
    await type(tester, '/|');
    expect(state.isSlashMenuShown, isTrue);
  });

  testWidgets('a caret that comes by opens nothing', (tester) async {
    final state = await pump(tester, '/table\n\n');
    tester
        .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
        .placeCaret(6);
    await tester.pump();
    expect(state.isSlashMenuShown, isFalse);
  });

  testWidgets('undo brings back what was typed', (tester) async {
    await pump(tester, '');
    await type(tester, '/rule|');
    await press(tester, LogicalKeyboardKey.enter);
    expect(buffer.text, '---');
    surface.undo();
    await tester.pump();
    expect(buffer.text, isEmpty);
    surface.undo();
    await tester.pump();
    expect(buffer.text, '/rule');
  });

  testWidgets('nothing where the editor has no menu', (tester) async {
    final state = await pump(tester, '', withMenu: false);
    await type(tester, '/|');
    expect(state.isSlashMenuShown, isFalse);
  });
}
