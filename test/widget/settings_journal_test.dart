// #7: Settings → Journal and calendar — the folder, the entry name with
// today's entry shown as it is typed, the template, and the day's start.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/ui/journal/settings_journal.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_tab.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: true);
  });

  tearDown(() => session.dispose());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsJournalScreen(
          controller: session,
          clock: () => DateTime(2026, 9, 23, 10),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("a fresh library's journal, with today's entry spelled out", (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Journal'), findsWidgets);
    expect(find.text('YYYY/MM/YYYY-MM-DD'), findsOne);
    expect(find.text("Today's entry: Journal/2026/09/2026-09-23.md"), findsOne);
    expect(find.text('None: a heading with the date'), findsOne);
    expect(find.text('00:00'), findsOne);
  });

  testWidgets('a folder still to create is a quiet word, a file in its place '
      'a warning', (tester) async {
    await pump(tester);
    final toCreate = find.text(AppStrings.settingsFolderToCreate);
    final icon = find.byIcon(Icons.warning_amber_outlined);
    expect(toCreate, findsOne);
    expect(icon, findsNothing);

    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('niman_settings_journal_'),
    ))!;
    addTearDown(() => tester.runAsync(() => dir.delete(recursive: true)));
    await tester.runAsync(
      () => File(p.join(dir.path, defaultJournalFolder)).writeAsString(''),
    );
    await tester.pumpWidget(const SizedBox());
    await session.close();
    await session.open(dir.path, create: true);
    await pump(tester);
    // The disk is looked at off the main isolate, on a real clock.
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (icon.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) fail('the warning never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    expect(find.text(AppStrings.settingsFolderIsFile), findsOne);
  });

  testWidgets('an entry name that cannot be one is not saved', (tester) async {
    await pump(tester);
    await tester.tap(find.text('YYYY/MM/YYYY-MM-DD'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('journal-entry-name-field'));
    await tester.enterText(field, 'YYYY-MM');
    await tester.pump();
    final save = find.byKey(const Key('journal-entry-name-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.enterText(field, 'YYYY-MM-DD');
    await tester.pump();
    expect(find.byKey(const Key('journal-entry-name-preview')), findsOne);
    expect(find.text("Today's entry: Journal/2026-09-23.md"), findsWidgets);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await session.journal).entryName, 'YYYY-MM-DD');
  });

  testWidgets('a folder held under other capitals is the one saved', (
    tester,
  ) async {
    final _ = await session.ensureFolder('journal');
    await pump(tester);
    // The setting says `Journal`; the library holds `journal/`, so that is
    // the entry the screen names and the folder an edit keeps (#1246).
    expect(find.text("Today's entry: journal/2026/09/2026-09-23.md"), findsOne);

    await tester.tap(find.text('YYYY/MM/YYYY-MM-DD'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('journal-entry-name-field')),
      'YYYY-MM-DD',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('journal-entry-name-save')));
    await tester.pumpAndSettle();

    expect(session.storedJournal.entryName, 'YYYY-MM-DD');
    expect(
      session.storedJournal.folder,
      'journal',
      reason: 'an edit keeps the spelling the library holds',
    );
  });

  testWidgets('the template is picked from the templates, or none', (
    tester,
  ) async {
    final _ = await session.ensureFolder('Templates');
    await session.createNote(parentPath: 'Templates', name: 'Day');
    await pump(tester);
    await tester.tap(find.text('None: a heading with the date'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('journal-template-Templates/Day.md')),
    );
    await tester.pumpAndSettle();
    expect((await session.journal).template, 'Templates/Day.md');

    await tester.tap(find.text('Templates/Day.md'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal-template-none')));
    await tester.pumpAndSettle();
    expect((await session.journal).template, isNull);
  });

  testWidgets('the calendar opens entries in a new tab when switched on', (
    tester,
  ) async {
    await pump(tester);
    final title = find.text(AppStrings.journalCalendarNewTabTitle);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(await session.journal, const JournalSettings(calendarNewTab: true));

    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(await session.journal, const JournalSettings());
  });

  testWidgets('the settings search finds the new-tab switch and its state', (
    tester,
  ) async {
    await session.setJournal(const JournalSettings(calendarNewTab: true));
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SettingsTab(controller: session)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      AppStrings.journalCalendarNewTabTitle,
    );
    // The search waits out a typing pause.
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    final found = find.byKey(
      const Key('settings-search-journal-calendar-new-tab-setting'),
    );
    expect(
      find.descendant(
        of: found,
        matching: find.textContaining(AppStrings.settingsToggleOn),
      ),
      findsOne,
    );
    await tester.tap(found);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsJournalScreen), findsOne);
    expect(find.byKey(SettingsKeys.journalCalendarNewTab), findsOne);
  });

  testWidgets('event times are read as written, or as a clock', (tester) async {
    await pump(tester);
    expect(find.text(AppStrings.journalCalendarTitle), findsOne);
    expect(find.text(AppStrings.journalEventTimesWritten), findsOne);

    await tester.tap(find.text(AppStrings.journalEventTimesWritten));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal-event-times-clock')));
    await tester.pumpAndSettle();

    expect((await session.journal).clockTimes, isTrue);
    expect(await session.journal, const JournalSettings(clockTimes: true));
  });

  testWidgets('a new day can start later than midnight', (tester) async {
    await pump(tester);
    await tester.tap(find.text('00:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal-day-start-4')));
    await tester.pumpAndSettle();
    expect(await session.journal, const JournalSettings(dayStartHour: 4));
  });
}
