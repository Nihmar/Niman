// The phone's bar: one widget under the tabs, the pages and the open note,
// marked on the place the user is on; a press on a place goes there; Back from
// a page or from More goes where it came from. Nothing mounted is built again
// by a switch, and the keyboard and the low landscape bar leave nothing moved.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/journal/journal_browser.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/tree.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });
  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> boot(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await controller.createNote(parentPath: '', name: 'Note');
    await settle(tester);
  }

  PhoneBarView bar(WidgetTester tester) =>
      tester.widget<PhoneBarView>(find.byType(PhoneBarView));

  Finder key(String name) => find.byKey(Key(name));

  testWidgets('one bar: the same element and place under a note, and after', (
    tester,
  ) async {
    await boot(tester);
    final element = tester.element(find.byType(PhoneBarView));
    final tree = tester.state(find.byType(NoteTree));
    final rect = tester.getRect(key('shell-tabs'));

    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    // The note is on screen, and the bar did not move, fade or rebuild.
    expect(
      identical(tester.element(find.byType(PhoneBarView)), element),
      isTrue,
    );
    expect(tester.getRect(key('shell-tabs')), rect);
    expect(bar(tester).selected, ShellTab.files);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(
      identical(tester.element(find.byType(PhoneBarView)), element),
      isTrue,
    );
    expect(tester.getRect(key('shell-tabs')), rect);
    // The tree under it was never made again.
    expect(identical(tester.state(find.byType(NoteTree)), tree), isTrue);
  });

  testWidgets('a press on a place leaves the note open; the marked one closes '
      'it', (tester) async {
    await boot(tester);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);

    await tester.tap(key('tab-todo'));
    await settle(tester);
    expect(find.byType(NoteView), findsNothing);
    expect(bar(tester).selected, ShellTab.todo);

    // The note stays among the open notes.
    expect(key('open-notes'), findsOneWidget);

    await tester.tap(key('tab-files'));
    await settle(tester);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    await tester.tap(key('tab-files'));
    await settle(tester);
    expect(find.byType(NoteView), findsNothing);
    expect(bar(tester).selected, ShellTab.files);
  });

  testWidgets('a note opened, and the way back, build no place again', (
    tester,
  ) async {
    await boot(tester);
    for (final name in ['home', 'todo', 'journal', 'files']) {
      await tester.tap(key('tab-$name'));
      await settle(tester);
    }
    final places = {
      'Home': find.byType(HomeScreen, skipOffstage: false),
      'Todo': find.byType(TodoTab, skipOffstage: false),
      'the Journal': find.byType(JournalBrowser, skipOffstage: false),
    };
    final built = {
      for (final MapEntry(:key, value: finder) in places.entries)
        key: tester.widget(finder),
    };
    final tree = tester.state(find.byType(NoteTree));

    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(tester.state(find.byType(NoteTree)), same(tree));
    expect(
      tester.widget<NoteTree>(find.byType(NoteTree)).selectedPath,
      'Note.md',
      reason: 'the tree is drawn by the selection alone',
    );
    for (final MapEntry(:key, value: finder) in places.entries) {
      expect(
        tester.widget(finder),
        same(built[key]),
        reason: '$key was built again',
      );
    }
  });

  testWidgets('More is a sheet over the place: Back puts it away and the '
      'places keep their state', (tester) async {
    await boot(tester);
    final tree = tester.state(find.byType(NoteTree));

    for (final place in ['tab-home', 'tab-todo', 'tab-journal', 'tab-files']) {
      await tester.tap(key(place));
      await settle(tester);
    }
    final places = {
      'Home': find.byType(HomeScreen, skipOffstage: false),
      'Todo': find.byType(TodoTab, skipOffstage: false),
      'Journal': find.byType(JournalBrowser, skipOffstage: false),
    };
    final built = {
      for (final MapEntry(:key, :value) in places.entries)
        key: tester.widget(value),
    };

    await tester.tap(key('tab-more'));
    await settle(tester);
    expect(bar(tester).moreSelected, isTrue);
    expect(key('more-sheet'), findsOneWidget);
    // The tab stays under the sheet, with its note tree mounted.
    expect(find.byType(NoteTree), findsOneWidget);

    // Back puts More away, over the place it was opened over.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.files);
    for (final MapEntry(:key, :value) in places.entries) {
      expect(tester.widget(value), same(built[key]), reason: '$key was built');
    }
    expect(identical(tester.state(find.byType(NoteTree)), tree), isTrue);
  });

  testWidgets('Books from More is a page: Back returns to More, which stays '
      'marked under it', (tester) async {
    await boot(tester);
    await tester.tap(key('tab-more'));
    await settle(tester);
    await tester.tap(key('more-place-shelf'));
    await settle(tester);

    expect(key('hidden-tab-back'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);
    expect(key('more-sheet'), findsNothing);

    await tester.tap(key('hidden-tab-back'));
    await settle(tester);
    expect(key('more-sheet'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);

    // Back from More lands on the place More was opened over.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.files);
  });

  testWidgets('Search is a page: Back returns to the place, the bar marks it', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(key('tab-todo'));
    await settle(tester);
    await openPlace(tester, 'search');
    expect(key('search-back'), findsOneWidget);
    expect(bar(tester).selected, ShellTab.todo);

    await tester.tap(key('search-back'));
    await settle(tester);
    expect(key('search-back').hitTestable(), findsNothing);
    expect(bar(tester).selected, ShellTab.todo);
  });

  testWidgets('each place has Search and a slot of its own, at one place', (
    tester,
  ) async {
    await boot(tester);
    final places = ['tab-home', 'tab-files', 'tab-todo', 'tab-journal'];
    Offset? search;
    for (final name in places) {
      await tester.tap(key(name));
      await settle(tester);
      final at = tester.getCenter(key('phone-search'));
      search ??= at;
      expect(at, search, reason: name);
    }
    await tester.tap(key('tab-more'));
    await settle(tester);
    expect(tester.getCenter(key('phone-search')), search);
  });

  testWidgets('the keyboard goes over the bar: the page above it never jumps', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    const barHeight = PhoneBarView.height;
    double bottom() => tester.getBottomLeft(find.byType(NoteView)).dy;

    // The page ends where the bar starts, until the keyboard is taller than
    // the bar; then it ends where the keyboard starts. No step in between.
    for (final inset in [0.0, 30.0, barHeight, 120.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      await tester.pump();
      final expected = 844 - (inset > barHeight ? inset : barHeight);
      expect(bottom(), expected, reason: 'keyboard $inset');
    }
    addTearDown(tester.view.resetViewInsets);
  });

  testWidgets('a new language reaches the names in the bar', (tester) async {
    await boot(tester);
    addTearDown(AppLanguages.reset);
    AppLanguages.choice = AppLanguage.italian;
    await settle(tester);
    expect(bar(tester).places.map((p) => p.label), contains('Note'));
  });

  testWidgets("a scrolled list leaves the next place's app bar alone", (
    tester,
  ) async {
    await boot(tester);
    for (var i = 0; i < 40; i++) {
      await controller.createNote(parentPath: '', name: 'Note $i');
    }
    await settle(tester);
    Color? ground() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(AppBar).first,
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    final flat = ground();
    await tester.drag(find.byType(NoteTree), const Offset(0, -300));
    await settle(tester);
    expect(ground(), isNot(flat));
    await tester.tap(key('tab-todo'));
    await settle(tester);
    expect(ground(), flat);
  });

  testWidgets('landscape: a lower bar with the name beside the icon, no '
      'overflow at 640 x 360', (tester) async {
    await boot(tester, size: const Size(640, 360));
    expect(
      tester.getSize(key('shell-tabs')).height,
      PhoneBarView.compactHeight,
    );
    expect(bar(tester).compact, isTrue);
    expect(tester.takeException(), isNull);
    // The name is beside the icon: on the same line.
    final icon = tester.getCenter(
      find.descendant(
        of: key('tab-home'),
        matching: find.byIcon(Icons.home_outlined),
      ),
    );
    final name = tester.getCenter(
      find.descendant(of: key('tab-home'), matching: find.text('Home')),
    );
    expect(name.dy, closeTo(icon.dy, 2));

    // The app bars above it are low too, a place's and a note's.
    expect(tester.getSize(find.byType(AppBar).first).height, 48);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar).last).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow phone with large text overflows nothing, on every '
      'place and under a note', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await boot(tester, size: const Size(320, 640));
    for (final place in ['tab-home', 'tab-todo', 'tab-journal', 'tab-files']) {
      await tester.tap(key(place));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: place);
    }
    await tester.tap(key('tab-more'));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'More');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'a note');
  });
}
