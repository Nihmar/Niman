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
import 'package:niman/src/ui/dock/history_dock_pane.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/history/note_version_screen.dart';
import 'package:niman/src/ui/kinds/flashcards/deck_review_source.dart';
import 'package:niman/src/ui/kinds/flashcards/review_run.dart';
import 'package:niman/src/ui/kinds/flashcards/review_tab.dart';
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

  // #1000: at the dock's narrowest the strip cuts its first tabs — the
  // outline above all, the pane it opens on — off at the left. The wheel
  // over it has to bring them back.
  testWidgets('the wheel over the tab strip scrolls it', (tester) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));

    final outline = find.byKey(const Key('dock-pane-outline'));
    final strip = find.byKey(const Key('dock-pane-strip'));
    final before = tester.getRect(outline);
    expect(
      before.right,
      lessThanOrEqualTo(tester.getRect(strip).left),
      reason: 'the first tab starts cut off',
    );

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getRect(strip).center),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
    await settle(tester);
    expect(
      tester.getRect(outline).left,
      greaterThan(before.left),
      reason: 'the wheel moved it',
    );

    // One notch is short of the whole tab: notches until it is in view, as
    // a hand turns the wheel — more of them the more tabs the strip has.
    for (var i = 0; i < 12; i++) {
      if (tester.getRect(outline).left >= tester.getRect(strip).left) break;
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
      await tester.pump();
    }
    await settle(tester);

    final after = tester.getRect(outline);
    expect(after.left, greaterThanOrEqualTo(tester.getRect(strip).left));
    expect(after.right, lessThanOrEqualTo(tester.getRect(strip).right));
    expect(after.width, before.width, reason: 'it scrolled, it did not shrink');
  }, variant: desktopDensity);

  testWidgets('the mouse drags the tab strip as a finger does', (tester) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));

    final outline = find.byKey(const Key('dock-pane-outline'));
    final strip = find.byKey(const Key('dock-pane-strip'));
    final before = tester.getRect(outline).left;

    await tester.dragFrom(
      tester.getRect(strip).center,
      const Offset(120, 0),
      kind: PointerDeviceKind.mouse,
    );
    await settle(tester);

    expect(tester.getRect(outline).left, greaterThan(before));
  }, variant: desktopDensity);

  // The plain wheel is this strip's own; `Shift`+wheel keeps Flutter's
  // flip, and one notch stays one step.
  testWidgets('shift+wheel over the strip stays one step', (tester) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));

    final outline = find.byKey(const Key('dock-pane-outline'));
    final strip = find.byKey(const Key('dock-pane-strip'));
    final before = tester.getRect(outline).left;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getRect(strip).center),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);

    expect(tester.getRect(outline).left - before, closeTo(40, 1));
  }, variant: desktopDensity);

  // #1028: the strip's wheel at its far edge, and while a fling still runs.
  ScrollPosition stripPosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('dock-pane-strip')),
          matching: find.byType(Scrollable),
        ),
      )
      .position;

  testWidgets('the wheel at the strip’s far edge stays there', (tester) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));
    final position = stripPosition(tester);
    final strip = find.byKey(const Key('dock-pane-strip'));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getRect(strip).center),
    );

    // A notch shorter than what is left clamps to the edge, no further.
    position.jumpTo(position.maxScrollExtent - 5);
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
    await tester.pump();
    expect(position.pixels, position.maxScrollExtent);

    // At the edge a notch the same way asks for nothing: the strip stays,
    // and no error is thrown for the delta that has nowhere to go.
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
    await settle(tester);
    expect(position.pixels, position.maxScrollExtent);

    // The other way still brings it back.
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
    await settle(tester);
    expect(position.pixels, lessThan(position.maxScrollExtent));
  }, variant: desktopDensity);

  testWidgets('a wheel notch during a fling takes the strip over', (
    tester,
  ) async {
    await controller.setDockWidth(minDockWidth);
    await pumpAt(tester, const Size(1400, 900));
    final position = stripPosition(tester);
    final strip = find.byKey(const Key('dock-pane-strip'));

    // A fling, the strip left coasting toward its far edge.
    (position as ScrollPositionWithSingleContext).goBallistic(300);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final coasting = position.pixels;
    expect(coasting, greaterThan(0), reason: 'the fling moved it');
    expect(
      position.isScrollingNotifier.value,
      isTrue,
      reason: 'still coasting',
    );

    // The notch lands on the strip where it is, and the strip stops there:
    // the coasting does not carry on under the wheel.
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getRect(strip).center),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
    final wheeled = position.pixels;
    expect(wheeled, closeTo((coasting - 40).clamp(0, 1 << 20), 0.001));
    await settle(tester);
    expect(position.pixels, wheeled, reason: 'the fling was cancelled');
  }, variant: desktopDensity);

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
    // The strip scrolls (#1000): the tab is brought into view first, as the
    // tasks tab (#1152) pushed it a step towards the cut-off end.
    await tester.ensureVisible(find.byKey(const Key('dock-pane-links')));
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
