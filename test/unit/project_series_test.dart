// #1602: projects that are part of another — what a book has from its series,
// what the series has of its books, and what is no series.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/projects/timeline_lanes.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;
  late ProjectsState state;

  Future<void> library(Map<String, String> notes) async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    await ensureProjectType(session, AppStrings.novelType);
    for (final MapEntry(key: path, value: content) in notes.entries) {
      final cut = path.lastIndexOf('/');
      final _ = await session.ensureFolder(path.substring(0, cut));
      await session.createNote(
        parentPath: path.substring(0, cut),
        name: path.substring(cut + 1),
        content: content,
      );
    }
    state = ProjectsState(session);
    await state.refresh();
    addTearDown(() async {
      state.dispose();
      await session.close();
      await session.dispose();
    });
  }

  Project project(String name) =>
      state.projects.all.firstWhere((project) => project.name == name);

  String note(String more, {bool novel = true}) =>
      '---\ntype: project\n'
      '${novel ? 'project: ${AppStrings.novelType}\n' : ''}$more---\n';

  const months = 'months:\n  - Sowing 40\n  - Reaping 40\n';

  /// A series with a character, a place, an event and a calendar; two books in
  /// it, one of them with dates of its own; and one that has nothing to do
  /// with it.
  Map<String, String> cycle() => {
    'Cycle/Cycle': note('calendar: "[[Tides reckoning]]"\n'),
    'Cycle/Tides reckoning': '---\ntype: story-calendar\n$months---\n',
    'Cycle/Ilde': '---\ntype: character\n---\n',
    'Cycle/Oste': '---\ntype: character\n---\n',
    'Cycle/Harbour': '---\ntype: place\n---\n',
    'Cycle/The war': '---\ntype: event\nwhen: 12-01-39\n---\n',
    'Cycle/A plan': '---\ntype: event\n---\n',
    'Cycle/Draft': '---\ntype: scene\npov: "[[Ilde]]"\n---\n',
    // Its own folder is elsewhere: the link says it, not the place.
    'Books/Tides/Tides': note('part_of: "[[Cycle]]"\ngoal: 100\n'),
    'Books/Tides/Book':
        '---\ntype: manuscript\n---\n\n## One\n\n- [[Late]]\n- [[Fog]]\n',
    'Books/Tides/Fog':
        '---\ntype: scene\nwhen: 12-01-38\npov: "[[Ilde]]"\n---\nTwo words\n',
    'Books/Tides/Late': '---\ntype: scene\nwhen: 12-02-40\n---\nOne\n',
    'Books/Tides/Teo': '---\ntype: character\n---\n',
    'Cycle/Salt/Salt': note('part_of: cycle\n'),
    'Cycle/Salt/Storm':
        '---\ntype: scene\nwhen: 13-02-01\n'
        'characters: ["[[Ilde]]", "[[Teo]]"]\n---\nThree more words\n',
    'Other/Other': note(''),
    'Other/Away': '---\ntype: scene\npov: "[[Ilde]]"\n---\n',
  };

  test('a book is offered what its series has, and has no copy', () async {
    await library(cycle());
    final tides = project('Tides');
    expect(state.series.of(tides), project('Cycle'));
    expect(state.series.of(project('Salt')), project('Cycle'));
    expect([
      for (final note in await state.notesOf(tides)) note.name,
    ], unorderedEquals(['Tides', 'Book', 'Fog', 'Late', 'Teo']));
    expect(
      [for (final note in await state.sharedWith(tides)) note.name],
      unorderedEquals([
        'Tides reckoning',
        'Ilde',
        'Oste',
        'Harbour',
        'The war',
        'A plan',
      ]),
    );
    expect(await state.sharedWith(project('Other')), isEmpty);
    expect(await state.sharedWith(project('Cycle')), isEmpty);
    expect(state.bookOf(tides, 'Cycle/Ilde.md'), 'Cycle');
    expect(state.bookOf(tides, 'Books/Tides/Teo.md'), isNull);
  });

  test('a character of the series is in the scenes of every book', () async {
    await library(cycle());
    Future<List<String>> scenes(String name, String path) async => [
      for (final group in await state.namingOf(project(name), path))
        for (final note in group.notes) note.name,
    ];
    expect(await scenes('Cycle', 'Cycle/Ilde.md'), ['Draft', 'Storm', 'Fog']);
    expect(await scenes('Tides', 'Cycle/Ilde.md'), ['Fog']);
  });

  test('the calendar of the series counts the days of its books', () async {
    await library({
      ...cycle(),
      'Cycle/Salt/Salt': note('part_of: "[[Cycle]]"\ncalendar: Own\n'),
      'Cycle/Salt/Own': '---\ntype: story-calendar\nmonths:\n  - All 9\n---\n',
    });
    final tides = await state.calendarsOf(project('Tides'));
    expect(tides.main.name, 'Tides reckoning');
    expect(tides.named, 'Cycle/Tides reckoning.md');
    final salt = await state.calendarsOf(project('Salt'));
    expect(salt.main.name, 'Own');
    // It says no day it has in common with the series'.
    expect(salt.others, isEmpty);
    final read = await readTimeline(state, project('Cycle'));
    expect([
      for (final item in read.undated) item.note.name,
    ], containsAll(<String>['A plan', 'Storm']));
  });

  test('its timeline has all the books, and each has its events', () async {
    await library(cycle());
    final read = await readTimeline(state, project('Cycle'));
    expect(
      [for (final item in read.dated) (item.note.name, item.book?.name)],
      [
        ('Fog', 'Tides'),
        ('The war', null),
        ('Late', 'Tides'),
        ('Storm', 'Salt'),
      ],
    );
    // Told out of the order of their own book.
    expect(read.outOfOrder, {'Books/Tides/Late.md'});
    final lanes = await readLanes(
      read,
      laneKindsOf(read).firstWhere((kind) => kind.type == 'character'),
      read.notes,
      (await session.linkSource)!,
    );
    expect(
      {
        for (final lane in lanes.all)
          lane.note!.name: [for (final item in lane.items) item.note.name],
      },
      {
        'Ilde': ['Fog', 'Storm'],
        'Teo': ['Storm'],
        'Oste': <String>[],
      },
    );

    final book = await readTimeline(state, project('Tides'));
    expect(
      [for (final item in book.dated) item.note.name],
      ['Fog', 'The war', 'Late'],
    );
    // What the series has still to date is for the series to say.
    expect(book.undated, isEmpty);
  });

  test('the Overview of the series has its books and their words', () async {
    await library(cycle());
    Future<ProjectOverview> read(String name) =>
        readProjectOverview(state, project(name));
    final tides = await read('Tides');
    final salt = await read('Salt');
    final cycled = await read('Cycle');
    expect(tides.words, greaterThan(0));
    expect(
      [for (final part in cycled.parts) (part.project.name, part.words)],
      [('Salt', salt.words), ('Tides', tides.words)],
    );
    expect([for (final part in cycled.parts) part.goal], [null, 100]);
    expect(cycled.words, tides.words + salt.words);
    expect(tides.whole, project('Cycle'));
    // The ones of the series its scenes name, and all of its own.
    expect(
      [for (final it in tides.characters) (it.note.name, it.scenes)],
      [('Ilde', 1), ('Teo', 0)],
    );
    expect([for (final note in tides.alone) note.name], ['Teo']);
    expect([for (final note in cycled.alone) note.name], ['Oste']);
  });

  test('the books are in the order the series says, then by name', () async {
    await library({
      'S/S': note(
        'parts: ["[[Two]]", "[[Nowhere]]", "[[Other]]", "[[One]]"]\n',
      ),
      'One/One': note('part_of: "[[S]]"\n'),
      'Two/Two': note('part_of: "[[S]]"\n'),
      'Book 10/Book 10': note('part_of: "[[S]]"\n'),
      'Book 9/Book 9': note('part_of: "[[S]]"\n'),
      'Other/Other': note(''),
    });
    final series = project('S');
    expect(
      [for (final it in state.series.partsOf(series)) it.name],
      // One the order names is not a book for that.
      ['Two', 'One', 'Book 9', 'Book 10'],
    );
    final read = await readProjectOverview(state, series);
    expect([for (final part in read.parts) part.project.name].first, 'Two');
    // A series is not offered what is part of it, nor itself.
    expect(
      [
        for (final it in state.series.offeredTo(series, state.projects.all))
          it.name,
      ],
      ['Other'],
    );
    expect(
      [
        for (final it in state.series.offeredTo(
          project('One'),
          state.projects.all,
        ))
          it.name,
      ],
      ['Book 9', 'Book 10', 'Other', 'S', 'Two'],
    );
  });

  test('a loop is part of nothing, and says so', () async {
    await library({
      'A/A': note('part_of: "[[B]]"\n'),
      'B/B': note('part_of: "[[A]]"\n'),
      'C/C': note('part_of: "[[A]]"\n'),
      'D/D': note('part_of: "[[D]]"\n'),
      'E/E': note('part_of: "[[Nowhere]]"\n'),
      'F/F': note('part_of: ["[[C]]", "[[E]]"]\n'),
      'G/G': note('part_of:\n'),
    });
    expect(
      {
        for (final project in state.projects.all)
          project.name: state.series.of(project)?.name,
      },
      {
        'A': null,
        'B': null,
        'C': 'A',
        'D': null,
        'E': null,
        'F': 'C',
        'G': null,
      },
    );
    expect([
      for (final project in state.projects.all)
        if (state.series.isMisplaced(project)) project.name,
    ], unorderedEquals(['A', 'B', 'D', 'E']));
    expect(
      [for (final it in state.series.wholesOf(project('F'))) it.name],
      ['C', 'A'],
    );
    expect(
      [for (final it in state.series.withParts(project('A'))) it.name],
      ['A', 'C', 'F'],
    );
    final read = await readProjectOverview(state, project('D'));
    expect(
      [for (final check in read.checks) check.says],
      [AppStrings.overviewMisplaced],
    );
  });
}
