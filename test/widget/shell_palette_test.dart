// Issue #155 in the shell: Ctrl+Shift+P and Ctrl+O open the palette over
// whatever is on screen, what it picks runs through the same handlers
// the keys use, it offers only what can run now, and on a phone the
// search screen is the palette.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/palette/command_needs.dart';
import 'package:niman/src/ui/palette/command_palette.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';
import 'package:niman/src/ui/palette/palette_note_line.dart';
import 'package:niman/src/ui/palette/palette_task_line.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_read_aloud_engine.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    // The voice is the platform's: a fake one, so the table reads the same
    // on every host (#1476).
    final platform = ReadAloudEngine.platform;
    ReadAloudEngine.platform = FakeReadAloudEngine();
    addTearDown(() => ReadAloudEngine.platform = platform);
  });

  Future<void> pumpAt(
    WidgetTester tester,
    Size size, {
    List<String> tasks = const [],
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: tasks),
          ),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    for (final name in ['alpha', 'beta']) {
      await controller.createNote(parentPath: '', name: name);
    }
    await settle(tester);
  }

  Future<void> keys(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool shift = false,
  }) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('palette-field')), text);
    await settle(tester);
  }

  Set<AppCommand> offered(WidgetTester tester) => {
    for (final command
        in tester.widget<CommandPalette>(find.byType(CommandPalette)).commands)
      command.command,
  };
  testWidgets('Ctrl+O finds a note by name and opens it', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'bet');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byKey(const Key('command-palette')), findsNothing);
    expect(
      tester.widget<NoteView>(find.byType(NoteView)).path,
      endsWith('beta.md'),
    );
  });

  testWidgets('Ctrl+Shift+P runs a command, the same as its key', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, 'go settings');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byKey(const Key('settings-search-field')), findsOne);
  });

  testWidgets('a row of the settings opens them at it', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, AppStrings.notionImportTitle);
    await tester.tap(
      find
          .descendant(
            of: find.byType(CommandPalette),
            matching: find.text(AppStrings.notionImportTitle),
          )
          .last,
    );
    await settle(tester);
    expect(
      tester
          .widgetList<SettingsHighlight>(find.byType(SettingsHighlight))
          .map((highlight) => highlight.target),
      contains(SettingsKeys.notionImport),
    );
  });

  testWidgets('a settings action that is a command is listed once', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, AppStrings.reindexTitle);
    final palette = tester.widget<CommandPalette>(find.byType(CommandPalette));
    final settings = palette.settings().map((setting) => setting.title);
    expect(settings, isNot(contains(AppStrings.reindexTitle)));
    expect(settings, isNot(contains(AppStrings.cheatsheetTitle)));
    // A command too, but here it is the setting with its value.
    expect(settings, contains(AppStrings.typewriterTitle));
    expect(offered(tester), contains(AppCommand.reindexLibrary));
  });

  testWidgets('it offers what can run now', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    // No note open: nothing to rename. The palette can still answer
    // with settings rows (#229), so it is the commands that are asked
    // about here, not the list.
    await type(tester, 'rename');
    expect(offered(tester), isNot(contains(AppCommand.renameNote)));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, 'rename');
    expect(offered(tester), contains(AppCommand.renameNote));
  });

  testWidgets('Go to line is offered, Go to heading opens its palette', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    // Offered by name, with the ellipsis of a prompt.
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, 'go to line');
    expect(offered(tester), contains(AppCommand.goToLine));
    expect(find.textContaining('Go to line…'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    await type(tester, 'go to heading');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.byKey(const Key('heading-palette-field')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.byKey(const Key('heading-palette-field')), findsNothing);
  });

  // #207: the palette and the Commands page read one table. Whatever the
  // page says a command needs, the palette offers it exactly when that
  // holds: every command has a handler, and none shows early.

  Set<AppCommand> expected(Set<CommandNeed> met) => {
    for (final command in AppCommand.values)
      if (command != AppCommand.openPalette &&
          command != AppCommand.goToNote &&
          commandNeeds(command).every(met.contains))
        command,
  };

  testWidgets('it offers a command exactly when the Commands page says', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    expect(
      offered(tester),
      expected({
        CommandNeed.wideWindow,
        CommandNeed.notInZen,
        CommandNeed.desktop,
        CommandNeed.proseNote,
        CommandNeed.readsAloud,
      }),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    expect(
      offered(tester),
      expected({
        CommandNeed.openNote,
        CommandNeed.textNote,
        CommandNeed.versions,
        CommandNeed.wideWindow,
        CommandNeed.notInZen,
        CommandNeed.desktop,
        CommandNeed.zenRoom,
        CommandNeed.previewToggle,
        CommandNeed.twoEditors,
        CommandNeed.proseNote,
        CommandNeed.readsAloud,
        // Of no type: it can be made a deck (#533).
        CommandNeed.plainNote,
        // In an editor, which the line commands (#1391) work in.
        CommandNeed.editorOpen,
      }),
    );
  });

  testWidgets("a book open offers none of the editor's commands", (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await controller.seedFile('book.epub');
    await settle(tester);
    await tester.tap(noteRow('book.epub'));
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    // Its file can still be renamed, moved or deleted; it cannot be
    // previewed, tidied or have versions.
    expect(
      offered(tester),
      expected({
        CommandNeed.openNote,
        CommandNeed.wideWindow,
        CommandNeed.notInZen,
        CommandNeed.desktop,
        CommandNeed.zenRoom,
        CommandNeed.twoEditors,
        CommandNeed.proseNote,
        CommandNeed.readsAloud,
      }),
    );
  });

  // The palette as one search, from the shell: Ctrl+O opens it on All,
  // Ctrl+Shift+P on Commands.
  PaletteFilter chipOn(WidgetTester tester) => PaletteFilter.values.firstWhere(
    (filter) =>
        find.byKey(Key('palette-chip-${filter.name}')).evaluate().isNotEmpty &&
        tester
            .widget<ChoiceChip>(find.byKey(Key('palette-chip-${filter.name}')))
            .selected,
  );

  testWidgets('Ctrl+O opens on All, Ctrl+Shift+P on Commands', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyO);
    expect(chipOn(tester), PaletteFilter.all);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await keys(tester, LogicalKeyboardKey.keyP, shift: true);
    expect(chipOn(tester), PaletteFilter.commands);
  });

  testWidgets('the notes by name come first, then the ones that hold the '
      'words', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    controller.searchHits = const [
      SearchHit(noteId: 0, path: 'beta.md', title: 'beta', snippet: ''),
    ];
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'alp');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    final paths = [
      for (final line in tester.widgetList<PaletteNoteLine>(
        find.byType(PaletteNoteLine),
      ))
        line.path,
    ];
    expect(paths, ['alpha.md', 'beta.md']);
  });

  testWidgets('the open tasks with the words are in it, and open the Todo '
      'list', (tester) async {
    await pumpAt(
      tester,
      const Size(1400, 900),
      tasks: ['call the bank +home due:2026-12-24', 'buy bread'],
    );
    await controller.createNote(parentPath: '', name: 'ledger');
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'bank');
    expect(find.byType(PaletteTaskLine), findsOne);
    expect(find.text('call the bank'), findsOne);
    await tester.tap(find.byType(PaletteTaskLine));
    await settle(tester);
    expect(find.byType(TodoTab), findsOne);
  });

  testWidgets('with Todo off there are no tasks, and no chip for them', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900), tasks: ['call the bank']);
    controller.features.value = const Features().withSwitch(
      LibraryFeature.todo,
      on: false,
    );
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyO);
    expect(find.byKey(const Key('palette-chip-tasks')), findsNothing);
    await type(tester, 'bank');
    expect(find.byType(PaletteTaskLine), findsNothing);
  });

  testWidgets('with Search off the text of the notes is not read, and no row '
      'lists the results', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    controller.searchHits = const [
      SearchHit(noteId: 0, path: 'beta.md', title: 'beta', snippet: ''),
    ];
    controller.features.value = const Features().withSwitch(
      LibraryFeature.search,
      on: false,
    );
    await settle(tester);
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'alp');
    await tester.pump(const Duration(milliseconds: 300));
    final paths = [
      for (final line in tester.widgetList<PaletteNoteLine>(
        find.byType(PaletteNoteLine),
      ))
        line.path,
    ];
    expect(paths, ['alpha.md'], reason: 'by name only');
    expect(find.byKey(const Key('palette-show-all')), findsNothing);
  });

  testWidgets('New note makes the note called what was typed, and opens it', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'brand new');
    await tester.tap(find.text(AppStrings.paletteNewNote('brand new')));
    await settle(tester);
    expect(await controller.ops!.find('brand new.md'), isNotNull);
    expect(
      tester.widget<NoteView>(find.byType(NoteView)).path,
      endsWith('brand new.md'),
    );
  });

  testWidgets('the last row opens the Search column on what was typed, the '
      'field ready', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    await keys(tester, LogicalKeyboardKey.keyO);
    await type(tester, 'budget');
    await tester.tap(find.byKey(const Key('palette-show-all')));
    await settle(tester);

    expect(find.byKey(const Key('command-palette')), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-query')),
    );
    expect(field.controller?.text, 'budget');
    expect(field.focusNode?.hasFocus, isTrue);
    expect(find.byKey(const Key('tree-island')), findsOne);
  });

  testWidgets('it hangs under the box of the title bar where there is one', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    final box = tester.getRect(find.byKey(const Key('search-box')));
    await tester.tap(find.byKey(const Key('search-box')));
    await settle(tester);
    final panel = tester.getRect(find.byKey(const Key('command-palette')));
    expect(panel.top, closeTo(box.bottom + 6, 1));
    expect(chipOn(tester), PaletteFilter.all);
  });

  // #206 moved the phone's commands out of the Search tab and into a
  // palette of its own; phone_palette_test covers the ways in.
}
