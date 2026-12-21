// T-UI-02 AC: the phone/narrow layout shows the bottom bar of four places and More;
// switching tabs preserves the library state (expanded folders, selected
// note); the wide layout shows the same 5 tabs in a fixed left
// NavigationRail (T-PP-14, covered in shell_rail_test.dart).
// T-UI-10 AC: the Quick note tab opens `Quick note.md` at the library root,
// creating it when missing; the Search tab is disabled until M3 (R3).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/reminders.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/settings_folders_paths.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_reminder_service.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() async {
    controller = FakeLibrarySession();
    // The phone's bar with every destination, as a layout saved before Search
    // and the quick note were off by default has it.
    await controller.showEveryPlace();
    filePicker = useFakeFilePicker();
  });

  Widget buildApp() {
    return ProviderScope(
      overrides: [librarySessionProvider.overrideWithValue(controller)],
      child: const NimanApp(),
    );
  }

  testWidgets('phone: every destination shows and switching preserves state', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);
    // An empty library's Files page invites to fill it.
    expect(find.byKey(const Key('empty-library')), findsOne);

    // Create a folder, expand it, and create a note inside it.
    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);
    await tester.tap(noteRow('Docs'));
    await settle(tester);
    await tester.longPress(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-new-note')));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'In note',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);

    // Back to the tree (the note opened full-screen).
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);

    // The bar holds the first four places, and More.
    expect(find.byType(PhoneBarView), findsOne);
    for (final name in ['home', 'files', 'todo', 'journal', 'more']) {
      expect(find.byKey(Key('tab-$name')), findsOne, reason: name);
    }
    // The other places are under More, and Settings at its foot.
    await tester.tap(find.byKey(const Key('tab-more')));
    await settle(tester);
    for (final name in ['shelf', 'study']) {
      expect(find.byKey(Key('more-place-$name')), findsOne, reason: name);
    }
    expect(find.byKey(const Key('more-settings')), findsOne);

    // Go to the Settings tab and back: the tree keeps its expansion.
    await openPlace(tester, 'settings');
    await settle(tester);
    // The first section heading: what the settings list opens on.
    expect(find.text(AppStrings.settingsSectionAppearance), findsOne);
    await tester.tap(find.byKey(const Key('tab-files')));
    await settle(tester);
    expect(noteRow('Docs'), findsOne);
  });

  testWidgets('sort toggle flips the tree order and persists (T-UI-03)', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    // Three notes created out of alphabetical order: the tree sorts them.
    await controller.createNote(parentPath: '', name: 'charlie');
    await controller.createNote(parentPath: '', name: 'alpha');
    await controller.createNote(parentPath: '', name: 'bravo');
    await settle(tester);

    Finder row(String name) => find.descendant(
      of: find.byType(NoteTree),
      matching: find.text('$name.md'),
    );
    double topOf(String name) => tester.getCenter(row(name)).dy;

    // Ascending default.
    expect(topOf('alpha'), lessThan(topOf('bravo')));
    expect(topOf('bravo'), lessThan(topOf('charlie')));

    await tester.tap(find.byKey(const Key('toggle-sort')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('sort-descending')));
    await settle(tester);

    // Descending now; persisted in the session.
    expect(topOf('charlie'), lessThan(topOf('bravo')));
    expect(topOf('bravo'), lessThan(topOf('alpha')));
    expect(await controller.treeSort, TreeSort.nameDesc);

    // The menu's ascending entry returns it.
    await tester.tap(find.byKey(const Key('toggle-sort')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('sort-ascending')));
    await settle(tester);
    expect(topOf('alpha'), lessThan(topOf('charlie')));
    expect(await controller.treeSort, TreeSort.nameAsc);
  });

  testWidgets('quick note: nothing opens by default, create names the note', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await quickNoteInBar(tester, controller);
    await openPlace(tester, 'quicknote');
    await settle(tester);

    // No note is opened or created on entering the tab.
    expect(
      find.text(
        'No quick note yet. Choose an existing note, or create '
        'a new one — the quick note opens here.',
      ),
      findsOne,
    );
    expect(find.byType(NoteView), findsNothing);
    expect(await controller.ops!.find('Quick note.md'), isNull);

    // Create one with a custom name.
    await tester.tap(find.byKey(const Key('quick-note-create')));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Scratch pad',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(find.byType(NoteView), findsOneWidget);
    expect(find.text('Scratch pad.md'), findsOneWidget); // app bar title.
    expect(await controller.ops!.quickNotePath, 'Scratch pad.md');

    // Back returns to the Files tab (arrow behaves like any note-open).
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(PhoneBarView), findsOne);
    expect(noteRow('Scratch pad.md'), findsOne);
  });

  testWidgets('quick note: pick an existing note from the tree', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createNote(parentPath: '', name: 'Scratch');
    await controller.createNote(parentPath: '', name: 'Other');
    await settle(tester);

    await quickNoteInBar(tester, controller);
    await openPlace(tester, 'quicknote');
    await settle(tester);
    await tester.tap(find.byKey(const Key('quick-note-choose')));
    await settle(tester);

    // The dialog tree lists the notes; picking one sets + opens it.
    expect(find.text('Choose quick note'), findsOne);
    await tester.tap(
      find.descendant(
        of: find.byType(NoteTree),
        matching: find.text('Scratch.md'),
      ),
    );
    await settle(tester);

    expect(await controller.ops!.quickNotePath, 'Scratch.md');
    expect(find.byType(NoteView), findsOneWidget);
    expect(find.text('Scratch.md'), findsOneWidget); // app bar title.
  });

  testWidgets('quick note: the chooser never flashes behind the note', (
    tester,
  ) async {
    // The tab shell stays painted under the opening note for the length
    // of the fade, so a Quick note tab body that still held the
    // choose/create screen showed through it — a screen the user had
    // already answered (user, 2026-09-09).
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createNote(parentPath: '', name: 'Scratch');
    await controller.ops!.setQuickNotePath(path: 'Scratch.md');
    await settle(tester);

    await quickNoteInBar(tester, controller);
    await openPlace(tester, 'quicknote');
    // Mid-fade: the shell is still painted under the note.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('quick-note-choose')), findsNothing);
    expect(find.byKey(const Key('quick-note-create')), findsNothing);

    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    expect(find.byKey(const Key('quick-note-choose')), findsNothing);
  });

  testWidgets('quick note: a quick note that is gone asks again', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createNote(parentPath: '', name: 'Scratch');
    await controller.ops!.setQuickNotePath(path: 'Scratch.md');
    await controller.delete('Scratch.md');
    await settle(tester);

    await quickNoteInBar(tester, controller);
    await openPlace(tester, 'quicknote');
    await settle(tester);

    expect(find.byKey(const Key('quick-note-choose')), findsOneWidget);
    expect(await controller.ops!.quickNotePath, isNull);
  });

  testWidgets('each tab names itself in the app bar', (tester) async {
    // The Files tab said "Niman", which named the app on a screen that
    // is about the tree (user, 2026-09-09).
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);
    expect(find.widgetWithText(AppBar, AppStrings.tabFiles), findsOne);
    expect(find.widgetWithText(AppBar, AppStrings.appTitle), findsNothing);

    await openPlace(tester, 'settings');
    await settle(tester);
    expect(find.widgetWithText(AppBar, AppStrings.tabSettings), findsOne);
  });

  testWidgets('quick note: choosing in Settings is honored by the tab', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createNote(parentPath: '', name: 'Scratch');
    await settle(tester);

    // Choose "Scratch.md" in Settings: the tile shows it after the pick.
    // The row sits in the pushed Folders area (issue #104).
    await openPlace(tester, 'settings');
    await settle(tester);
    // The areas list is longer than the window; the row is built as it
    // scrolls in.
    final foldersArea = find.byKey(const Key('settings-area-folders'));
    await tester.scrollUntilVisible(
      foldersArea,
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('settings-areas')),
        matching: find.byType(Scrollable),
      ),
    );
    await settle(tester);
    await tester.tap(foldersArea);
    await settle(tester);
    // The folders list builds lazily and subtitles made the rows
    // tall: drag the area screen's own list (not the home's behind
    // it) until the row is on screen.
    final foldersList = find.descendant(
      of: find.byType(SettingsFoldersPathsScreen),
      matching: find.byType(Scrollable),
    );
    final quickNoteRow = find.byKey(const Key('quick-note-setting'));
    for (var i = 0; i < 5; i++) {
      if (quickNoteRow.evaluate().isNotEmpty &&
          tester.getCenter(quickNoteRow).dy < 800) {
        break;
      }
      await tester.drag(foldersList, const Offset(0, -300));
      await settle(tester);
    }
    expect(find.text('Not set yet'), findsOne);
    await tester.tap(find.byKey(const Key('quick-note-setting')));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NoteTree),
        matching: find.text('Scratch.md'),
      ),
    );
    await settle(tester);

    expect(find.text('Scratch.md'), findsOne);
    expect(await controller.ops!.quickNotePath, 'Scratch.md');

    // Back on the settings home: the area screen covered the bottom
    // nav, and the tile lives there.
    await tester.tap(find.backButton());
    await settle(tester);

    // The bottom-nav tile now opens the chosen note directly (no detour
    // through the tab body).
    await quickNoteInBar(tester, controller);
    await openPlace(tester, 'quicknote');
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    expect(find.text('Scratch.md'), findsOneWidget); // app bar title.

    // Back from the note lands on Settings, the tab the tile was tapped
    // from — not back to a Quick note tab (there is none).
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(PhoneBarView), findsOne);
    expect(find.byType(NoteTree), findsNothing);
  });

  testWidgets('FAB creates at the library root, not in the selected folder; '
      'menu offers all actions (T-UI-05, #850)', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createFolder(parentPath: '', name: 'Docs');
    await settle(tester);

    // Select the folder: the Files view's New makes the note at the root.
    await tester.tap(noteRow('Docs'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('new-note-fab')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('new-note-action')));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'In root',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('In root.md'), isNotNull);

    // Long-press the note: creating in its folder is offered; New folder
    // is not
    // (file row); Rename/Move/Delete are.
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.longPress(noteRow('In root.md'));
    await settle(tester);
    expect(find.byKey(const Key('menu-new-note')), findsOne);
    expect(find.byKey(const Key('menu-new-folder')), findsNothing);
    expect(find.byKey(const Key('menu-rename')), findsOne);
    expect(find.byKey(const Key('menu-move')), findsOne);
    expect(find.byKey(const Key('menu-delete')), findsOne);

    // Rename through the menu. The sheet scrolls once its rows outgrow
    // the cap (the desktop "open outside Niman" entries push it there,
    // issue #76), so reach each row rather than assuming where it landed.
    final rename = find.byKey(const Key('menu-rename'));
    await tester.ensureVisible(rename);
    await settle(tester);
    await tester.tap(rename);
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Renamed',
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('Renamed.md'), isNotNull);

    // Delete through the menu (trash toggle default on).
    await tester.longPress(noteRow('Renamed.md'));
    await settle(tester);
    final delete = find.byKey(const Key('menu-delete'));
    await tester.ensureVisible(delete);
    await settle(tester);
    await tester.tap(delete);
    await settle(tester);
    expect(await controller.ops!.find('Renamed.md'), isNull);
  });

  // The Files view shows the whole library, so its New starts at the top
  // of it: the note selected in the tree — on a phone, the open note to
  // the library's rule — does not pull the new one into its folder. Its
  // own row menu still makes one beside it.
  testWidgets('FAB creates at the root even with a note in a folder '
      'selected; the row menu creates beside it', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await controller.createFolder(parentPath: '', name: 'Docs');
    await controller.createNote(parentPath: 'Docs', name: 'Plan');
    await settle(tester);

    await tester.tap(noteRow('Docs')); // select + expand
    await settle(tester);
    await tester.tap(noteRow('Plan.md'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('new-note-fab')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('new-note-action')));
    await settle(tester);
    await tester.enterText(dialogField(), 'At root');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('At root.md'), isNotNull);
    expect(await controller.ops!.find('Docs/At root.md'), isNull);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.longPress(noteRow('Plan.md'));
    await settle(tester);
    final here = find.byKey(const Key('menu-new-note'));
    await tester.ensureVisible(here);
    await settle(tester);
    await tester.tap(here);
    await settle(tester);
    await tester.enterText(dialogField(), 'Beside');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('Docs/Beside.md'), isNotNull);
  });

  testWidgets('search tab shows the search screen (M3)', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    await openPlace(tester, 'search');
    expect(find.byKey(const Key('search-query')), findsOne);
    expect(find.textContaining('Type to search the library'), findsOne);

    // Tags, in the box's ⋮ menu, flips to the Tags screen and back (T-M3-06).
    await tester.tap(find.byKey(const Key('search-options')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('open-tags')));
    await settle(tester);
    expect(find.text('No tags yet — add a #tag or frontmatter tags'), findsOne);
    await tester.tap(find.byKey(const Key('tags-back')));
    await settle(tester);
    expect(find.byKey(const Key('search-query')), findsOne);
  });

  testWidgets('a reminder tap opens the Todo tab (T-TD-07)', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    final reminders = FakeReminderService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          reminderServiceProvider.overrideWithValue(reminders),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    expect(find.byKey(const Key('empty-library')), findsOne);

    reminders.tap(todoReminderPayload);
    await settle(tester);
    expect(find.text('No open tasks yet'), findsOne);
    await reminders.dispose();
  });

  testWidgets('a tap-started app lands on the Todo tab (T-TD-07)', (
    tester,
  ) async {
    setSurfaceSize(tester, const Size(390, 844));
    final reminders = FakeReminderService(launchPayload: todoReminderPayload);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          reminderServiceProvider.overrideWithValue(reminders),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await settle(tester);
    expect(find.text('No open tasks yet'), findsOne);
    await reminders.dispose();
  });

  testWidgets('the Todo add button creates a task (T-TD-08)', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    final reminders = FakeReminderService();
    final todos = FakeTodoSource();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          reminderServiceProvider.overrideWithValue(reminders),
          todoSourceFactoryProvider.overrideWithValue((_) => todos),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await tester.tap(
      find.descendant(
        of: find.byType(PhoneBarView),
        matching: find.text('Todo'),
      ),
    );
    await settle(tester);
    expect(find.text('No open tasks yet'), findsOne);

    // The `+` is the same on Todo; held, it adds a task.
    await tester.longPress(find.byKey(const Key('new-note-fab')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('todo-dialog-field')),
      'shell task',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('todo-dialog-save')));
    await settle(tester);
    expect(find.text('shell task'), findsOneWidget);
    // The add stamps the creation date.
    expect(
      todos.todoLines.single,
      matches(RegExp(r'^\d{4}-\d{2}-\d{2} shell task$')),
    );
    await reminders.dispose();
  });

  // 2026-09-08 user feedback: Files and Todo put a `+` in the same
  // corner, so scaling one out and the next one in read as a flicker on a
  // button that never moved. Scaffold decides by comparing the FAB's key,
  // so one shared key is what keeps the slot still.
  testWidgets('the places share one + in one Scaffold slot', (tester) async {
    setSurfaceSize(tester, const Size(390, 844));
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    Key? fabSlotKey() {
      final scaffold = tester.widget<Scaffold>(
        find
            .byType(Scaffold)
            .at(tester.widgetList<Scaffold>(find.byType(Scaffold)).length - 1),
      );
      return scaffold.floatingActionButton?.key;
    }

    expect(find.byKey(const Key('new-note-fab')), findsOne);
    final onFiles = fabSlotKey();
    expect(onFiles, isNotNull);

    await tester.tap(find.byIcon(Icons.check_box_outlined));
    await settle(tester);

    // Same slot key, the same button inside it.
    expect(fabSlotKey(), onFiles);
    expect(find.byKey(const Key('new-note-fab')), findsOne);

    // Search is a page and has no `+` at all: the slot really does empty.
    await openPlace(tester, 'search');
    expect(fabSlotKey(), isNull);
  });

  testWidgets('wide layout keeps the split, with no tab bar', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);

    // No bottom navigation on the wide split layout.
    expect(find.byType(PhoneBarView), findsNothing);
    // The pane of an empty library invites to fill it, in the launcher's
    // place.
    expect(find.byKey(const Key('empty-library')), findsOne);
    expect(find.byKey(const Key('empty-library-write')), findsOne);
  });
}
