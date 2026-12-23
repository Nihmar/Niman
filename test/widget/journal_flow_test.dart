// #7: a day's entry is opened when it exists and made when it does not —
// today's at once, another day's after asking — from the journal's
// template, dated with its own day.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late JournalFlow flow;
  late List<String> opened;
  late List<(String, int?)> created;
  var now = DateTime(2026, 9, 23, 10, 30);

  Future<BuildContext> pump(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return captured;
  }

  setUp(() async {
    now = DateTime(2026, 9, 23, 10, 30);
    session = FakeLibrarySession();
    await session.open('/lib', create: true);
    opened = [];
    created = [];
    flow = JournalFlow(
      controller: session,
      templates: ShellTemplateFlow(
        controller: session,
        origin: () => (selected: null, isDir: false, treeVisible: true),
        newItemRule: NewItemRule.fixed(NewItemLocation.libraryRoot),
        guard: (action) => action(),
        opensPreviewOnly: () => false,
        onNoteFiled: ({required path, required preview, required caret}) {},
      ),
      guard: (action) => action(),
      onOpen: (path, {required newTab}) => opened.add(path),
      onCreated: (path, caret, {required newTab}) => created.add((path, caret)),
      clock: () => now,
    );
  });

  tearDown(() => session.dispose());

  const today = 'Journal/2026/09/2026-09-23.md';

  testWidgets("today's entry is made at once, then opened", (tester) async {
    final context = await pump(tester);
    final made = <ActivityEvent>[];
    final events = ActivityFeed.events.listen(made.add);
    addTearDown(events.cancel);
    await flow.openToday(context);
    expect(made.single, isA<NoteMade>(), reason: 'a note created (#1576)');
    expect(created.single.$1, today);
    expect(session.contentOf(today), '# Wednesday 23 September 2026\n\n');
    expect(created.single.$2, '# Wednesday 23 September 2026\n\n'.length);

    await flow.openToday(context);
    expect(opened, [today]);
    expect(created, hasLength(1));
    expect(made, hasLength(1), reason: 'opened, not made');
  });

  testWidgets('a journal folder held under other capitals is the one the '
      'entry goes in (#904)', (tester) async {
    await session.createFolder(parentPath: '', name: 'journal');
    final context = await pump(tester);

    await flow.openToday(context);

    // The spelling that is there: on a case-sensitive disk `Journal/…`
    // would be a folder that does not exist.
    expect(created.single.$1, 'journal/2026/09/2026-09-23.md');
    expect(await session.find('Journal'), isNull);
  });

  testWidgets("today's entry filed in a folder held under other capitals is "
      'opened, not made again (#1246)', (tester) async {
    final _ = await session.ensureFolder('journal/2026/09');
    await session.createNote(
      parentPath: 'journal/2026/09',
      name: '2026-09-23',
      content: '# Wednesday 23 September 2026\n\n',
    );
    final context = await pump(tester);

    await flow.openToday(context);

    expect(opened, ['journal/2026/09/2026-09-23.md']);
    expect(created, isEmpty, reason: 'no second entry for the day');
  });

  testWidgets("a folder in the entry's name held under other capitals: "
      'the entry there is opened, never made again as `_1` (#1246)', (
    tester,
  ) async {
    await session.setJournal(
      const JournalSettings(entryName: "'Days'/YYYY-MM-DD"),
    );
    final _ = await session.ensureFolder('Journal/days');
    await session.createNote(
      parentPath: 'Journal/days',
      name: '2026-09-23',
      content: '# Wednesday 23 September 2026\n\n',
    );
    final context = await pump(tester);

    await flow.openToday(context);

    expect(opened, ['Journal/days/2026-09-23.md']);
    expect(created, isEmpty, reason: 'no second entry for the day');
    expect(await session.find('Journal/days/2026-09-23_1.md'), isNull);
  });

  testWidgets('another day asks first, and a no makes nothing', (tester) async {
    final context = await pump(tester);
    final asked = flow.openDay(context, DateTime(2026, 9, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('journal-create-dialog')), findsOne);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await asked;
    expect(created, isEmpty);

    final again = flow.openDay(context, DateTime(2026, 9, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal-create-confirm')));
    await tester.pumpAndSettle();
    await again;
    expect(created.single.$1, 'Journal/2026/09/2026-09-20.md');
    expect(
      session.contentOf('Journal/2026/09/2026-09-20.md'),
      startsWith('# Sunday 20 September 2026'),
    );
  });

  testWidgets("the journal's template makes the entry, with its day's date", (
    tester,
  ) async {
    final _ = await session.ensureFolder('Templates');
    await session.createNote(
      parentPath: 'Templates',
      name: 'Day',
      content:
          '---\nniman:\n  folder: Elsewhere\n---\n'
          '# {{date:dddd}} {{title}}\n[[{{date|-1d}}]] · {{time}}\n',
    );
    now = DateTime(2026, 9, 23, 0, 30);
    await session.setJournal(
      const JournalSettings(template: 'Templates/Day.md', dayStartHour: 4),
    );
    final context = await pump(tester);
    await flow.openToday(context);
    // Half past midnight with the day starting at four: still the 22nd.
    const path = 'Journal/2026/09/2026-09-22.md';
    expect(created.single.$1, path);
    expect(
      session.contentOf(path),
      '# Tuesday 2026-09-22\n[[2026-09-21]] · 00:30\n',
    );
  });

  // #1109: with Templates off an entry starts with the journal's own
  // default, whatever template is configured — the setting is not touched
  // and the template is used again when the feature is back on.
  testWidgets('with templates off the entry starts with its default (#1109)', (
    tester,
  ) async {
    final _ = await session.ensureFolder('Templates');
    await session.createNote(
      parentPath: 'Templates',
      name: 'Day',
      content: '# Custom {{title}}\n{{ask:Mood}}\n',
    );
    const configured = JournalSettings(template: 'Templates/Day.md');
    await session.setJournal(configured);
    session.features.value = const Features().withSwitch(
      LibraryFeature.templates,
      on: false,
    );
    final context = await pump(tester);

    await flow.openToday(context);
    await tester.pump();

    // No question, no template text, no complaint: the default start.
    expect(find.byKey(const Key('template-form')), findsNothing);
    expect(created.single.$1, today);
    expect(session.contentOf(today), '# Wednesday 23 September 2026\n\n');
    expect(created.single.$2, '# Wednesday 23 September 2026\n\n'.length);
    expect(await session.journal, configured, reason: 'off is inert');

    // On again: the same setting makes the next day's entry.
    session.features.value = const Features();
    now = DateTime(2026, 9, 24, 10, 30);
    final next = flow.openToday(context);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('template-field-Mood')), 'ok');
    await tester.tap(find.byKey(const Key('template-form-ok')));
    await tester.pumpAndSettle();
    await next;
    expect(
      session.contentOf('Journal/2026/09/2026-09-24.md'),
      '# Custom 2026-09-24\nok\n',
    );
    expect(await session.journal, configured);
  });

  testWidgets('a template that is gone still makes the entry', (tester) async {
    await session.setJournal(
      const JournalSettings(template: 'Templates/Missing.md'),
    );
    final context = await pump(tester);
    await flow.openToday(context);
    await tester.pump();
    expect(created.single.$1, today);
    expect(find.textContaining('Templates/Missing.md'), findsOne);
  });

  // The counter file is read and written while the entry is made (#359):
  // a file that cannot be read is a failure the flow reports, under its
  // guard, never an exception escaping it — and never a reason to write a
  // fresh counter file over the one that is there.
  testWidgets('a counter file that cannot be read is reported, not thrown', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('niman_journal_counter_'),
    ))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    // A folder where the file should be: the read fails, whatever the
    // platform, with an error of the operating system.
    Directory(p.join(dir.path, '.niman', 'counters.json'))
        .createSync(recursive: true);
    final errors = <Object>[];
    final library = FakeLibrarySession();
    addTearDown(library.dispose);
    await library.open(dir.path, create: false);
    final _ = await library.ensureFolder('Templates');
    await library.createNote(
      parentPath: 'Templates',
      name: 'Day',
      content: '# Day {{counter:day}}\n',
    );
    await library.setJournal(
      const JournalSettings(template: 'Templates/Day.md'),
    );
    final journal = JournalFlow(
      controller: library,
      templates: ShellTemplateFlow(
        controller: library,
        origin: () => (selected: null, isDir: false, treeVisible: true),
        newItemRule: NewItemRule.fixed(NewItemLocation.libraryRoot),
        guard: (action) => action(),
        opensPreviewOnly: () => false,
        onNoteFiled: ({required path, required preview, required caret}) {},
      ),
      guard: (action) async {
        try {
          await action();
        } on Object catch (error) {
          errors.add(error);
        }
      },
      onOpen: (path, {required newTab}) => opened.add(path),
      onCreated: (path, caret, {required newTab}) => created.add((path, caret)),
      clock: () => now,
    );
    final context = await pump(tester);
    await tester.runAsync(() => journal.openToday(context));
    expect(errors.single, isA<FileSystemException>());
    expect(created, isEmpty, reason: 'no entry without its number');
    expect(
      Directory(p.join(dir.path, '.niman', 'counters.json')).existsSync(),
      isTrue,
      reason: 'nothing was written over what is there',
    );
  });

  // #497: the number is on disk before the entry exists, so an entry that
  // could not be made gives it back rather than leaving a gap.
  testWidgets('an entry that fails to be made gives its number back', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('niman_journal_counter_'),
    ))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    final errors = <Object>[];
    final library = FakeLibrarySession();
    addTearDown(library.dispose);
    await library.open(dir.path, create: false);
    final _ = await library.ensureFolder('Templates');
    await library.createNote(
      parentPath: 'Templates',
      name: 'Day',
      content: '# Day {{counter:day}}\n',
    );
    await library.setJournal(
      const JournalSettings(template: 'Templates/Day.md'),
    );
    final journal = JournalFlow(
      controller: library,
      templates: ShellTemplateFlow(
        controller: library,
        origin: () => (selected: null, isDir: false, treeVisible: true),
        newItemRule: NewItemRule.fixed(NewItemLocation.libraryRoot),
        guard: (action) => action(),
        opensPreviewOnly: () => false,
        onNoteFiled: ({required path, required preview, required caret}) {},
      ),
      guard: (action) async {
        try {
          await action();
        } on Object catch (error) {
          errors.add(error);
        }
      },
      onOpen: (path, {required newTab}) => opened.add(path),
      onCreated: (path, caret, {required newTab}) => created.add((path, caret)),
      clock: () => now,
    );
    final context = await pump(tester);
    library.createNoteError = const FileSystemException('disk full');
    await tester.runAsync(() => journal.openToday(context));
    expect(errors.single, isA<FileSystemException>());
    expect(created, isEmpty);

    library.createNoteError = null;
    await tester.runAsync(() => journal.openToday(context));
    expect(library.contentOf(today), '# Day 1\n');
  });

  testWidgets('previous and next skip the days without an entry', (
    tester,
  ) async {
    for (final day in ['2026-09-14', '2026-09-21', '2026-09-23']) {
      final _ = await session.ensureFolder('Journal/2026/09');
      await session.createNote(parentPath: 'Journal/2026/09', name: day);
    }
    final context = await pump(tester);
    await flow.openPrevious(context, DateTime(2026, 9, 21));
    await flow.openNext(context, DateTime(2026, 9, 21));
    expect(opened, [
      'Journal/2026/09/2026-09-14.md',
      'Journal/2026/09/2026-09-23.md',
    ]);
    // Past today there is nothing to go to.
    await flow.openNext(context, DateTime(2026, 9, 23));
    expect(opened, hasLength(2));
    expect(created, isEmpty);
  });
}
