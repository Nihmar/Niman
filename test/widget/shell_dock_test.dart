// Issue #175: the right dock in the shell. It shows where the window has
// room, opens and shuts from the note's row and Ctrl+Shift+B, keeps its
// state with the workspace, follows the focused pane, and on a phone the
// same panes come from the note's ⋮ as sheets.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/flashcards/deck.dart';
import 'package:niman/src/flashcards/review_state.dart';
import 'package:niman/src/flashcards/session_deck.dart';
import 'package:niman/src/flashcards/study_session.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/links/mentions.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/dock/dock_pane_rail.dart';
import 'package:niman/src/ui/dock/history_dock_pane.dart';
import 'package:niman/src/ui/dock/outline_dock_pane.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/history/note_version_screen.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/journal/journal_day_page.dart';
import 'package:niman/src/ui/kinds/flashcards/deck_review_source.dart';
import 'package:niman/src/ui/kinds/flashcards/review_run.dart';
import 'package:niman/src/ui/kinds/flashcards/review_tab.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:niman/src/workspace/workspace.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_link_source.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

/// A review source that holds nothing: the study is only to be on screen.
final class _NoReviews implements DeckReviewSource {
  @override
  Future<Map<String, ReviewState>> read(String root, String path) async =>
      const {};

  @override
  Future<Map<String, Map<String, ReviewState>>> readMany(
    String root,
    Iterable<String> paths,
  ) async => {for (final path in paths) path: const {}};

  @override
  Future<void> reset(String root, String path) async {}

  @override
  Future<void> write(
    String root,
    String path,
    String key,
    ReviewState? state,
  ) async {}

  @override
  Stream<String> get changes => const Stream.empty();
}

const String _deck = '''
---
type: flashcard
---

| Verb | Past |
|---|---|
| begin | began |
''';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late UnsavedTracker unsaved;

  setUp(() {
    unsaved = UnsavedTracker();
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          unsavedTrackerProvider.overrideWithValue(unsaved),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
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
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
  }

  final dock = find.byKey(const Key('right-dock'));

  testWidgets('open by default where there is room; the note row and '
      'Ctrl+Shift+B shut and open it, and it stays so', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    expect(dock, findsOne);
    await tester.tap(find.byKey(const Key('dock-toggle')));
    await settle(tester);
    expect(dock, findsNothing);
    expect(controller.workspace.dockOpen, isFalse);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(dock, findsOne);

    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);
    expect(controller.workspace.dockPane, DockPane.history);
    await tester.tap(find.byKey(const Key('dock-close')));
    await settle(tester);
    expect(dock, findsNothing);
  });

  testWidgets('a version in the dock opens beside the note as a compare tab, '
      'and a restore closes it (#712)', (tester) async {
    controller.seedVersion(
      'alpha.md',
      number: 1,
      savedAt: DateTime(2026, 10, 3, 14, 2),
      text: 'the old alpha',
    );
    await pumpAt(tester, const Size(1400, 900));
    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('dock-history-1')));
    await settle(tester);

    final tab = find.byKey(const Key('compare-tab'));
    expect(tab, findsOne);
    expect(
      find.descendant(of: tab, matching: find.textContaining('alpha.md — ')),
      findsOne,
    );
    expect(find.byType(NoteVersionScreen), findsOne);
    expect(dock, findsOne, reason: 'the dock stays beside it');
    // A note tab shows the note again; the chip brings the version back.
    await tester.tap(find.byKey(const Key('note-tab-0')));
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsNothing);
    await tester.tap(tab);
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsOne);

    await tester.tap(find.byKey(const Key('history-restore')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('history-restore-confirm')));
    await settle(tester);
    expect(controller.restores, [('alpha.md', 1)]);
    expect(tab, findsNothing);
    expect(find.byKey(const Key('history-restored-snack')), findsOne);
    // The open editor is told, so it shows the restored text even where it
    // holds edits (#1361).
    expect(unsaved.takeRestored(p.join(controller.root!, 'alpha.md')), isTrue);
  });

  /// Opens version 1 of `alpha.md` as the compare tab, from the dock.
  Future<void> openCompare(WidgetTester tester) async {
    controller.seedVersion(
      'alpha.md',
      number: 1,
      savedAt: DateTime(2026, 10, 3, 14, 2),
      text: 'the old alpha',
    );
    await pumpAt(tester, const Size(1400, 900));
    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('dock-history-1')));
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsOne);
  }

  testWidgets('Home from the rail takes the pane from the compare tab, which '
      'keeps its chip (#906)', (tester) async {
    await openCompare(tester);
    await tester.tap(find.byKey(const Key('rail-home')));
    await settle(tester);
    expect(find.byKey(const Key('content-tab-home')), findsOne);
    expect(find.byType(NoteVersionScreen), findsNothing);
    expect(find.byKey(const Key('compare-tab')), findsOne);
  });

  testWidgets('Todo from the rail takes the pane from the compare tab (#906)', (
    tester,
  ) async {
    await openCompare(tester);
    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);
    expect(find.byKey(const Key('content-tab-todo')), findsOne);
    expect(find.byType(NoteVersionScreen), findsNothing);
  });

  // The dock belongs to the notes: a place over the window's one pane takes
  // its room, and gives it back as it was.
  group('under a place that covers the pane', () {
    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
    }

    testWidgets('the dock gives up its room, and comes back as it was with '
        'the notes', (tester) async {
      await pumpAt(tester, const Size(1400, 900));
      await tester.tap(find.byKey(const Key('dock-pane-history')));
      await settle(tester);
      final withDock = tester.getRect(find.byKey(const Key('panes-island')));

      for (final place in ['home', 'todo', 'journal']) {
        await tester.tap(find.byKey(Key('rail-$place')));
        await settle(tester);
        expect(dock, findsNothing, reason: place);
        expect(
          tester.getRect(find.byKey(const Key('panes-island'))).right,
          greaterThan(withDock.right),
          reason: '$place: the page takes the room the dock had',
        );
        expect(controller.workspace.dockOpen, isTrue, reason: 'kept');
      }

      await tester.tap(find.byKey(const Key('rail-files')));
      await settle(tester);
      expect(dock, findsOne);
      expect(controller.workspace.dockPane, DockPane.history);
      expect(tester.getRect(find.byKey(const Key('panes-island'))), withDock);
    });

    testWidgets('a split keeps its dock under a place', (tester) async {
      await pumpAt(tester, const Size(2400, 900));
      await tester.tapAt(
        tester.getCenter(noteRow('beta.md')),
        buttons: kSecondaryButton,
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-open-beside')));
      await settle(tester);
      expect(find.byKey(const Key('pane-divider')), findsOne);

      await tester.tap(find.byKey(const Key('rail-home')));
      await settle(tester);
      expect(dock, findsOne);
    });

    testWidgets(
      'the calendar asked for from under a page is the Journal place, '
      'not a dock pane nobody sees',
      (tester) async {
        await pumpAt(tester, const Size(1400, 900));
        await tester.tap(find.byKey(const Key('rail-home')));
        await settle(tester);
        await press(tester, LogicalKeyboardKey.keyP);
        await tester.enterText(
          find.byKey(const Key('palette-field')),
          AppStrings.journalShowCalendar,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await settle(tester);

        expect(find.byType(JournalDayPage), findsOne);
        expect(
          tester.widget<ShellRail>(find.byType(ShellRail)).current,
          ShellTab.journal,
        );
        expect(controller.workspace.dockPane, isNot(DockPane.journal));
      },
    );

    testWidgets('a command for the dock brings the notes back to it', (
      tester,
    ) async {
      await pumpAt(tester, const Size(1400, 900));
      await tester.tap(find.byKey(const Key('rail-home')));
      await settle(tester);
      expect(dock, findsNothing);

      // Open, it stays so: the command shows it, not flips it shut.
      await press(tester, LogicalKeyboardKey.keyB);
      expect(find.byKey(const Key('rail-files')), findsOne);
      expect(dock, findsOne);
      expect(controller.workspace.dockOpen, isTrue);
      expect(find.byType(HomeScreen), findsNothing);
      expect(
        tester.widget<ShellRail>(find.byType(ShellRail)).current,
        ShellTab.files,
      );

      // Shut, the same command from under a place opens it.
      await press(tester, LogicalKeyboardKey.keyB);
      expect(dock, findsNothing);
      await tester.tap(find.byKey(const Key('rail-home')));
      await settle(tester);
      await press(tester, LogicalKeyboardKey.keyB);
      expect(dock, findsOne);
      expect(controller.workspace.dockOpen, isTrue);
    });
  });

  testWidgets('another note from the tree takes the pane from the compare '
      'tab (#906)', (tester) async {
    await openCompare(tester);
    await tester.tap(noteRow('beta.md'));
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsNothing);
    expect(controller.workspace.activePath, 'beta.md');
    expect(find.byKey(const Key('compare-tab')), findsOne);
  });

  testWidgets('a tab clicked in the other pane leaves the compare page where '
      'it is (#975)', (tester) async {
    controller.seedVersion(
      'alpha.md',
      number: 1,
      savedAt: DateTime(2026, 10, 3, 14, 2),
      text: 'the old alpha',
    );
    await pumpAt(tester, const Size(2400, 900));
    // beta beside alpha, then the focus back in alpha's pane.
    await tester.tapAt(
      tester.getCenter(noteRow('beta.md')),
      buttons: kSecondaryButton,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-open-beside')));
    await settle(tester);
    final divider = tester.getRect(find.byKey(const Key('pane-divider')));
    await tester.tapAt(Offset(divider.left - 80, 400));
    await settle(tester);
    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('dock-history-1')));
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsOne);

    // A note tab of the pane beside: the version stays open next to it.
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('pane-tabs-1')),
        matching: find.byKey(const Key('note-tab-0')),
      ),
    );
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsOne);

    // One of its own pane's takes the page back.
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('pane-tabs-0')),
        matching: find.byKey(const Key('note-tab-0')),
      ),
    );
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsNothing);
  });

  testWidgets('the compare chip shows its page over a study in the same pane '
      '(#976)', (tester) async {
    await openCompare(tester);
    // A study in the compare tab's pane, as a window too narrow for a pane
    // of its own opens it: it covers the page, which keeps its chip.
    ProviderScope.containerOf(tester.element(find.byType(NimanApp)))
        .read(reviewTabProvider)
        .open(
          ReviewRun(
            session: StudySession.start(
              decks: [
                SessionDeck(path: 'Verbs.md', cards: Deck.read(_deck).cards),
              ],
              today: DateTime(2026, 10, 14),
              newPerDay: 20,
            ),
            title: 'Verbs',
            root: 'library',
            reviews: _NoReviews(),
          ),
          pane: 0,
        );
    await settle(tester);
    expect(find.byKey(const Key('review-question')), findsOne);
    expect(find.byType(NoteVersionScreen), findsNothing);

    await tester.tap(find.byKey(const Key('compare-tab')));
    await settle(tester);
    expect(find.byType(NoteVersionScreen), findsOne);
    expect(find.byKey(const Key('review-question')), findsNothing);
    expect(
      find.byKey(const Key('review-tab')),
      findsOne,
      reason: 'the study goes on, behind its chip',
    );
  });

  testWidgets('the title bar menu runs a command, its key beside it (#712)', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    expect(dock, findsOne);
    await tester.tap(find.byKey(const Key('app-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('app-menu-group-view')));
    await settle(tester);
    final item = find.byKey(const Key('app-menu-toggleDock'));
    expect(
      find.descendant(of: item, matching: find.textContaining('B')),
      findsWidgets,
      reason: 'Ctrl+Shift+B shown',
    );
    await tester.tap(item);
    await settle(tester);
    expect(dock, findsNothing);
  });

  // The way to the panel stays on a narrow window: it opens over the note
  // there (shell_dock_overlay_test).
  testWidgets('a narrow window has no docked panel, but keeps the button', (
    tester,
  ) async {
    await pumpAt(tester, const Size(900, 900));
    expect(dock, findsNothing);
    expect(find.byKey(const Key('dock-toggle')), findsOne);
  });

  testWidgets('it follows the focused pane’s note', (tester) async {
    await pumpAt(tester, const Size(1500, 900));
    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);
    String? shown() =>
        tester.widget<HistoryDockPane>(find.byType(HistoryDockPane)).path;
    expect(shown(), 'alpha.md');
    // The other note, opened beside: the dock follows the focus there.
    await tester.tapAt(
      tester.getCenter(noteRow('beta.md')),
      buttons: kSecondaryButton,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-open-beside')));
    await settle(tester);
    expect(shown(), 'beta.md');
    // A click back in the first pane, and it follows back.
    final divider = tester.getRect(find.byKey(const Key('pane-divider')));
    await tester.tapAt(Offset(divider.left - 80, 400));
    await settle(tester);
    expect(shown(), 'alpha.md');
  });

  // #297: the dock's edge is a splitter, like the tree's.
  testWidgets('dragging the dock divider resizes the dock and persists', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    expect(tester.getRect(dock).width, defaultDockWidth);

    await tester.drag(
      find.byKey(const Key('dock-divider')),
      const Offset(-80, 0),
    );
    await settle(tester);

    expect(tester.getRect(dock).width, defaultDockWidth + 80);
    expect(await controller.dockWidth, defaultDockWidth + 80);
  });

  testWidgets('the dock stops growing where the panes would get too narrow', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1100, 900));
    await tester.drag(
      find.byKey(const Key('dock-divider')),
      const Offset(-400, 0),
    );
    await settle(tester);

    final panes = tester.getRect(find.byKey(const ValueKey('wide-panes')));
    expect(panes.width, RightDock.minPanesWidth);
    expect(tester.getRect(dock).width, lessThan(maxDockWidth));
  }, variant: desktopDensity);

  testWidgets('a saved dock width comes back', (tester) async {
    await controller.setDockWidth(420);
    await pumpAt(tester, const Size(1400, 900));
    expect(tester.getRect(dock).width, 420);
  });

  // #1450: the pane tabs sit in a rail on the dock's right edge, every one
  // in view at the dock's narrowest, and nothing to scroll.
  testWidgets('the panes are a rail on the dock’s right edge, all in view', (
    tester,
  ) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));

    final rail = tester.getRect(find.byKey(const Key('dock-pane-rail')));
    final box = tester.getRect(dock);
    expect(rail.right, closeTo(box.right, 0.5), reason: 'on the right edge');
    expect(rail.width, DockPaneRail.width);
    final panes = [
      for (final pane in DockPane.values)
        if (pane != DockPane.journal) pane,
    ];
    var lastTop = -1.0;
    for (final pane in panes) {
      final tab = tester.getRect(find.byKey(Key('dock-pane-${pane.name}')));
      expect(tab.left, greaterThanOrEqualTo(rail.left), reason: pane.name);
      expect(tab.right, lessThanOrEqualTo(rail.right), reason: pane.name);
      expect(tab.top, greaterThan(lastTop), reason: 'one under the other');
      lastTop = tab.top;
    }
    expect(
      find.descendant(
        of: find.byKey(const Key('dock-pane-rail')),
        matching: find.byType(Scrollable),
      ),
      findsOne,
      reason: 'only the vertical guard for a window too short to hold them',
    );
    // The pane keeps what the rail leaves of the narrowest dock.
    expect(
      tester.getRect(find.byType(OutlineDockPane)).width,
      closeTo(minDockWidth - DockPaneRail.width - 1, 1),
    );
  }, variant: desktopDensity);

  // The rail takes 40 px of the dock: every pane has to lay out in what is
  // left of the narrowest dock, without an overflow (which a test run
  // reports as an error).
  testWidgets('every pane lays out in the narrowest dock beside the rail', (
    tester,
  ) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));

    for (final pane in DockPane.values) {
      final tab = find.byKey(Key('dock-pane-${pane.name}'));
      if (tab.evaluate().isEmpty) continue;
      await tester.tap(tab);
      await settle(tester);
      expect(controller.workspace.dockPane, pane);
      expect(tester.takeException(), isNull, reason: pane.name);
    }
  }, variant: desktopDensity);

  testWidgets('the rail shows the pane showing as selected, the header '
      'names it, and a tab shows another', (tester) async {
    await pumpAt(tester, const Size(1400, 900));
    IconButton tab(String name) =>
        tester.widget<IconButton>(find.byKey(Key('dock-pane-$name')));

    expect(tab('outline').isSelected, isTrue);
    expect(tab('history').isSelected, isFalse);
    expect(
      find.descendant(of: dock, matching: find.text('Outline')),
      findsWidgets,
    );

    await tester.tap(find.byKey(const Key('dock-pane-history')));
    await settle(tester);

    expect(controller.workspace.dockPane, DockPane.history);
    expect(tab('history').isSelected, isTrue);
    expect(tab('outline').isSelected, isFalse);
    expect(tab('history').tooltip, 'History');
  });

  testWidgets('every rail tab carries its pane’s name as a tooltip', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    for (final pane in DockPane.values) {
      final finder = find.byKey(Key('dock-pane-${pane.name}'));
      if (finder.evaluate().isEmpty) continue;
      expect(
        tester.widget<IconButton>(finder).tooltip,
        dockPaneLabel(pane),
        reason: pane.name,
      );
    }
  });

  testWidgets('on a phone the note’s ⋮ offers the same panes as sheets', (
    tester,
  ) async {
    await pumpAt(tester, const Size(400, 800));
    expect(dock, findsNothing);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-tags')));
    await settle(tester);
    expect(find.byType(BottomSheet), findsOne);
    await tester.tapAt(const Offset(200, 50));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-outline')));
    await settle(tester);
    expect(find.byType(BottomSheet), findsOne);
  });

  // #842: the notes that link to the open one, in the dock on a wide window
  // and as a sheet from the ⋮ on a phone.
  FakeLinkSource linksToAlpha() {
    final links = FakeLinkSource(notes: ['alpha.md', 'beta.md']);
    links.referrers['alpha.md'] = ['beta.md'];
    links.mentions['beta.md -> alpha.md'] = const Mention(
      context: 'Beta leans on [[alpha]] here',
      embed: false,
    );
    return links;
  }

  testWidgets('the dock has a pane of the notes that link to the open note', (
    tester,
  ) async {
    controller.linkSourceOverride = linksToAlpha();
    await pumpAt(tester, const Size(1400, 900));
    await tester.tap(find.byKey(const Key('dock-pane-links')));
    await settle(tester);

    expect(controller.workspace.dockPane, DockPane.links);
    expect(
      find.descendant(of: dock, matching: find.text('Links to this note')),
      findsOne,
      reason: "the pane's name beside its buttons",
    );
    expect(find.text('Beta leans on [[alpha]] here'), findsOne);

    await tester.tap(find.byKey(const Key('links-to-note-row-beta.md')));
    await settle(tester);
    expect(controller.workspace.activePath, 'beta.md');
  });

  testWidgets('on a phone the note’s ⋮ offers them as a sheet', (tester) async {
    controller.linkSourceOverride = linksToAlpha();
    await pumpAt(tester, const Size(400, 800));
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-links')));
    await settle(tester);

    expect(find.byType(BottomSheet), findsOne);
    expect(find.text('Beta leans on [[alpha]] here'), findsOne);

    await tester.tap(find.byKey(const Key('links-to-note-row-beta.md')));
    await settle(tester);
    expect(find.byType(BottomSheet), findsNothing, reason: 'the sheet closes');
    expect(controller.workspace.activePath, 'beta.md');
  });
}
