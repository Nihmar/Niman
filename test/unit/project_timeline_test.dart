// #1596: what a timeline is before it is drawn — the order of its days, the
// scenes told out of it, and where a card dropped somewhere goes.
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/projects/timeline_lanes.dart';
import 'package:niman/src/ui/projects/timeline/timeline_layout.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

const _card = Size(94, 70);

void main() {
  late FakeLibrarySession session;
  late ProjectsState state;

  Future<ProjectTimeline> timeline(Map<String, String> notes) async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    await ensureProjectType(session, AppStrings.novelType);
    for (final MapEntry(key: name, value: content) in {
      'Tides': '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
      ...notes,
    }.entries) {
      await session.createNote(parentPath: '', name: name, content: content);
    }
    state = ProjectsState(session);
    await state.refresh();
    addTearDown(() async {
      state.dispose();
      await session.close();
      await session.dispose();
    });
    return await readTimeline(state, state.projects.of('Tides.md')!);
  }

  /// The timeline of the project [of] a type of the library's own: the notes,
  /// with their folders, are all there is.
  Future<ProjectTimeline> ofLibrary(
    String of,
    List<(String folder, String name, String text)> notes,
  ) async {
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    for (final folder in {for (final (folder, _, _) in notes) folder}) {
      if (folder.isEmpty) continue;
      final _ = await session.ensureFolder(folder);
    }
    for (final (folder, name, text) in notes) {
      await session.createNote(parentPath: folder, name: name, content: text);
    }
    state = ProjectsState(session);
    addTearDown(state.dispose);
    await state.refresh();
    return await readTimeline(state, state.projects.of(of)!);
  }

  String kind(String type, String fields) =>
      '---\nniman:\n  fields:\n$fields\ntype: $type\n---\n';

  String scene(String when) => '---\ntype: scene\nwhen: $when\n---\n';

  test(
    'in the order they happen; one day is in the order of the book',
    () async {
      final read = await timeline({
        'Book':
            '---\ntype: manuscript\n---\n\n## One\n\n- [[B]]\n- [[A]]\n'
            '- [[Late]]\n- [[Then]]\n- [[Gone]]\n',
        'A': scene('12-02-03'),
        'B': scene('12-02-03'),
        'Then': scene('10-01-01'),
        'Late': scene('12-02-03 21:00'),
        'Nowhere': scene('12-02-31'),
        'Never': '---\ntype: scene\n---\n',
        'Ilde': '---\ntype: character\n---\n',
      });
      expect(
        [for (final item in read.dated) item.note.name],
        ['Then', 'B', 'A', 'Late'],
      );
      // A day the calendar does not have is still to be dated.
      expect(
        [for (final item in read.undated) item.note.name],
        ['Never', 'Nowhere'],
      );
      // The one gone is still a line of the book.
      expect(read.told, hasLength(5));
      expect(read.told.last.note, isNull);
      expect(read.outOfOrder, {'Then.md'});
    },
  );

  test('a prologue from after is one out of order, not all the rest', () async {
    final read = await timeline({
      'Book':
          '---\ntype: manuscript\n---\n\n## One\n\n- [[End]]\n- [[A]]\n'
          '- [[B]]\n- [[C]]\n',
      'End': scene('20-01-01'),
      'A': scene('12-01-01'),
      'B': scene('12-01-01'),
      'C': scene('12-03-01'),
    });
    expect(read.outOfOrder, {'End.md'});
  });

  group('laid out', () {
    late ProjectTimeline read;

    setUp(() async {
      read = await timeline({
        'Book':
            '---\ntype: manuscript\n---\n\n## One\n\n- [[A]]\n- [[B]]\n\n'
            '## Empty\n\n## Two\n\n- [[C]]\n',
        'A': scene('12-01-01'),
        'B': scene('12-01-01'),
        'C': scene('12-01-11'),
        'War': '---\ntype: event\nwhen: 12-01-02\nuntil: 12-01-11\n---\n',
      });
    });

    test('compact: a column a day, its cards one under the other', () {
      final days = ChronologyLayout.compact(
        read.dated,
        card: _card,
        band: (_) => '12',
      );
      expect(days.spots, const [
        Offset.zero,
        Offset(0, 76),
        Offset(100, 0),
        Offset(200, 0),
      ]);
      expect(days.bands.single.width, 294);
      expect(days.bars.single.width, 194);
      final first = days.columns.first;
      expect(days.dayAt(10), (from: first, to: first));
      // Nothing is between two days in a row: the nearer.
      expect(days.dayAt(55), (from: first + 1, to: first + 1));
      expect(days.dayAt(150), (from: first + 1, to: first + 10));
      expect(days.dayAt(-60), (from: first - 2, to: first));
      expect(days.dayAt(290), (from: first + 10, to: first + 12));
    });

    test('to scale: as far as the days are', () {
      final days = ChronologyLayout.toScale(
        read.dated,
        card: _card,
        perDay: 20,
        band: (_) => '12',
      );
      expect(days.spots, const [
        Offset.zero,
        Offset(0, 76),
        Offset(20, 152),
        Offset(200, 0),
      ]);
      expect(days.dayAt(101)!.from, read.dated.first.day! + 5);
    });

    test('the book: where a scene dropped goes, with its own place out', () {
      final plot = PlotLayout.of(read, card: _card);
      expect(plot.spots, [0, 100, 300]);
      expect(plot.chapters[1].x, 200);
      final first = read.told.first.line;
      expect(plot.spotAt(10), (chapter: 0, index: 0));
      expect(plot.spotAt(80), (chapter: 0, index: 1));
      expect(plot.spotAt(180, moved: first), (chapter: 0, index: 1));
      expect(plot.spotAt(240), (chapter: 1, index: 0));
      expect(plot.spotAt(900), (chapter: 2, index: 1));
      final text = read.manuscript!.manuscript.board.render();
      expect(
        withSceneAt(text, plot.spotAt(180, moved: first)!, moved: first),
        contains('## One\n\n- [[B]]\n- [[A]]\n'),
      );
      expect(
        Manuscript.of(withSceneAt(text, plot.spotAt(240)!, link: '[[D]]'))
            .chapters[1]
            .scenes
            .single
            .text,
        '[[D]]',
      );
    });
  });

  // #1597: who is where.
  test('a row for each character, with the scenes its sheet lists', () async {
    final read = await timeline({
      'Ilde': '---\ntype: character\n---\n',
      'Teo': '---\ntype: character\n---\n',
      'Extra': '---\ntype: character\n---\n',
      'Harbour': '---\ntype: place\n---\n',
      'One':
          '---\ntype: scene\nwhen: 12-01-01\npov: "[[Ilde]]"\n'
          'characters: ["[[Teo]]", "[[Ilde]]"]\nplace: "[[Harbour]]"\n---\n',
      'Two':
          '---\ntype: scene\nwhen: 12-01-01 09:00\npov: "[[Teo]]"\n'
          'place: "[[Harbour]]"\n---\n',
      'Three':
          '---\ntype: scene\nwhen: 12-01-01 10:00\n'
          'characters: ["[[Teo]]"]\n---\n',
      'Empty': '---\ntype: scene\nwhen: 12-01-02\n---\n',
      'Storm': '---\ntype: event\nwhen: 12-01-03\n---\n',
    });
    final kinds = laneKindsOf(read);
    expect(
      [for (final kind in kinds) (kind.type, kind.many)],
      [('character', true), ('place', false)],
    );
    Future<TimelineLanes> lanes(LaneKind kind) async => await readLanes(
      read,
      kind,
      await state.notesOf(read.project),
      (await session.linkSource)!,
    );
    final people = await lanes(kinds.first);
    List<String> names(Iterable<TimelineItem> items) => [
      for (final item in items) item.note.name,
    ];
    expect(
      [for (final lane in people.lanes) lane.note?.name],
      ['Teo', 'Ilde', null],
    );
    expect(names(people.lanes[0].items), ['One', 'Two', 'Three']);
    expect(names(people.lanes[0].leads), ['Two']);
    expect(names(people.lanes[1].leads), ['One']);
    expect(names(people.lanes[2].items), ['Empty']);
    expect(names(people.crossing), ['Storm']);
    expect(people.all, hasLength(3));
    final scenes = await state.scenesByNoteOf(read.project);
    expect(scenes['Teo.md'], hasLength(3));
    // Two scenes with their times are one after the other.
    expect(
      [
        for (final (lane, (a, b)) in people.clashes)
          (lane.note!.name, a.note.name, b.note.name),
      ],
      [('Teo', 'One', 'Two')],
    );
    // A place can have two scenes at once.
    final places = await lanes(kinds.last);
    expect(names(places.lanes.first.items), ['One', 'Two']);
    expect(places.clashes, isEmpty);
  });

  test('a Manuscript whose notes only have a day they are due tells no '
      'story', () async {
    const templates = 'Templates/$projectTypesFolder/Tesi';
    const due = '    entro: {type: date, show: timeline}';
    final read = await ofLibrary('Venti.md', [
      (templates, 'Tesi', '---\ntype: project\n---\n'),
      (templates, 'Manoscritto', '---\ntype: manuscript\n---\n'),
      (templates, 'Bozza', kind('scene', due)),
      ('', 'Venti', '---\ntype: project\nproject: Tesi\n---\n'),
      (
        '',
        'Libro',
        '---\ntype: manuscript\n---\n\n## Uno\n\n- [[A]]\n- [[B]]\n',
      ),
      ('', 'A', '---\ntype: scene\nentro: 2027-03-01\n---\n'),
      ('', 'B', '---\ntype: scene\nentro: 2027-02-01\n---\n'),
    ]);
    expect(read.story, isFalse);
    expect(read.manuscript, isNull);
    expect(read.told, isEmpty);
    expect(read.outOfOrder, isEmpty);
    expect([for (final item in read.dated) item.note.name], ['B', 'A']);
  });

  test('a type with no Manuscript has no scenes and no events: the first date '
      'of a kind is the day it happens (#1603)', () async {
    const templates = 'Templates/$projectTypesFolder/Corso';
    final read = await ofLibrary('Fisica.md', [
      (templates, 'Corso', '---\ntype: project\n---\n'),
      (
        templates,
        'Lezione',
        kind(
          'lezione',
          '    quando: {label: Quando, type: date, show: timeline}\n'
              '    temi: {label: Temi, links: tema}\n'
              // One that comes after another is no row of it (#1604).
              '    segue: {label: Segue, link: lezione}',
        ),
      ),
      (
        templates,
        'Compito',
        kind('compito', '    entro: {type: date, show: timeline}'),
      ),
      (templates, 'Tema', kind('tema', '    capito: {type: yes-no}')),
      ('', 'Fisica', '---\ntype: project\nproject: Corso\n---\n'),
      ('', 'Moto', '---\ntype: tema\n---\n'),
      (
        '',
        'Prima',
        '---\ntype: lezione\nquando: 2026-10-05\ntemi: "[[Moto]]"\n---\n',
      ),
      ('', 'Seconda', '---\ntype: lezione\nquando: 2026-10-12\n---\n'),
      ('', 'Esercizi', '---\ntype: compito\nentro: 2026-10-08\n---\n'),
      ('', 'Relazione', '---\ntype: compito\n---\n'),
    ]);
    expect(read.story, isFalse);
    expect(
      [for (final item in read.dated) item.note.name],
      ['Prima', 'Esercizi', 'Seconda'],
    );
    expect(read.dated.where(read.isEvent), isEmpty);
    expect([for (final item in read.undated) item.note.name], ['Relazione']);
    expect(read.names['lezione'], 'Lezione');

    final kinds = laneKindsOf(read);
    expect([for (final it in kinds) it.label], ['Temi']);
    final lanes = await readLanes(
      read,
      kinds.single,
      read.notes,
      (await session.linkSource)!,
    );
    expect(lanes.crossing, isEmpty);
    expect(
      [
        for (final lane in lanes.lanes)
          [lane.note?.name, for (final item in lane.items) item.note.name],
      ],
      [
        ['Moto', 'Prima'],
        [null, 'Esercizi', 'Seconda'],
      ],
    );

    // What names a topic, by kind: a name, a day, the notes.
    final naming = await state.namingOf(read.project, 'Moto.md');
    expect(naming.single.heading, 'Lezione');
    expect(naming.single.day, 'quando');
    expect(naming.single.notes.single.name, 'Prima');
    expect((await state.happeningTo(read.project))['Moto.md'], [
      ('Lezione', 1),
    ]);
  });

  test('a place is named by its scenes, its events and who lives there, each '
      'kind under what its folder is called, or its template', () async {
    final read = await timeline({
      'Port': '---\ntype: place\nplace: "[[Port]]"\n---\n',
      'Fog': '---\ntype: scene\nwhen: 12-01-01\nplace: "[[Port]]"\n---\n',
      'Storm': '---\ntype: event\nplace: "[[Port]]"\n---\n',
      'Ilde': '---\ntype: character\nhome: "[[Port]]"\n---\n',
      'Book': '---\ntype: manuscript\nabout: "[[Port]]"\n---\n- [[Fog]]\n',
    });
    final naming = await state.namingOf(read.project, 'Port.md');
    expect(
      {for (final it in naming) it.heading: it.notes.single.name},
      {
        AppStrings.novelScenes: 'Fog',
        AppStrings.novelCharacters: 'Ilde',
        AppStrings.novelEvent: 'Storm',
      },
    );
    // Who lives there is no day of the story.
    expect((await state.happeningTo(read.project))['Port.md'], [
      (AppStrings.novelScenes, 1),
      (AppStrings.novelEvent, 1),
    ]);
  });
}
