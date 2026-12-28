// #1596: the timeline of a project — what happens above, the book below; a
// scene dragged above changes one property of its note, dragged below one line
// of the Manuscript, and either is undone; and the same from a phone's list.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/timeline/timeline_body.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

const _book =
    '---\ntype: manuscript\n---\n\n## Low water\n\n- [[Fog]]\n- [[Lamp]]\n\n'
    '## High water\n\n- [[Return]]\n';

void main() {
  late FakeLibrarySession session;
  late ProjectsState state;
  late List<String> opened;

  Finder key(String name) => find.byKey(Key(name));

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    await ensureProjectType(session, AppStrings.novelType);
    final notes = {
      'Tides': '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
      'Book': _book,
      'Fog': '---\ntype: scene\nwhen: 0312-08-18\n---\n',
      'Lamp': '---\ntype: scene\nwhen: 0312-08-22 07:00\n---\n',
      'Return': '---\ntype: scene\nwhen: 0312-08-10 21:30\n---\n',
      'Loose': '---\ntype: scene\n---\n',
      'Ilde': '---\ntype: character\n---\n',
      'Teo': '---\ntype: character\n---\n',
      'War': '---\ntype: event\nwhen: 0312-08-15\nuntil: 0312-08-19\n---\n',
    };
    for (final MapEntry(key: name, value: content) in notes.entries) {
      await session.createNote(parentPath: '', name: name, content: content);
    }
    opened = [];
  });

  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Future<void> show(
    WidgetTester tester,
    Size size, {
    String path = 'Tides.md',
  }) async {
    setSurfaceSize(tester, size);
    // Made here, for its turns to be the test's.
    state = ProjectsState(session);
    addTearDown(state.dispose);
    await state.refresh();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TimelineBody(
            path: path,
            sheets: ProjectSheets(
              state: state,
              pickLink: (_, _, _) async => null,
              make: (_, _, _, title) async => '$title.md',
              linkTo: (path) async => '[[${path.replaceAll('.md', '')}]]',
              openNote: opened.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // A mouse drags at once; a finger holds first.
  const desktop = TargetPlatformVariant({TargetPlatform.linux});

  Future<String> read(String name) => session.ops!.readNote('$name.md');

  /// Drags the middle of [from] to [to], as a mouse or a handle does.
  Future<void> drag(WidgetTester tester, Finder from, Offset to) async {
    final start = tester.getCenter(from);
    final gesture = await tester.startGesture(
      start,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    for (var step = 1; step <= 5; step++) {
      await gesture.moveTo(Offset.lerp(start, to, step / 5)!);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('a day dragged above changes only that note, and is undone', (
    tester,
  ) async {
    await show(tester, const Size(1400, 800));
    // As it happens: the scene told last is the first, and says so.
    expect(
      tester.getCenter(key('timeline-day-Return.md#when')).dx,
      lessThan(tester.getCenter(key('timeline-day-War.md#when')).dx),
    );
    expect(key('timeline-bar-War.md#when'), findsOneWidget);
    final told = await read('Book');
    await drag(
      tester,
      key('timeline-day-Return.md#when'),
      tester.getCenter(key('timeline-day-Fog.md#when')),
    );
    // The day it was dropped on, at the time it had.
    expect(await read('Return'), contains('when: 312-08-18 21:30\n'));
    expect(await read('Book'), told);
    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect(await read('Return'), contains('when: 0312-08-10 21:30\n'));
  }, variant: desktop);

  testWidgets('a day of a book with a calendar of its own is written back by '
      'that one (#1602)', (tester) async {
    for (final MapEntry(key: name, value: content) in {
      'Salt':
          '---\ntype: project\nproject: ${AppStrings.novelType}\n'
          'part_of: "[[Tides]]"\ncalendar: Own\n---\n',
      'Own':
          '---\ntype: story-calendar\nmonths:\n  - All 100\n'
          'day_one: 312-08-01\n---\n',
      'Storm': '---\ntype: scene\nwhen: 1-01-16\n---\n',
    }.entries) {
      final _ = await session.ensureFolder('Salt');
      await session.createNote(
        parentPath: 'Salt',
        name: name,
        content: content,
      );
    }
    await show(tester, const Size(1400, 800));
    final storm = key('timeline-day-Salt/Storm.md#when');
    expect(
      tester.getCenter(storm).dx,
      greaterThan(tester.getCenter(key('timeline-day-War.md#when')).dx),
    );
    await drag(
      tester,
      storm,
      tester.getCenter(key('timeline-day-Fog.md#when')),
    );
    expect(
      await session.ops!.readNote('Salt/Storm.md'),
      contains('when: 1-01-18\n'),
    );
    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect(
      await session.ops!.readNote('Salt/Storm.md'),
      contains('when: 1-01-16\n'),
    );
    await tester.tap(storm);
    await tester.pumpAndSettle();
    expect(find.text('Salt'), findsOneWidget);
  }, variant: desktop);

  testWidgets('dropped between two days it asks which one', (tester) async {
    await show(tester, const Size(1400, 800));
    final fog = tester.getCenter(key('timeline-day-Fog.md#when'));
    final lamp = tester.getCenter(key('timeline-day-Lamp.md#when'));
    await drag(
      tester,
      key('timeline-undated-Loose.md'),
      Offset((fog.dx + lamp.dx) / 2, fog.dy),
    );
    expect(await read('Loose'), isNot(contains('when')));
    await tester.tap(key('story-date-ok'));
    await tester.pumpAndSettle();
    expect(await read('Loose'), contains('when: 312-08-19\n'));
    expect(key('timeline-undated-Loose.md'), findsNothing);
  }, variant: desktop);

  testWidgets('a scene dragged below moves its line of the Manuscript alone', (
    tester,
  ) async {
    await show(tester, const Size(1400, 800));
    final note = await read('Return');
    // The left half of the second: before it.
    await drag(
      tester,
      key('timeline-told-3'),
      tester.getCenter(key('timeline-told-2')) - const Offset(20, 0),
    );
    expect(
      await read('Book'),
      _book
          .replaceFirst('- [[Return]]\n', '')
          .replaceFirst('- [[Lamp]]', '- [[Return]]\n- [[Lamp]]'),
    );
    expect(await read('Return'), note);
    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect(await read('Book'), _book);
    // One in no chapter goes in the book; an event does not.
    await drag(
      tester,
      key('timeline-undated-Loose.md'),
      tester.getCenter(key('timeline-told-3')) + const Offset(30, 0),
    );
    expect(await read('Book'), '$_book- [[Loose]]\n');
    final book = await read('Book');
    await drag(
      tester,
      key('timeline-day-War.md#when'),
      tester.getCenter(key('timeline-told-1')),
    );
    expect(await read('Book'), book);
  }, variant: desktop);

  testWidgets('everything a drag does is in the panel too', (tester) async {
    await show(tester, const Size(1400, 800));
    await tester.tap(key('timeline-told-3'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.manuscriptChapter), findsOneWidget);
    await tester.tap(key('timeline-earlier'));
    await tester.pumpAndSettle();
    // Out of its chapter, to the end of the one before.
    expect(await read('Book'), contains('- [[Lamp]]\n- [[Return]]\n'));
    await tester.tap(key('timeline-clear-date'));
    await tester.pumpAndSettle();
    expect(await read('Return'), isNot(contains('312')));
    expect(key('timeline-undated-Return.md'), findsOneWidget);
    await tester.tap(key('timeline-open'));
    expect(opened, ['Return.md']);

    // To scale the days keep their distances, and it can be made larger.
    double between() =>
        tester.getTopLeft(key('timeline-day-Lamp.md#when')).dx -
        tester.getTopLeft(key('timeline-day-War.md#when')).dx;
    await tester.tap(find.text(AppStrings.timelineToScale));
    await tester.pumpAndSettle();
    final fog =
        tester.getTopLeft(key('timeline-day-Fog.md#when')).dx -
        tester.getTopLeft(key('timeline-day-War.md#when')).dx;
    expect(between() / fog, moreOrLessEquals(7 / 3, epsilon: 0.01));
    // Up to a day as wide as a card, and one step back from there shows.
    setSurfaceSize(tester, const Size(900, 800));
    await tester.pumpAndSettle();
    Future<void> zoom(String way) async {
      await tester.tap(key('timeline-zoom-$way'));
      await tester.pumpAndSettle();
    }

    bool more() =>
        tester.widget<IconButton>(key('timeline-zoom-in')).onPressed != null;
    expect(more(), isTrue);
    for (var press = 0; press < 20 && more(); press++) {
      await zoom('in');
    }
    expect(more(), isFalse);
    await zoom('out');
    expect(more(), isTrue);
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('on a phone one list at a time, moved by its handle', (
    tester,
  ) async {
    await show(tester, const Size(380, 800));
    expect(tester.takeException(), isNull);
    Finder handle(String row) => find.descendant(
      of: key(row),
      matching: find.byIcon(Icons.drag_indicator),
    );
    // Under the scenes with a day: between its day and none it takes the last.
    await drag(
      tester,
      handle('timeline-row-Loose.md#when'),
      tester.getCenter(handle('timeline-row-War.md#when')) +
          const Offset(0, 40),
    );
    expect(key('story-date-ok'), findsOneWidget);
    await tester.tap(key('story-date-ok'));
    await tester.pumpAndSettle();
    expect(await read('Loose'), contains('when: 312-08-16\n'));

    await tester.tap(find.text(AppStrings.timelinePlot));
    await tester.pumpAndSettle();
    await drag(
      tester,
      handle('timeline-row-told-3'),
      tester.getCenter(handle('timeline-row-told-1')) - const Offset(0, 10),
    );
    expect(await read('Book'), contains('- [[Return]]\n- [[Fog]]\n'));

    // The sheet has the rest, and closes once it is done.
    await tester.tap(key('timeline-row-told-1'));
    await tester.pumpAndSettle();
    expect(key('timeline-details'), findsOneWidget);
    await tester.tap(key('timeline-clear-date'));
    await tester.pumpAndSettle();
    expect(key('timeline-details'), findsNothing);
    expect(await read('Return'), isNot(contains('312')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone a day that cannot be read outlives a move among '
      'those with none', (tester) async {
    await session.ops!.saveNote(
      'Loose.md',
      '---\ntype: scene\nwhen: late spring\n---\n',
    );
    await session.createNote(
      parentPath: '',
      name: 'Zero',
      content: '---\ntype: scene\n---\n',
    );
    await show(tester, const Size(380, 800));
    Finder handle(String row) => find.descendant(
      of: key(row),
      matching: find.byIcon(Icons.drag_indicator),
    );
    await drag(
      tester,
      handle('timeline-row-Loose.md#when'),
      tester.getCenter(handle('timeline-row-Zero.md#when')) +
          const Offset(0, 40),
    );
    expect(await read('Loose'), contains('when: late spring\n'));
    // One with a day loses it there.
    await drag(
      tester,
      handle('timeline-row-Fog.md#when'),
      tester.getCenter(handle('timeline-row-Zero.md#when')) +
          const Offset(0, 40),
    );
    expect(await read('Fog'), isNot(contains('0312')));
  });

  group('by who is in it', () {
    setUp(() async {
      Future<void> put(String name, String fields) => session.ops!.saveNote(
        '$name.md',
        '---\ntype: scene\nwhen: 0312-08-18\n$fields\n---\n',
      );
      await put('Fog', 'pov: "[[Ilde]]"');
      await put('Lamp', 'pov: "[[Teo]]"\ncharacters: ["[[Ilde]]"]');
    });

    testWidgets('a row each; two scenes at once are told apart by a time', (
      tester,
    ) async {
      await show(tester, const Size(1400, 800));
      await tester.tap(find.text(AppStrings.novelCharacters));
      await tester.pumpAndSettle();
      expect(find.text('Ilde'), findsOneWidget);
      expect(key('timeline-clash-Ilde.md-Lamp.md'), findsOneWidget);
      // The war is for everyone.
      expect(key('timeline-lane-0-War.md#when'), findsOneWidget);
      expect(key('timeline-lane-1-Fog.md#when'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(AppStrings.timelineSetTime));
      await tester.pumpAndSettle();
      await tester.enterText(key('story-date-time'), '9:00');
      await tester.pump();
      await tester.tap(key('story-date-ok'));
      await tester.pumpAndSettle();
      expect(await read('Lamp'), contains('when: 312-08-18 09:00\n'));
      // One of the two still says no time.
      expect(find.text(AppStrings.timelineSetTime), findsOneWidget);
      await tester.tap(find.text(AppStrings.timelineSetTime));
      await tester.pumpAndSettle();
      await tester.enterText(key('story-date-time'), '7:00');
      await tester.pump();
      await tester.tap(key('story-date-ok'));
      await tester.pumpAndSettle();
      expect(await read('Fog'), contains('when: 312-08-18 07:00\n'));
      expect(find.text(AppStrings.timelineSetTime), findsNothing);
    }, variant: desktop);

    testWidgets('the rows chosen are kept in the project note', (tester) async {
      await show(tester, const Size(1400, 800));
      await tester.tap(find.text(AppStrings.novelCharacters));
      await tester.pumpAndSettle();
      await tester.tap(key('timeline-rows'));
      await tester.pumpAndSettle();
      await tester.tap(key('timeline-row-pick-Ilde.md'));
      await tester.pump();
      await tester.tap(key('timeline-rows-ok'));
      await tester.pumpAndSettle();
      expect(await read('Tides'), contains('lanes: ["[[Teo]]"]\n'));
      expect(find.text('Ilde'), findsNothing);
      expect(find.text('Teo'), findsOneWidget);
      await tester.tap(key('timeline-rows'));
      await tester.pumpAndSettle();
      await tester.tap(key('timeline-rows-all'));
      await tester.pumpAndSettle();
      expect(await read('Tides'), isNot(contains('lanes')));
      expect(find.text('Ilde'), findsOneWidget);
    }, variant: desktop);

    testWidgets('on a phone one of them at a time', (tester) async {
      await show(tester, const Size(380, 800));
      await tester.ensureVisible(find.text(AppStrings.novelCharacters));
      await tester.tap(find.text(AppStrings.novelCharacters));
      await tester.pumpAndSettle();
      expect(find.text('Ilde'), findsOneWidget);
      expect(key('timeline-row-Fog.md#when'), findsOneWidget);
      expect(find.textContaining(AppStrings.timelineTwice), findsNWidgets(2));
      await tester.tap(key('timeline-lane'));
      await tester.pumpAndSettle();
      await tester.tap(key('timeline-lane-Teo.md'));
      await tester.pumpAndSettle();
      expect(key('timeline-row-Fog.md#when'), findsNothing);
      expect(key('timeline-row-Lamp.md#when'), findsOneWidget);
      expect(find.textContaining(AppStrings.timelineTwice), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('with nobody to have a row there is no menu of them', (
    tester,
  ) async {
    final type = AppStrings.novelType;
    final plan = await planNewProject(session, folder: 'Orsa', type: type);
    final path = await makeProject(session, plan, type: type);
    await session.createNote(
      parentPath: 'Orsa',
      name: 'Alone',
      content: '---\ntype: scene\nwhen: 312-08-18\n---\n',
    );
    for (final (size, menu) in [
      (const Size(380, 800), 'timeline-lane'),
      (const Size(1400, 800), 'timeline-rows'),
    ]) {
      await show(tester, size, path: path);
      await tester.ensureVisible(find.text(AppStrings.novelCharacters));
      await tester.tap(find.text(AppStrings.novelCharacters));
      await tester.pumpAndSettle();
      expect(key(menu), findsNothing);
      // The scene that names nobody is there all the same.
      expect(find.text('Alone'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a course has one order, its own words, and a row for each '
      'topic (#1603)', (tester) async {
    final type = AppStrings.courseType;
    final plan = await planNewProject(session, folder: 'Physics', type: type);
    final path = await makeProject(session, plan, type: type);
    for (final MapEntry(key: name, value: text) in {
      'Motion': 'topic',
      'One': 'lesson\nwhen: 2026-10-05\ntopics: "[[Motion]]"',
      'Essay': 'assignment\ndue: 2026-10-09\ntopics: "[[Motion]]"',
      'Two': 'lesson\nwhen: 2026-10-12',
      'Later': 'lesson',
    }.entries) {
      await session.createNote(
        parentPath: 'Physics',
        name: name,
        content: '---\ntype: $text\n---\n',
      );
    }
    await show(tester, const Size(1400, 800), path: path);
    expect(find.text(AppStrings.timelineChronology), findsOneWidget);
    expect(find.text(AppStrings.timelineBoth), findsNothing);
    expect(find.text(AppStrings.timelineOutOfOrder), findsNothing);
    expect(find.text(AppStrings.novelEvent), findsNothing);
    expect(find.text('Essay · ${AppStrings.courseDue}'), findsOneWidget);
    expect(key('timeline-undated-Physics/Later.md'), findsOneWidget);

    await tester.tap(find.text(AppStrings.courseTopics));
    await tester.pumpAndSettle();
    expect(key('timeline-lane-0-Physics/One.md#when'), findsOneWidget);
    expect(key('timeline-lane-0-Physics/Essay.md#due'), findsOneWidget);
    // In a row of its own, for it is on no topic.
    expect(key('timeline-lane-1-Physics/Two.md#when'), findsOneWidget);

    await show(tester, const Size(390, 780), path: path);
    expect(find.text(AppStrings.courseLesson), findsWidgets);
  }, variant: desktop);
}
