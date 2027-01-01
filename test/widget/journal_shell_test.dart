// #7: where the journal is reached — the phone's + button and its
// destination, the desktop's dock, the strip's day.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/ui/journal/journal_browser.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Widget buildApp() => ProviderScope(
    overrides: [librarySessionProvider.overrideWithValue(controller)],
    child: const NimanApp(),
  );

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);
  }

  String todayPath() {
    const journal = JournalSettings();
    return journal.entryPath(journal.today(DateTime.now()));
  }

  testWidgets("phone: the + button opens today's entry, with its strip", (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.byKey(const Key('new-note-fab')));
    await settleFabMenu(tester);
    await tester.tap(find.byKey(const Key('journal-today-action')));
    await settle(tester);
    expect(controller.contentOf(todayPath()), startsWith('# '));
    expect(find.byKey(const Key('journal-strip')), findsOne);
    await controller.close();
    await controller.dispose();
  });

  Finder body() => find.byKey(const Key('journal-day-open'));

  ShellTab? current(WidgetTester tester) =>
      tester.widget<PhoneBarView>(find.byType(PhoneBarView)).selected;

  testWidgets('phone: the Journal destination is the calendar, in the bar', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    // The destination is there: the File bar's button is not.
    expect(find.byKey(const Key('open-journal')), findsNothing);
    await tester.tap(find.byKey(const Key('tab-journal')));
    await settle(tester);
    expect(find.byType(JournalBrowser), findsOne);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(AppStrings.paletteGroupJournal),
      ),
      findsOne,
    );
    // The Journal has the `+` the places have; a long press makes an event.
    expect(find.byKey(const Key('shell-tab-fab')), findsOne);
    await controller.close();
    await controller.dispose();
  });

  testWidgets('phone: a day opened from the Journal tab comes back to it', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.byKey(const Key('tab-journal')));
    await settle(tester);
    // Today, picked by default, is made from its card and opened in the
    // shell.
    await tester.tap(body());
    await settle(tester);
    expect(controller.contentOf(todayPath()), startsWith('# '));
    expect(find.byKey(const Key('journal-strip')), findsOne);
    expect(body(), findsNothing, reason: 'the note is on screen');

    // Back is the tab it was opened from, not Files.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(body(), findsOne);
    expect(current(tester), ShellTab.journal);
    await controller.close();
    await controller.dispose();
  });

  testWidgets("phone: the strip's day goes to the Journal tab", (tester) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.byKey(const Key('new-note-fab')));
    await settleFabMenu(tester);
    await tester.tap(find.byKey(const Key('journal-today-action')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('journal-day')));
    await settle(tester);
    expect(current(tester), ShellTab.journal);
    expect(body(), findsOne);
    expect(find.byKey(const Key('journal-strip')), findsNothing);
    await controller.close();
    await controller.dispose();
  });

  testWidgets('phone: Add task opens over the Journal tab, which stays', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844));
    await tester.tap(find.byKey(const Key('tab-journal')));
    await settle(tester);

    await tester.ensureVisible(find.byKey(const Key('journal-add-task')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('journal-add-task')));
    await settle(tester);

    // The dialog is over the calendar, which is still there: creating the
    // task does not take the day it came from off screen.
    expect(find.byType(JournalBrowser), findsOne);
    expect(find.byKey(const Key('todo-dialog-field')), findsOne);
    // A phone's sheet has no Cancel: Back closes it.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(JournalBrowser), findsOne);
    await controller.close();
    await controller.dispose();
  });

  testWidgets('phone: a Journal out of the bar is a page under More', (
    tester,
  ) async {
    await controller.setNavigation(
      const NavigationLayout(bar: ['home', 'files', 'todo']),
      onDevice: false,
    );
    await pumpAt(tester, const Size(390, 844));
    expect(find.byKey(const Key('tab-journal')), findsNothing);
    await tester.tap(find.byKey(const Key('tab-more')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('more-place-journal')));
    await settle(tester);
    expect(find.byType(JournalBrowser), findsOne);
    // The bar stays under the page, with More marked.
    expect(find.byType(PhoneBarView), findsOne);
    expect(
      tester.widget<PhoneBarView>(find.byType(PhoneBarView)).moreSelected,
      isTrue,
    );

    // Back returns to More.
    await tester.tap(find.byKey(const Key('hidden-tab-back')));
    await settle(tester);
    expect(find.byKey(const Key('more-sheet')), findsOne);
    expect(find.byKey(const Key('more-place-journal')), findsOne);
    await controller.close();
    await controller.dispose();
  });

  testWidgets("desktop: the strip's day opens the journal in the dock", (
    tester,
  ) async {
    await pumpAt(tester, const Size(1400, 900));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(find.byType(JournalBrowser), findsNothing);
    await tester.tap(find.byKey(const Key('journal-day')));
    await settle(tester);
    expect(find.byType(JournalBrowser), findsOne);
    expect(find.byKey(const Key('right-dock')), findsOne);
    await controller.close();
    await controller.dispose();
  });

  testWidgets("desktop: a recent entry's right click opens the tree's menu", (
    tester,
  ) async {
    // #619: a new tab and beside, as the tree's own row offers them.
    await pumpAt(tester, const Size(1400, 900));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.tap(find.byKey(const Key('journal-day')));
    await settle(tester);
    const journal = JournalSettings();
    final today = journal.today(DateTime.now());
    final row = find.byKey(
      Key('journal-recent-${formatDateTime(today, 'YYYY-MM-DD')}'),
    );
    expect(row, findsOne);
    await tester.tap(row, buttons: kSecondaryButton);
    await settle(tester);
    expect(find.byKey(const Key('menu-open-new-tab')), findsOne);
    expect(find.byKey(const Key('menu-open-beside')), findsOne);
    await controller.close();
    await controller.dispose();
  });
}
