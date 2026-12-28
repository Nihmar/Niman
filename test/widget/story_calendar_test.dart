// #1595: a day of the story picked in any calendar of its project, and the
// calendar as a form, which moves no date without a yes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/story/calendar_body.dart';
import 'package:niman/src/ui/projects/story/story_date_dialog.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

const _tides =
    '---\ntype: story-calendar\nmonths: [Sowing 30, Wind 20, Frost 30]\n'
    'week: [First, High, Dead]\nera: after the Founding\n---\n';

const _nets =
    '---\ntype: story-calendar\nmonths: [Heron 28, Eel 28]\n'
    'day_one: 10-01-11\n---\n';

/// A note's window onto the file at [path], as the editor saves it.
final class _Host implements NoteKindHost {
  new(this.session, this.path, this.text, this.projects);

  final FakeLibrarySession session;
  final String path;

  @override
  String text;

  @override
  final ProjectSheets projects;

  VoidCallback? changed;

  @override
  void applyEdit(String newText) {
    text = newText;
    changed?.call();
  }

  @override
  String get libraryRoot => '/library';

  @override
  String get notePath => '/library/$path';

  @override
  String get attachmentsFolder => '';

  @override
  LinkType get linkType => LinkType.wikilink;

  @override
  Future<String?> resolveEmbed(String target) async => null;

  @override
  void openLink(BuildContext context, String href) {}

  @override
  void openWikiLink(BuildContext context, String inner) {}

  @override
  VoidCallback? get showMarkdown => null;
}

void main() {
  Finder key(String name) => find.byKey(Key(name));

  Future<void> tap(WidgetTester tester, String name) async {
    // What was typed a moment ago has its say in what can be pressed.
    await tester.pump();
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  group('the picker', () {
    StoryDate? picked;

    Future<void> show(
      WidgetTester tester, {
      ProjectCalendars? calendars,
      StoryDate? initial,
      Size size = const Size(400, 800),
    }) async {
      setSurfaceSize(tester, size);
      picked = null;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await showStoryDateDialog(
                context,
                title: 'When',
                calendars: calendars ?? ProjectCalendars(),
                initial: initial,
              ),
              child: const Text('Pick'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
    }

    final tides = StoryCalendar.read(_tides, path: 'T.md', name: 'Tides');
    final nets = StoryCalendar.read(_nets, path: 'N.md', name: 'Nets');

    testWidgets('picks a day of an invented calendar, with its time', (
      tester,
    ) async {
      await show(
        tester,
        calendars: ProjectCalendars(main: tides),
        initial: const StoryDate(12, 1, 30),
      );
      // Wind has twenty days: the thirtieth is its last.
      await tap(tester, 'story-date-after');
      expect(key('story-date-day-20'), findsOneWidget);
      expect(key('story-date-day-21'), findsNothing);
      await tester.enterText(key('story-date-time'), '25:00');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(key('story-date-ok')).onPressed,
        isNull,
      );
      await tester.enterText(key('story-date-time'), '9:05');
      await tester.enterText(key('story-date-year'), '12345');
      await tester.enterText(key('story-date-year'), '123456');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(key('story-date-ok')).onPressed,
        isNull,
      );
      await tester.enterText(key('story-date-year'), '-4');
      await tester.pump();
      await tap(tester, 'story-date-day-7');
      expect(find.text('7 Wind −4, 09:05'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(tester, 'story-date-ok');
      expect('$picked', '-4-02-07 09:05');
    });

    testWidgets('typed in another calendar, saves the main one’s day', (
      tester,
    ) async {
      await show(
        tester,
        calendars: ProjectCalendars(main: tides, others: [nets]),
        initial: const StoryDate(10, 1, 11),
      );
      await tap(tester, 'story-date-calendar');
      await tap(tester, 'story-date-calendar-1');
      expect(find.text('Nets: 1 Heron 1'), findsOneWidget);
      await tap(tester, 'story-date-day-2');
      expect(find.text('Tides: 12 Sowing 10 after the Founding'), findsOne);
      await tap(tester, 'story-date-ok');
      expect('$picked', '10-01-12');
    });

    testWidgets('is the real calendar without another', (tester) async {
      await show(tester, initial: const StoryDate(2024, 1, 31));
      await tap(tester, 'story-date-after');
      expect(key('story-date-day-29'), findsOneWidget);
      expect(key('story-date-day-30'), findsNothing);
      await tap(tester, 'story-date-month');
      await tap(tester, 'story-date-month-12');
      await tap(tester, 'story-date-ok');
      expect('$picked', '2024-12-29');
    });
  });

  group('the form', () {
    late FakeLibrarySession session;
    late ProjectsState state;
    late ProjectSheets sheets;
    late _Host host;
    late List<String> opened;

    Future<void> boot(
      WidgetTester tester,
      String name, {
      Size size = const Size(400, 900),
      String main = '"[[Tides]]"',
      String book = '',
    }) async {
      setSurfaceSize(tester, size);
      session = FakeLibrarySession();
      addTearDown(() async {
        sheets.dispose();
        state.dispose();
        await session.close();
        await session.dispose();
      });
      await session.open('/library', create: true);
      await ensureProjectType(session, AppStrings.novelType);
      Future<void> write(String name, String content) =>
          session.createNote(parentPath: '', name: name, content: content);
      await write(
        'Orsa',
        '---\ntype: project\nproject: ${AppStrings.novelType}\n'
            'calendar: $main\n---\n',
      );
      await write('Tides', _tides);
      await write('Nets', _nets);
      await write('Arrival', '---\ntype: scene\nwhen: 12-02-20 08:00\n---\n');
      await write('The lamp', '---\ntype: scene\nwhen: 12-03-02\n---\n');
      // A book of the series, dated by its calendar (#1602).
      final _ = await session.ensureFolder('Book');
      await session.createNote(
        parentPath: 'Book',
        name: 'Book',
        content:
            '---\ntype: project\nproject: ${AppStrings.novelType}\n'
            'part_of: "[[Orsa]]"\n$book---\n',
      );
      await session.createNote(
        parentPath: 'Book',
        name: 'Storm',
        content: '---\ntype: scene\nwhen: 13-02-19\n---\n',
      );
      state = ProjectsState(session);
      opened = [];
      sheets = ProjectSheets(
        state: state,
        pickLink: (_, _, _) async => null,
        make: (_, _, _, title) async => '$title.md',
        linkTo: (path) async => '[[${path.replaceAll('.md', '')}]]',
        openNote: opened.add,
      );
      await state.refresh();
      host = _Host(
        session,
        '$name.md',
        await session.ops!.readNote('$name.md'),
        sheets,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                host.changed = () => setState(() {});
                return StoryCalendarBody(text: host.text, host: host);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<String> read(String name) => session.ops!.readNote('$name.md');

    testWidgets('a month renamed or added touches no date', (tester) async {
      await boot(tester, 'Tides');
      await tap(tester, 'story-month-1');
      await tester.enterText(key('story-month-name'), 'Gale');
      await tap(tester, 'story-month-ok');
      expect(key('story-dates-moved'), findsNothing);
      await tap(tester, 'story-month-add');
      await tester.enterText(key('story-month-name'), 'Mist');
      await tap(tester, 'story-month-ok');
      expect(key('story-dates-moved'), findsNothing);
      expect(
        host.text,
        contains('months: [Sowing 30, Gale 20, Frost 30, Mist 30]'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a shorter month says which dates it moves, and asks', (
      tester,
    ) async {
      await boot(tester, 'Tides');
      Future<void> shorten() async {
        await tap(tester, 'story-month-1');
        await tester.enterText(key('story-month-days'), '12');
        await tap(tester, 'story-month-ok');
        expect(key('story-dates-moved'), findsOneWidget);
        expect(find.text('12-02-20 08:00 → 12-02-12 08:00'), findsOneWidget);
        expect(find.text('13-02-19 → 13-02-12'), findsOneWidget);
        expect(find.text('The lamp'), findsNothing);
      }

      await shorten();
      await tester.tap(find.text(AppStrings.actionCancel));
      await tester.pumpAndSettle();
      expect(host.text, _tides);
      await shorten();
      await tap(tester, 'story-dates-leave');
      expect(host.text, contains('Wind 12'));
      expect(await read('Arrival'), contains('when: 12-02-20 08:00\n'));
      host.applyEdit(_tides);
      await tester.pumpAndSettle();
      await shorten();
      await tap(tester, 'story-dates-move');
      expect(await read('Arrival'), contains('when: 12-02-12 08:00\n'));
      expect(await read('Book/Storm'), contains('when: 13-02-12\n'));
      expect(await read('The lamp'), contains('when: 12-03-02\n'));
    });

    testWidgets('a month takes no plus in its name, which would not be read', (
      tester,
    ) async {
      await boot(tester, 'Tides');
      await tap(tester, 'story-month-0');
      await tester.enterText(key('story-month-name'), 'Frost+Thaw');
      await tap(tester, 'story-month-ok');
      expect(host.text, contains('months: [FrostThaw 30,'));
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('a month is given its leap days', (tester) async {
      await boot(tester, 'Tides');
      await tap(tester, 'story-month-0');
      await tester.enterText(key('story-month-leap'), '1');
      await tester.enterText(key('story-month-every'), '4/6');
      await tester.pump();
      final ok = tester.widget<FilledButton>(key('story-month-ok'));
      expect(ok.onPressed, isNull);
      await tester.enterText(key('story-month-every'), '4');
      await tester.pump();
      await tap(tester, 'story-month-ok');
      expect(host.text, contains('Sowing 30 +1 every 4'));
      expect(find.text('30 +1'), findsOneWidget);
    });

    testWidgets('a month taken out moves the ones after it', (tester) async {
      await boot(tester, 'Tides', size: const Size(1200, 900));
      await tap(tester, 'story-month-menu-0');
      bool can(String name) =>
          tester.widget<PopupMenuItem<Object?>>(key(name)).enabled;
      expect((can('story-month-up'), can('story-month-down')), (false, true));
      await tap(tester, 'story-month-delete');
      await tap(tester, 'story-dates-move');
      expect(await read('Arrival'), contains('when: 12-01-20 08:00\n'));
      expect(await read('The lamp'), contains('when: 12-02-02\n'));
    });

    testWidgets('another calendar changes no note, and a shared day says '
        'where it starts', (tester) async {
      await boot(tester, 'Nets');
      expect(find.textContaining('20 Wind 12 after'), findsOneWidget);
      await tap(tester, 'story-month-0');
      await tester.enterText(key('story-month-days'), '5');
      await tap(tester, 'story-month-ok');
      expect(key('story-dates-moved'), findsNothing);
      expect(host.text, contains('Heron 5'));

      // The second of Eel is the first of Frost.
      await tap(tester, 'story-shared-day');
      await tester.enterText(key('story-date-year'), '12');
      await tester.pump();
      await tap(tester, 'story-date-month');
      await tap(tester, 'story-date-month-3');
      await tap(tester, 'story-date-day-1');
      await tap(tester, 'story-date-ok');
      await tester.enterText(key('story-date-year'), '1');
      await tester.pump();
      await tap(tester, 'story-date-month');
      await tap(tester, 'story-date-month-2');
      await tap(tester, 'story-date-day-2');
      await tap(tester, 'story-date-ok');
      expect(host.text, contains('day_one: 12-02-15\n'));
      expect(await read('Arrival'), contains('when: 12-02-20 08:00\n'));
    });

    testWidgets('made the main one, it can keep the days as they are', (
      tester,
    ) async {
      await boot(tester, 'Nets');
      final before = ProjectCalendars(
        main: StoryCalendar.read(_tides, path: 'Tides.md', name: ''),
        others: [StoryCalendar.read(_nets, path: 'Nets.md', name: '')],
      );
      final same = before.inCalendar(
        const StoryDate(12, 3, 2),
        before.others.single,
      );
      await tap(tester, 'story-make-main');
      await tap(tester, 'story-dates-move');
      expect(await read('Orsa'), contains('calendar: "[[Nets]]"\n'));
      expect(await read('The lamp'), contains('when: $same\n'));
      // The book has no calendar of its own: its dates are the series'.
      final storm = before.inCalendar(
        const StoryDate(13, 2, 19),
        before.others.single,
      );
      expect(await read('Book/Storm'), contains('when: $storm\n'));
      expect(host.text, contains('day_one:\n'));
      await session.ops!.saveNote('Nets.md', host.text);
      await state.refresh();
      final now = await state.calendarsOf(state.projects.of('Orsa.md')!);
      expect(now.named, 'Nets.md');
      // The old one is read from it, and says the day the note said.
      expect('${now.inCalendar(same!, now.others.single)}', '12-03-02');
    });

    for (final own in ['Tides', 'Nets']) {
      testWidgets('made the main one, a book that names $own keeps its dates', (
        tester,
      ) async {
        await boot(tester, 'Nets', book: 'calendar: "[[$own]]"\n');
        await tap(tester, 'story-make-main');
        expect(find.textContaining('Storm'), findsNothing);
        await tap(tester, 'story-dates-move');
        expect(await read('Orsa'), contains('calendar: "[[Nets]]"\n'));
        expect(await read('Book/Storm'), contains('when: 13-02-19\n'));
      });
    }

    testWidgets('the calendars of the project lead to one another', (
      tester,
    ) async {
      await boot(tester, 'Tides');
      await tester.scrollUntilVisible(
        key('story-calendar-new'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Nets'));
      expect(opened, ['Nets.md']);
      await tap(tester, 'story-calendar-new');
      await tester.enterText(find.byType(TextField), 'Moons');
      await tester.tap(find.text(AppStrings.actionOk));
      await tester.pumpAndSettle();
      expect(opened.last, 'Moons.md');
    });
  });
}
