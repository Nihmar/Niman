// #535: the Home in the shell — its destination, its tiles on the desktop
// grid and in the phone's column, what they read, and where they lead.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_activity.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_sync_service.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/full_home.dart';
import '../fakes/shell_harness.dart';

const _phone = Size(390, 844);
// Wide enough that the Home's pane holds the grid (#712: Home is a pane
// tab on a wide window, and the grid needs HomeGridMetrics.minWidth).
const _desktop = Size(1600, 900);

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late FakeTodoSource todo;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    todo = FakeTodoSource(
      todo: ['(A) Send the quote +alpha due:2026-01-01', 'Renew the domain'],
    );
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    String parent = '/fake',
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => todo),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker, parent: parent);
  }

  Future<void> goHome(WidgetTester tester, {bool wide = false}) async {
    await tester.tap(find.byKey(Key(wide ? 'rail-home' : 'tab-home')));
    await settle(tester);
  }

  Finder tile(String id) => find.byKey(Key('home-tile-$id'));

  /// Waits, in real time, for the readers' file to be read and the Home to
  /// answer it: [present] says when it has.
  Future<void> readingAnswered(
    WidgetTester tester, {
    required bool present,
    String? text,
  }) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      final here = tile('continueReading').evaluate().isNotEmpty;
      if (here == present &&
          (text == null || find.text(text).evaluate().isNotEmpty)) {
        break;
      }
    }
    await settle(tester);
  }

  testWidgets('phone: Home is in the bar, the default tiles in a column', (
    tester,
  ) async {
    await open(tester, _phone);
    await goHome(tester);

    expect(find.byType(HomeScreen), findsOne);
    final ids = ['actions', 'journalToday', 'tasksDue', 'recent', 'pinned'];
    for (final id in ids) {
      expect(tile(id), findsOne, reason: id);
    }
    final tops = [for (final id in ids) tester.getTopLeft(tile(id)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(
      tester.getTopLeft(tile('actions')).dx,
      tester.getTopLeft(tile('recent')).dx,
      reason: 'one column',
    );
  });

  testWidgets('Continue reading is not drawn while nothing was read (#1473)', (
    tester,
  ) async {
    await open(tester, _phone);
    await goHome(tester);
    expect(tile('recent'), findsOne);
    // No empty card, and no text of one.
    expect(tile('continueReading'), findsNothing);
    expect(find.text(AppStrings.homeTileContinueReading), findsNothing);
    expect(find.text(AppStrings.homeReadingEmpty), findsNothing);
  });

  testWidgets('Continue reading comes once a book is begun, and goes when it '
      'is finished (#1473)', (tester) async {
    // A library on disk: the readers' positions are a file of it.
    final parent = Directory.systemTemp.createTempSync('niman_home_read_');
    addTearDown(() => parent.deleteSync(recursive: true));
    await open(tester, _phone, parent: parent.path);
    await goHome(tester);
    final root = controller.root!;
    await tester.runAsync(() async {
      Directory(root).createSync(recursive: true);
      File(p.join(root, 'Dune.pdf')).writeAsBytesSync([0]);
      await ReadingPositions(root)
          .write('Dune.pdf', const PdfLocation(page: 3), progress: 0.3);
      ReadingProgress.written.value++;
    });
    await readingAnswered(tester, present: true, text: 'Dune');
    expect(tile('continueReading'), findsOne);
    expect(find.text('Dune'), findsOne);
    expect(find.text('30%'), findsOne);

    await tester.runAsync(() async {
      await ReadingPositions(root)
          .write('Dune.pdf', const PdfLocation(page: 9), progress: 1);
      ReadingProgress.written.value++;
    });
    await readingAnswered(tester, present: false);
    expect(tile('continueReading'), findsNothing);
  });

  testWidgets('a sync that brings only the Home file shows it (#680)', (
    tester,
  ) async {
    final sync = FakeSyncService();
    controller.syncService = sync;
    await open(tester, _phone);
    await goHome(tester);
    expect(tile('recent'), findsOne);

    controller.libraryHome = HomeLayout.defaults.hide('recent');
    sync.emitChanges({HomeFile.filePath});
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);

    expect(tile('recent'), findsNothing);
  });

  testWidgets('desktop: Home is in the rail, the tiles on the grid', (
    tester,
  ) async {
    await open(tester, _desktop);
    await goHome(tester, wide: true);

    final actions = tester.getRect(tile('actions'));
    final journal = tester.getRect(tile('journalToday'));
    final tasks = tester.getRect(tile('tasksDue'));
    expect(journal.left, greaterThan(actions.right), reason: 'side by side');
    expect(journal.top, actions.top);
    expect(tasks.top, greaterThan(actions.bottom), reason: 'tasks below');
    expect(tasks.left, actions.left);
    expect(journal.height, greaterThan(actions.height * 2));
  });

  testWidgets('the library Home replaces the defaults, the device one wins', (
    tester,
  ) async {
    controller.libraryHome = const HomeLayout([
      HomeTile(
        id: 'tags',
        kind: HomeTileKind.topTags,
        cell: (x: 0, y: 0, w: 1, h: 1),
        at: 0,
      ),
      HomeTile(
        id: 'recent',
        kind: HomeTileKind.recent,
        cell: (x: 1, y: 0, w: 1, h: 2),
        at: 1,
        hidden: true,
      ),
    ]);
    await open(tester, _phone);
    await goHome(tester);
    expect(tile('tags'), findsOne);
    expect(tile('recent'), findsNothing, reason: 'hidden');
    expect(tile('actions'), findsNothing, reason: 'not the defaults');
  });

  testWidgets('recently modified lists notes newest first and opens one', (
    tester,
  ) async {
    await open(tester, _phone);
    await controller.createNote(parentPath: '', name: 'Older');
    await controller.createNote(parentPath: '', name: 'Newer');
    await goHome(tester);

    final newer = find.byKey(const Key('home-note-Newer.md'));
    final older = find.byKey(const Key('home-note-Older.md'));
    expect(tester.getTopLeft(newer).dy, lessThan(tester.getTopLeft(older).dy));

    await tester.ensureVisible(newer);
    await tester.pump();
    await tester.tap(newer);
    await settle(tester);
    expect(find.byType(NoteView), findsOne, reason: 'the note is up');
  });

  testWidgets('a note made while the Home was away is there on return', (
    tester,
  ) async {
    await open(tester, _phone);
    await goHome(tester);
    expect(find.byKey(const Key('home-note-Later.md')), findsNothing);

    await tester.tap(find.byKey(const Key('tab-files')));
    await settle(tester);
    await controller.createNote(parentPath: '', name: 'Later');
    await settle(tester);
    await goHome(tester);

    expect(find.byKey(const Key('home-note-Later.md')), findsOne);
  });

  testWidgets('tasks due lists the open tasks; a tap shows the todo list', (
    tester,
  ) async {
    await open(tester, _phone);
    await goHome(tester);

    expect(find.text('Send the quote'), findsOne);
    expect(find.text('Renew the domain'), findsOne);
    expect(
      tester.getTopLeft(find.text('Send the quote')).dy,
      lessThan(tester.getTopLeft(find.text('Renew the domain')).dy),
      reason: 'due first',
    );

    await tester.tap(find.text('Renew the domain'));
    await settle(tester);
    expect(find.byType(TodoTab), findsOne);
  });

  testWidgets('checking a task off on the Home checks it in the list', (
    tester,
  ) async {
    await open(tester, _phone);
    await goHome(tester);
    final row = find.ancestor(
      of: find.text('Renew the domain'),
      matching: find.byType(InkWell),
    );
    await tester.tap(
      find.descendant(of: row.first, matching: find.byType(Checkbox)),
    );
    await settle(tester);
    expect(todo.todoLines, isNot(contains('Renew the domain')));
    expect(find.text('Renew the domain'), findsNothing);
    expect(
      tester.element(find.byType(HomeScreen)).mounted,
      isTrue,
      reason: 'still on the Home',
    );
  });

  testWidgets("the journal tile writes today's entry", (tester) async {
    await open(tester, _phone);
    await goHome(tester);

    await tester.tap(find.byKey(const Key('home-journal-write')));
    await settle(tester);
    final journal = await controller.journal;
    final entry = journal.entryPath(journal.today(DateTime.now()));
    expect(await controller.find(entry), isNotNull);
  });

  testWidgets('a journal entry filed under other capitals is shown (#1246)', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('niman_home_journal_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    await open(tester, _phone, parent: dir.path);
    await goHome(tester);
    expect(find.byKey(const Key('home-journal-write')), findsOne);

    // The library holds `journal/`, the settings spell `Journal/`: the
    // entry is filed where the write put it, and the tile must find it
    // there (#1246).
    final journal = await controller.journal;
    final configured = journal.entryPath(journal.today(DateTime.now()));
    final entry = configured.replaceFirst('Journal/', 'journal/');
    final folder = p.dirname(entry);
    final _ = await controller.ensureFolder(folder);
    await controller.createNote(
      parentPath: folder,
      name: p.basenameWithoutExtension(entry),
      content: '# Today\n\nSome words.',
    );
    // The fake keeps its rows in memory; the tile's preview reads the file,
    // so the entry is written where the library would hold it.
    final file = File(p.join(controller.root!, entry));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('# Today\n\nSome words.');

    await settle(tester);
    // The preview is read on an isolate, which the fake clock does not run.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.byKey(const Key('home-journal-open')), findsOne);
    expect(find.text('Some words.'), findsOne);
    expect(find.byKey(const Key('home-journal-write')), findsNothing);
  });

  testWidgets('the add task button asks for the task', (tester) async {
    await open(tester, _phone);
    await goHome(tester);

    await tester.tap(find.byKey(const Key('home-action-task')));
    await settle(tester);
    expect(find.byKey(const Key('todo-dialog-save')), findsOne);
  });

  testWidgets('an action of a kind this build does not know is not shown', (
    tester,
  ) async {
    controller.libraryHome = HomeLayout([
      HomeTile(
        id: 'a',
        kind: HomeTileKind.actions,
        cell: const (x: 0, y: 0, w: 2, h: 1),
        at: 0,
        actions: [
          HomeAction.fromJson({'id': 'x', 'label': 'Deck', 'do': 'study'})!,
          const HomeAction(
            id: 'j',
            label: 'Journal',
            kind: HomeActionKind.journal,
          ),
        ],
      ),
    ]);
    await open(tester, _phone);
    await goHome(tester);
    expect(find.byKey(const Key('home-action-x')), findsNothing);
    expect(find.byKey(const Key('home-action-j')), findsOne);
  });

  group('Activity (#1577)', () {
    Finder number(String name, String text) => find.descendant(
      of: find.byKey(Key('home-activity-$name')),
      matching: find.text(text),
    );

    testWidgets('the week in numbers, counted again when the Home is come '
        'back to, and a tap opens Statistics', (tester) async {
      final home = await FullHome.open(
        tester,
        size: _phone,
        layout: HomeLayout([FullHome.tile(HomeTileKind.activity)]),
        entry: true,
      );
      expect(number('tasks', '9'), findsOne);
      expect(number('reading', '3 h 10 min'), findsOne);
      expect(number('journal', '1'), findsOne);
      expect(find.text('Activity · This week'), findsOne);
      // The goals under them, in the two rows it has (#1578).
      expect(find.byKey(const Key('goal-books')), findsOne);
      expect(find.byKey(const Key('goal-reading')), findsOne);

      // Read somewhere else: no note of the library moved.
      final now = DateTime.now();
      (home.session.activity! as FakeLibraryActivity).recorded = {
        DateTime(now.year, now.month, now.day): const ActivityTotals({
          ActivityNumber.read: 200,
        }),
      };
      await tester.tap(find.byKey(const Key('tab-files')));
      await settle(tester);
      await goHome(tester);
      for (
        var i = 0;
        i < 400 && number('reading', '3 h 20 min').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(number('reading', '3 h 20 min'), findsOne);

      await tester.tap(find.byKey(const Key('home-activity')));
      await settle(tester);
      expect(find.byKey(const Key('statistics-page')), findsOne);
    });

    testWidgets('is not drawn with Statistics off', (tester) async {
      final home = await FullHome.open(
        tester,
        size: _phone,
        layout: HomeLayout([FullHome.tile(HomeTileKind.activity)]),
      );
      await home.session.librarySettings.setFeatures(
        const Features().withSwitch(LibraryFeature.statistics, on: false),
      );
      await settle(tester);
      expect(tile('activity'), findsNothing);
    });
  });
}
