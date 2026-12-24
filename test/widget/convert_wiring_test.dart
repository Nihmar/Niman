// Where Convert is found (#1548), in the shell: the note's menu, a row's menu,
// the marked rows' menu, the selection's bar, the palette and Settings — each
// opens the one dialog with what it was asked about; a dismissed dialog leaves
// the selection as it was.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

const _desktop = Size(1400, 900);
const _phone = Size(390, 844);

/// Marking rows is a desktop's: the shell offers it on Linux and Windows.
final _linux = TargetPlatformVariant.only(TargetPlatform.linux);

void main() {
  late FakeLibrarySession session;
  late FakeFilePicker filePicker;

  setUp(() {
    session = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Finder key(String name) => find.byKey(Key(name));

  Future<void> openShell(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          // The machine's own search for a print engine is real I/O.
          pdfEngineProvider.overrideWith((ref) => null),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: size.width > 1000),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await session.createFolder(parentPath: '', name: 'Box');
    for (final name in ['alpha', 'bravo']) {
      await session.createNote(parentPath: '', name: name);
    }
    await session.seedFile('Dune.epub');
    await session.seedFile('Page.html');
    await settle(tester);
  }

  /// The dialog's first line: what it was opened for.
  String what(WidgetTester tester) =>
      tester.widget<Text>(key('convert-what')).data!;

  /// Gives what the dialog reads on an isolate — a count, a book, a page —
  /// the real time it needs, polled until it answers: a fake clock does not
  /// wait for an isolate, and a read left running leaves its timer behind.
  Future<void> read(WidgetTester tester) async {
    final stopwatch = Stopwatch()..start();
    while (key('convert-reading').evaluate().isNotEmpty) {
      if (stopwatch.elapsed > const Duration(seconds: 60)) {
        fail('the dialog never finished reading');
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  Future<void> dismiss(WidgetTester tester) async {
    await read(tester);
    await tester.tap(key('convert-cancel'));
    await settle(tester);
    expect(key('convert-what'), findsNothing);
  }

  Future<void> rightClick(WidgetTester tester, String row) async {
    await tester.tap(noteRow(row), buttons: kSecondaryButton);
    await settle(tester);
  }

  group('on a desktop', () {
    testWidgets("the note's menu converts the note", (tester) async {
      await openShell(tester, _desktop);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      await tester.tap(key('note-menu'));
      await settle(tester);
      await tester.tap(key('note-menu-convert'));
      await settle(tester);
      expect(what(tester), 'alpha');
      expect(key('convert-format-note-markdown'), findsOneWidget);
      await dismiss(tester);
    });

    testWidgets("the open note's tab menu converts the note", (tester) async {
      await openShell(tester, _desktop);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      await tester.tap(key('note-tab-0'), buttons: kSecondaryButton);
      await settle(tester);
      expect(key('tab-menu-note-export'), findsNothing);
      await tester.tap(key('tab-menu-note-convert'));
      await settle(tester);
      expect(what(tester), 'alpha');
      await dismiss(tester);
    });

    for (final (row, shown) in [
      ('alpha.md', 'alpha'),
      ('Box', 'Box'),
      ('Dune.epub', 'Dune.epub'),
      ('Page.html', 'Page.html'),
    ]) {
      testWidgets('the row menu of $row converts it', (tester) async {
        await openShell(tester, _desktop);
        await rightClick(tester, row);
        await tester.tap(key('menu-convert'));
        await settle(tester);
        expect(what(tester), startsWith(shown));
        await dismiss(tester);
      });
    }

    testWidgets('the marked rows are one dialog', (tester) async {
      await openShell(tester, _desktop);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(noteRow('bravo.md'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await settle(tester);
      await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
      await settle(tester);
      await tester.tap(key('marked-menu-convert'));
      await settle(tester);
      expect(what(tester), AppStrings.convertKindNotes(2));
      await dismiss(tester);
    }, variant: _linux);

    testWidgets('the palette finds Convert by its name and by the old '
        'ones, and runs it', (tester) async {
      await openShell(tester, _desktop);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      for (final query in ['convert', 'export', 'markdown', 'pdf']) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await settle(tester);
        await tester.enterText(key('palette-field'), query);
        await settle(tester);
        expect(
          find.textContaining(AppStrings.convertLibraryCommand),
          findsOneWidget,
          reason: query,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
      await tester.enterText(key('palette-field'), 'convert library');
      await settle(tester);
      await tester.tap(find.textContaining(AppStrings.convertLibraryCommand));
      await settle(tester);
      // The whole library: its folder is the library's own.
      expect(key('convert-what'), findsOneWidget);
      await dismiss(tester);
    }, variant: _linux);

    testWidgets('Settings → Import, convert, export converts the note on '
        'screen', (tester) async {
      await openShell(tester, _desktop);
      await tester.tap(noteRow('bravo.md'));
      await settle(tester);
      await tester.tap(key('rail-settings'));
      await settle(tester);
      final area = key('settings-area-transfer');
      // The last of the list, which builds only the rows near the window.
      await tester.scrollUntilVisible(
        area,
        200,
        scrollable: find.descendant(
          of: key('settings-areas'),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(area);
      await settle(tester);
      await tester.tap(key('export-note-setting'));
      await settle(tester);
      expect(what(tester), 'bravo');
      await dismiss(tester);
    });
  });

  group('on a phone', () {
    testWidgets("a search hit's menu converts the note", (tester) async {
      await session.showEveryPlace();
      await openShell(tester, _phone);
      session.searchHits = const [
        SearchHit(noteId: 0, path: 'alpha.md', title: 'alpha', snippet: 'a'),
      ];
      await openPlace(tester, 'search');
      await tester.enterText(key('search-query'), 'al');
      await settle(tester);
      await tester.longPress(key('search-hit-alpha.md'));
      await settle(tester);
      expect(key('search-hit-action-export'), findsNothing);
      await tester.tap(key('search-hit-action-convert'));
      await settle(tester);
      expect(what(tester), 'alpha');
      await dismiss(tester);
    });

    testWidgets("a row's menu converts it, in a sheet", (tester) async {
      await openShell(tester, _phone);
      await tester.longPress(noteRow('Dune.epub'));
      await settle(tester);
      await tester.tap(key('menu-convert'));
      await settle(tester);
      expect(key('convert-sheet'), findsOneWidget);
      expect(what(tester), startsWith('Dune.epub'));
      await dismiss(tester);
    });

    testWidgets('a selection of notes, a folder, a book and a page is one '
        'dialog with a format for each kind', (tester) async {
      await openShell(tester, _phone);
      await tester.longPress(noteRow('alpha.md'));
      await settle(tester);
      await tester.tap(key('menu-select'));
      await settle(tester);
      for (final row in ['bravo.md', 'Dune.epub', 'Page.html']) {
        await tester.tap(noteRow(row));
        await settle(tester);
      }
      await tester.tap(key('selection-bar-convert'));
      await settle(tester);
      await read(tester);
      final text = what(tester);
      expect(text, contains(AppStrings.convertKindNotes(2)));
      expect(text, contains(AppStrings.convertKindBooks(1)));
      expect(text, contains(AppStrings.convertKindPages(1)));
      expect(key('convert-format-note-markdown'), findsOneWidget);
      expect(key('convert-format-book-note'), findsOneWidget);
      expect(key('convert-format-page-note'), findsOneWidget);
      await dismiss(tester);
    });

    testWidgets('a marked selection is read in one batch, not row by row', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await tester.longPress(noteRow('alpha.md'));
      await settle(tester);
      await tester.tap(key('menu-select'));
      await settle(tester);
      await tester.tap(noteRow('bravo.md'));
      await settle(tester);
      final finds = session.findCalls;
      final batches = session.byPathsAsked.length;
      await tester.tap(key('selection-bar-convert'));
      await settle(tester);
      expect(what(tester), AppStrings.convertKindNotes(2));
      expect(session.findCalls, finds, reason: 'no per-row lookup');
      expect(session.byPathsAsked.length, greaterThan(batches));
      await dismiss(tester);
    });

    testWidgets('the selection ends only when the run does start: a dialog '
        'turned back from keeps it', (tester) async {
      await openShell(tester, _phone);
      await tester.longPress(noteRow('alpha.md'));
      await settle(tester);
      await tester.tap(key('menu-select'));
      await settle(tester);
      await tester.tap(noteRow('bravo.md'));
      await settle(tester);
      await tester.tap(key('selection-bar-convert'));
      await settle(tester);
      expect(what(tester), AppStrings.convertKindNotes(2));
      await dismiss(tester);
      // Still selecting: the bar, and the two rows.
      expect(key('selection-bar-convert'), findsOneWidget);
      await tester.tap(key('selection-bar-convert'));
      await settle(tester);
      expect(what(tester), AppStrings.convertKindNotes(2));
      await dismiss(tester);
    });
  });
}
