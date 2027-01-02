// The phone's `+` and its New sheet: one button on Home, Notes, Todo and the
// Journal, none on a page, on More or under a note; a press opens a bottom
// sheet with six tiles and the smaller rows; a long press makes the place's own
// thing at once; what a feature that is off makes is left out.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/route_times.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/calendar_event_form.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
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
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(key('new-note-fab'));
    await settleFabMenu(tester);
  }

  Features without(List<LibraryFeature> off) {
    var features = const Features();
    for (final feature in off) {
      features = features.withSwitch(feature, on: false);
    }
    return features;
  }

  const tiles = [
    'new-note-action',
    'new-from-template-action',
    'new-task-action',
    'new-event-action',
    'journal-today-action',
    'new-quick-note-action',
  ];
  const rows = [
    'new-list-note-action',
    'new-audio-note-action',
    'new-kanban-action',
    'new-flashcards-action',
    'new-slides-action',
    'capture-web-page-action',
    'new-folder-action',
  ];

  testWidgets('one + on the four places, none on a page, on More or under a '
      'note', (tester) async {
    await boot(tester);
    await controller.createNote(parentPath: '', name: 'Note');
    await settle(tester);

    final first = tester.element(key('new-note-fab'));
    for (final place in ['tab-home', 'tab-todo', 'tab-journal', 'tab-files']) {
      await tester.tap(key(place));
      await settle(tester);
      expect(key('new-note-fab'), findsOneWidget, reason: place);
      // The same button in the same corner: it does not come and go.
      expect(identical(tester.element(key('new-note-fab')), first), isTrue);
    }
    final corner = tester.getRect(key('new-note-fab'));

    await tester.tap(key('tab-more'));
    await settle(tester);
    expect(key('more-sheet'), findsOneWidget);
    expect(key('new-note-fab').hitTestable(), findsNothing);
    await tester.tap(key('more-settings'));
    await settle(tester);
    expect(key('new-note-fab'), findsNothing, reason: 'a page');

    await tester.tap(key('tab-files'));
    await settle(tester);
    expect(tester.getRect(key('new-note-fab')), corner);
    await tester.tap(noteRow('Note.md'));
    await settle(tester);
    expect(key('new-note-fab'), findsNothing, reason: 'under a note');
  });

  testWidgets('a press opens the sheet: six tiles, then the rows', (
    tester,
  ) async {
    await boot(tester);
    await openSheet(tester);

    expect(key('new-sheet'), findsOneWidget);
    expect(find.text(AppStrings.actionNew), findsWidgets);
    final tileBottom = [
      for (final name in tiles) tester.getRect(key(name)).bottom,
    ].reduce((a, b) => a > b ? a : b);
    // Six tiles in two rows of three, then the rows below them.
    expect(
      tester.getRect(key('new-note-action')).width,
      closeTo(tester.getRect(key('new-quick-note-action')).width, 0.1),
    );
    for (final name in rows) {
      expect(tester.getRect(key(name)).top, greaterThan(tileBottom - 1));
    }
  });

  testWidgets('Back closes the sheet, and nothing was made', (tester) async {
    await boot(tester);
    await openSheet(tester);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(key('new-sheet'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a tile makes its thing: a note asks its name', (tester) async {
    await boot(tester);
    await openSheet(tester);
    await tester.tap(key('new-note-action'));
    await settle(tester);
    expect(key('new-sheet'), findsNothing);
    await tester.enterText(dialogField(), 'Idea');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('Idea.md'), isNotNull);
  });

  testWidgets('Task and Event open their own forms; Quick note a page', (
    tester,
  ) async {
    await boot(tester);
    await openSheet(tester);
    await tester.tap(key('new-task-action'));
    await settle(tester);
    expect(key('todo-dialog-field'), findsOneWidget);
    // A phone's sheet has no Cancel: Back closes it.
    await tester.binding.handlePopRoute();
    await settle(tester);

    await openSheet(tester);
    await tester.tap(key('new-event-action'));
    await settle(tester);
    expect(find.byType(CalendarEventForm), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);

    await openSheet(tester);
    await tester.tap(key('new-quick-note-action'));
    await settle(tester);
    // No quick note chosen yet: the chooser, a page with a way back.
    expect(key('quick-note-choose'), findsOneWidget);
    expect(key('hidden-tab-back'), findsOneWidget);
    await tester.tap(key('hidden-tab-back'));
    await settle(tester);
    expect(key('quick-note-choose').hitTestable(), findsNothing);
  });

  testWidgets('the log times it, by its name', (tester) async {
    await boot(tester);
    final app = tester.widget<Navigator>(find.byType(Navigator).first);
    expect(app.observers, contains(isA<RouteTimes>()));
    await openSheet(tester);
    final route = ModalRoute.of(tester.element(key('new-sheet')))!;
    expect(describeRoute(route), 'sheet NewSheet');
  });

  group("a long press makes the place's own thing", () {
    testWidgets('a note in Notes', (tester) async {
      await boot(tester);
      await tester.longPress(key('new-note-fab'));
      await settle(tester);
      expect(key('new-sheet'), findsNothing);
      expect(dialogField(), findsOneWidget);
    });

    testWidgets('a press does in Todo, and the long press opens the sheet', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(key('tab-todo'));
      await settle(tester);
      await tester.longPress(key('new-note-fab'));
      await settleFabMenu(tester);
      expect(key('new-sheet'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);

      await tester.tap(key('new-note-fab'));
      await settle(tester);
      expect(key('new-sheet'), findsNothing);
      expect(key('todo-dialog-field'), findsOneWidget);
    });

    testWidgets('an event in the Journal', (tester) async {
      await boot(tester);
      await tester.tap(key('tab-journal'));
      await settle(tester);
      await tester.longPress(key('new-note-fab'));
      await settle(tester);
      expect(key('new-sheet'), findsNothing);
      expect(find.byType(CalendarEventForm), findsOneWidget);
    });

    testWidgets('an event on the day the Journal shows, not today', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(key('tab-journal'));
      await settle(tester);
      final now = DateTime.now();
      final other = now.day == 1 ? 2 : 1;
      await tester.tap(key('journal-day-$other'));
      await settle(tester);
      await tester.longPress(key('new-note-fab'));
      await settle(tester);
      expect(
        tester.widget<CalendarEventForm>(find.byType(CalendarEventForm)).day,
        DateTime(now.year, now.month, other),
      );
    });

    testWidgets('and says so, to a screen reader', (tester) async {
      await boot(tester);
      Iterable<String?> hints() => [
        for (final s in tester.widgetList<Semantics>(
          find.ancestor(
            of: key('new-note-fab'),
            matching: find.byType(Semantics),
          ),
        ))
          s.properties.hintOverrides?.onLongPressHint,
      ];
      expect(hints(), contains(AppStrings.newNoteTitle));
      await tester.tap(key('tab-todo'));
      await settle(tester);
      expect(hints(), contains(AppStrings.newItemTooltip));
      expect(find.byTooltip(AppStrings.todoAddTooltip), findsOneWidget);
      await tester.tap(key('tab-journal'));
      await settle(tester);
      expect(hints(), contains(AppStrings.calendarNewEvent));
    });
  });

  testWidgets('what a feature that is off makes is left out, and the rest '
      'close up', (tester) async {
    await boot(tester);
    controller.features.value = without([
      LibraryFeature.todo,
      LibraryFeature.kindList,
      LibraryFeature.capture,
    ]);
    await settle(tester);
    await openSheet(tester);
    for (final gone in [
      'new-task-action',
      'new-list-note-action',
      'capture-web-page-action',
    ]) {
      expect(key(gone), findsNothing, reason: gone);
    }
    // The tiles that are left fill the first row, the rows close up.
    final note = tester.getRect(key('new-note-action'));
    expect(tester.getRect(key('new-event-action')).top, note.top);
    expect(key('new-audio-note-action'), findsOneWidget);
    expect(key('new-folder-action'), findsOneWidget);
  });

  testWidgets('on a short screen the sheet scrolls to its first tile', (
    tester,
  ) async {
    await boot(tester, size: const Size(640, 360));
    await openSheet(tester);
    expect(tester.takeException(), isNull);
    final scroll = key('new-sheet-scroll');
    await tester.drag(scroll, const Offset(0, 2000));
    await settleFabMenu(tester);
    expect(key('new-note-action').hitTestable(), findsOneWidget);
    await tester.drag(scroll, const Offset(0, -2000));
    await settleFabMenu(tester);
    expect(key('new-folder-action').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
