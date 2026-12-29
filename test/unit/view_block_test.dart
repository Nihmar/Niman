// #1599: a `view` block — what its lines ask, what the index answers, and the
// page it is printed on.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/todo/todo_block_error.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/export_view_blocks.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
import 'package:niman/src/views/view_draft.dart';
import 'package:niman/src/views/view_find.dart';
import 'package:niman/src/views/view_reader.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/indexed_library.dart';

String _scene(String when, String status, {String? pov}) =>
    '---\ntype: scene\nwhen: $when\nstatus: $status\n'
    '${pov == null ? '' : 'pov: "[[$pov]]"\n'}---\n';

void main() {
  group('its lines', () {
    test('ask the question', () {
      final block = ViewBlock.parse(
        ' find: type:scene -status:done\n\nSHOW: Cards\n'
        'fields: title, when , pov\ngroup: status\nsort: -words\n'
        'limit: 12\nin: library\n',
      );
      expect(block.errors, isEmpty);
      expect(block.find, 'type:scene -status:done');
      expect(block.show, ViewShow.cards);
      expect(block.fields, ['title', 'when', 'pov']);
      expect(block.group, 'status');
      expect(block.sort, '-words');
      expect(block.limit, 12);
      expect(block.place, 'library');
      expect(ViewBlock.parse('').fields, ['title']);
      expect(ViewBlock.parse('show: columns').group, 'status');
    });

    test('that cannot be read are told, with the nearest key', () {
      final block = ViewBlock.parse(
        'field: title\nshow: list\nlimit: 0\nsort: when, words\n'
        'nonsense\nin:\nlimit: 3\nlimit: 4',
      );
      expect(
        [for (final it in block.errors) (it.line, it.kind)],
        [
          (1, TodoBlockErrorKind.unknownKey),
          (2, TodoBlockErrorKind.badValue),
          (3, TodoBlockErrorKind.badValue),
          (4, TodoBlockErrorKind.badValue),
          (5, TodoBlockErrorKind.noColon),
          (6, TodoBlockErrorKind.missingValue),
          (8, TodoBlockErrorKind.repeatedKey),
        ],
      );
      expect(block.errors.first.suggestion, 'fields');
      expect(block.errors[1].expected, contains('columns'));
    });

    test('of a block that shows the project ask nothing (#1600)', () {
      expect(ViewBlock.parse('show: timeline\nlimit: 9').errors, isEmpty);
      final block = ViewBlock.parse('find: fog\nshow: checks\nsort: when');
      expect(
        [for (final it in block.errors) (it.line, it.key)],
        [(1, 'find'), (3, 'sort')],
      );
    });
  });

  group('made in a form', () {
    test('is written a line for each thing said', () {
      final draft = ViewDraft.read(
        'show: cards\nfield: title\nLIMIT: 12\nfind: type:scene\n'
        'limit: 0\nwidth: Half',
      );
      expect(draft.block.half, isTrue);
      expect(
        draft.source,
        'find: type:scene\nshow: cards\nlimit: 12\nwidth: Half',
      );
      expect(
        draft.set('show', null).set('limit', ' ').set('sort', '-words').source,
        'find: type:scene\nsort: -words\nwidth: Half',
      );
      // A part of a project asks nothing; the question waits.
      final part = draft.set('show', 'checks');
      expect(part.source, 'show: checks\nlimit: 12\nwidth: Half');
      expect(ViewBlock.parse(part.source).errors, isEmpty);
      expect(part.set('show', 'cards').source, draft.source);
      expect(ViewBlock.parse('width: wide').errors.single.key, 'width');
      expect(ViewBlock.parse('').half, isFalse);
    });

    test('takes its query apart, and puts it together again', () {
      const keys = {'status', 'pov', 'rating'};
      ViewFind read(String find) => ViewFind.read(find, fieldKeys: keys);

      final scenes = read(
        'type:scene -status:done pov:"Ada ""A"" Byron" rating:>=4 #work fog',
      );
      expect(scenes.kinds, ['scene']);
      expect(scenes.conditions, [
        (key: 'status', test: ViewTest.differs, value: 'done'),
        (key: 'pov', test: ViewTest.equals, value: 'Ada "A" Byron'),
      ]);
      expect(scenes.rest, 'rating:>=4 #work fog');
      expect(
        scenes.text(keys),
        'type:scene -status:done pov:"Ada ""A"" Byron" rating:>=4 #work fog',
      );

      final two = read('type:place OR type:event -mood=');
      expect(two.kinds, ['place', 'event']);
      expect(two.conditions.single.test, ViewTest.lacks);

      // A property no note has yet, one that only is there, and one that is a
      // word of the search are all said so that they are read back.
      const made = ViewFind(
        kinds: ['two words'],
        conditions: [
          (key: 'mood', test: ViewTest.equals, value: 'low tide'),
          (key: 'pov', test: ViewTest.lacks, value: ''),
          (key: 'in', test: ViewTest.differs, value: 'x'),
          (key: 'rating', test: ViewTest.equals, value: '>4'),
          (key: 'status', test: ViewTest.equals, value: ' '),
          (key: 'status', test: ViewTest.has, value: ''),
        ],
        rest: 'a OR b',
      );
      final back = read(made.text(keys));
      expect(back.kinds, made.kinds);
      expect(back.conditions, [
        for (final it in made.conditions)
          if (it.value != ' ') it,
      ]);
      expect(back.rest, 'a OR b');

      // What would not mean the same is left as it is written.
      for (final find in ['fog OR status:done', 'status:a OR pov:b']) {
        expect(read(find).conditions, isEmpty, reason: find);
        expect(read(find).rest, find);
      }
      expect(read('').text(keys), '');
    });
  });

  group('the panels of an Overview (#1600)', () {
    const note =
        '---\ntype: project\n---\n\nHello.\n\n# Now\n\n```view\n'
        'show: checks\nwidth: half\n```\n```mermaid\n## not a title\n```\n'
        '```view\nfind: a\nwidth: half\n```\n\n~~~todo\n~~~\nEnd\n';

    test('are its blocks, with their titles, and the text between', () {
      final all = OverviewPanels.of(note);
      expect(all.head, '---\ntype: project\n---\n');
      expect(
        [for (final it in all.panels) it.title],
        ['', 'Now', '', '', '', ''],
      );
      expect(
        [for (final it in all.panels) it.fence?.language],
        [null, 'view', null, 'view', 'todo', null],
      );
      expect(all.panels[2].text, '```mermaid\n## not a title\n```');
      expect(all.body.split('\n')[all.panels[3].start], '```view');
      expect(
        [for (final row in OverviewPanels.rows(all.panels)) row.length],
        [1, 1, 1, 1, 1, 1],
      );
      expect(
        OverviewPanels.rows([all.panels[1], all.panels[3], all.panels[4]]),
        [hasLength(2), hasLength(1)],
      );
      // What is not touched is written as it was.
      final same = all.withPanels(all.panels);
      expect(OverviewPanels.of(same).withPanels(all.panels), same);
      expect(
        all.standard,
        '---\ntype: project\n---\n\nHello.\n\n'
        '```mermaid\n## not a title\n```\n\nEnd\n',
      );
      expect(OverviewPanels.of('').withPanels(const []), '');
    });

    test('the one of two alike that was pressed is the one that changes', () {
      const view = '```view\nshow: timeline\n```';
      const note = '$view\n\n$view\n';
      final second = OverviewPanels.of(note).panels[1];
      String? changed(String now) =>
          OverviewPanels.of(now).withView(second, 1, 'show: counts');
      expect(changed(note), '$view\n\n```view\nshow: counts\n```\n');
      // It moved, and it went.
      expect(changed('$view\n\nText.\n'), startsWith('```view\nshow: counts'));
      expect(changed('Text.\n'), isNull);
    });

    test('are made wide, titled and changed one at a time', () {
      final panel = OverviewPanels.of(note).panels[1];
      expect(panel.half, isTrue);
      expect(
        panel.sized(half: false).text,
        '# Now\n\n```view\nshow: checks\n```',
      );
      expect(panel.titled('').withSource('').text, '```view\n```');
      expect(
        OverviewPanel.of('```view\n```')
            .titled('A')
            .withSource('limit: 2')
            .text,
        '## A\n\n```view\nlimit: 2\n```',
      );
      // A wrong line is not lost for a width.
      final wrong = OverviewPanel.view('feilds: a');
      expect(wrong.sized(half: true).text, wrong.text);
    });
  });

  group('its answer', () {
    late FakeLibrarySession session;
    late ViewReader reader;
    late IndexedLibrary index;

    setUp(() async {
      session = FakeLibrarySession();
      await session.open('/library', create: true);
      await ensureProjectType(session, AppStrings.novelType);
      Future<void> note(String folder, String name, String text) async {
        final _ = await session.ensureFolder(folder);
        await session.createNote(parentPath: folder, name: name, content: text);
      }

      final project =
          '---\ntype: project\nproject: ${AppStrings.novelType}\n'
          '---\n';
      await note('Tides', 'Tides', project);
      await note('Tides', 'Fog', _scene('312-08-17', 'Draft', pov: 'Ilde'));
      await note('Tides', 'Lamp', _scene('305-01-02', 'Idea', pov: 'Teo'));
      await note('Tides', 'Salt', _scene('312-08-17 21:00', 'odd'));
      await note('Tides', 'Never', '---\ntype: scene\n---\n');
      await note(
        'Tides',
        'Ilde',
        '---\ntype: character\nportrait: ilde.png\n---\n',
      );
      // A project inside it, and a note of none.
      await note('Tides/Second', 'Second', project);
      await note('Tides/Second', 'Theirs', _scene('1-01-01', 'Idea'));
      await note('Elsewhere', 'Alone', _scene('2-01-01', 'Idea'));
      index = IndexedLibrary(session);
      await index.reindex(words: {'Tides/Fog.md': 1200, 'Tides/Lamp.md': 40});
      final state = ProjectsState(session);
      await state.refresh();
      reader = ViewReader(state);
      addTearDown(() async {
        state.dispose();
        await session.close();
        await session.dispose();
        await index.db.close();
      });
    });

    Future<ViewAnswer> ask(
      String source, {
      String from = 'Tides/Tides.md',
    }) async => (await reader.read(from, source))!;

    List<String> names(ViewAnswer answer) => [
      for (final row in answer.rows) row.title,
    ];

    test('is of the project it is in, in the words of its type', () async {
      final answer = await ask(
        'find: type:scene -status:idea\nfields: title, when, pov, words, odd\n'
        'sort: when',
      );
      expect(names(answer), ['Fog', 'Salt', 'Never']);
      expect(answer.labels.sublist(1), [
        AppStrings.novelWhen,
        AppStrings.novelPov,
        AppStrings.manuscriptWords,
        'odd',
      ]);
      expect(
        [for (final cell in answer.rows.first.cells) cell.text],
        ['Fog', 'August 17, 312', 'Ilde', '1200', ''],
      );
      expect(answer.head, '${AppStrings.novelScene} · not idea · 3');
    });

    test(
      'is headed in words, also by a field with or without a value (#1604)',
      () async {
        final without = await ask('find: type:scene -pov =');
        expect(names(without), unorderedEquals(['Salt', 'Never']));
        expect(
          without.head,
          '${AppStrings.novelScene} · '
          '${AppStrings.viewWithout(AppStrings.novelPov)} · 2',
        );
        final set = await ask('find: type:scene pov =');
        expect(
          set.head,
          '${AppStrings.novelScene} · '
          '${AppStrings.viewWith(AppStrings.novelPov)} · 2',
        );
      },
    );

    test('is of the library or a folder when it says so', () async {
      const scenes = 'find: type:scene\nsort: when\n';
      expect(names(await ask('${scenes}in: library')), [
        'Theirs',
        'Alone',
        'Lamp',
        'Fog',
        'Salt',
        'Never',
      ]);
      expect(names(await ask('${scenes}in: Tides/Second/')), ['Theirs']);
      expect(names(await ask('${scenes}in: tides')), contains('Theirs'));
      // Outside of a project it is the library's; never the templates.
      expect(
        names(await ask(scenes, from: 'Elsewhere/Alone.md')),
        hasLength(6),
      );
      // Everything there is, newest first.
      expect((await ask('sort: -modified\nlimit: 2')).head, 'Notes · 2+');
    });

    test(
      'comes in groups: the choices of the type, the others, none',
      () async {
        final table = await ask('find: type:scene\ngroup: status');
        expect(
          [for (final group in table.groups) (group.name, group.count)],
          [('Idea', 1), ('Draft', 1), ('odd', 1), ('', 1)],
        );
        final board = await ask('find: type:scene\nshow: columns');
        expect([for (final group in board.groups) group.name].take(3), [
          '',
          AppStrings.novelIdea,
          AppStrings.novelDraft,
        ]);
        expect(board.groups.any((group) => group.count == 0), isTrue);
        final counts = await ask('find: type:scene\nshow: counts\ngroup: pov');
        expect(
          [for (final group in counts.groups) (group.name, group.count)],
          [('Ilde', 1), ('Teo', 1), ('', 2)],
        );
        expect(
          counts.head,
          '${AppStrings.novelScene} · ${AppStrings.novelPov}',
        );
      },
    );

    test('has the fields no note writes, and their order (#1600)', () async {
      await session.createNote(
        parentPath: 'Tides',
        name: 'Book',
        content:
            '---\ntype: manuscript\n---\n\n## Low water\n\n- [[Lamp]]\n'
            '- [[Fog]]\n',
      );
      await session.saveNote(
        'Tides/Fog.md',
        '${_scene('312-08-17', 'Draft', pov: 'Ilde')}\nShe *comes*.\n\nMore.',
      );
      await index.reindex();
      await reader.state.refresh();
      final scenes = await ask(
        'find: type:scene\nfields: title, chapter, text\nsort: chapter',
      );
      expect(names(scenes).take(2), ['Lamp', 'Fog']);
      expect(names(scenes), hasLength(4));
      expect(
        [for (final cell in scenes.rows[1].cells) cell.text],
        ['Fog', 'Low water · 2', 'She comes.'],
      );
      expect(scenes.labels[1], AppStrings.manuscriptChapter);
      final who = await ask(
        'find: type:character\nfields: title, scenes\nsort: -scenes\nlimit: 1',
      );
      expect(
        [for (final cell in who.rows.single.cells) cell.text],
        ['Ilde', '1'],
      );
    });

    test(
      'shows the project it is in, and none outside of one (#1600)',
      () async {
        final days = await ask('show: timeline\nlimit: 2');
        expect(days.head, '${AppStrings.timelineTitle} · 2+');
        expect(
          [for (final row in days.rows) row.cells.last.text],
          ['Lamp', 'Fog'],
        );
        final checks = await ask('show: checks\nin: Tides');
        expect(checks.overview!.alone, isEmpty);
        final words = await ask('show: progress');
        expect(words.overview!.words, 1240);
        expect(words.isEmpty, isFalse);
        final none = await ask('show: progress', from: 'Elsewhere/Alone.md');
        expect(none.noProject, isTrue);
        expect(none.head, AppStrings.manuscriptWords);
        expect(printedView(none).empty, AppStrings.viewNoProject);
        expect(printedView(words).groups.single.rows.single, [
          (text: AppStrings.wordCount(1240), picture: null),
        ]);
        expect(printedView(days).labels, hasLength(2));
      },
    );

    test('shows a picture as one', () async {
      final cards = await ask(
        'find: type:character\nshow: cards\nfields: portrait, role',
      );
      final cell = cards.rows.single.cells.first;
      expect(cell.picture, 'ilde.png');
      final png = Uint8List.fromList([1, 2, 3]);
      final printed = printedView(cards, pictures: {cell: png});
      expect(printed.pictures, [png]);
      expect(printed.toHtml(), contains('src="data:image/png;base64,AQID"'));
      expect(printedView(cards).toHtml(), isNot(contains('<img')));
    });

    test('is kept for the next time it is drawn', () async {
      expect(reader.last('Tides/Tides.md', 'find: fog'), isNull);
      final answer = await ask('find: fog');
      expect(names(answer), ['Fog']);
      expect(reader.last('Tides/Tides.md', 'find: fog'), same(answer));
    });

    test('is printed in the place of the block', () async {
      const note =
          '```view\nfind: type:scene\ngroup: status\n'
          'fields: title, pov\n```\n\n'
          '```view\nfind: type:scene\nshow: counts\n```\n\n'
          '```view\nfind: nothing-like-it\n```\n\n```view\nshaw: table\n```\n';
      final sources = ExportSources.fenceSources(note);
      expect(sources, hasLength(4));
      final printed = await exportViewBlocks(
        reader,
        sources,
        notePath: 'Tides/Tides.md',
      );
      final html = NoteHtml(
        NoteHtmlSource(text: note, title: 't', fences: printed),
      ).body();
      expect(html, contains('<th colspan="2">Draft · 1</th>'));
      expect(html, contains('<tr><td>Fog</td><td>Ilde</td></tr>'));
      expect(html, contains('<tr><td>Draft</td><td>1</td></tr>'));
      expect(html, contains(AppStrings.homeSearchEmpty));
      expect(html, contains('todo-failed'));
      expect(html, isNot(contains('find:')));
      expect(printed.keys.first, fenceKey(sources.first));
    });
  });

  group('the Overview of a type the app brings', () {
    tearDown(() => AppLanguages.choice = AppLanguage.system);

    /// What each block of the project note of a new [type] answers, in every
    /// language, [notes] being in the project: the titles, or what it counts.
    /// The properties of a note are written over those its template gives it.
    Future<void> expectOverview(
      String Function() type,
      Map<String, String> Function() notes,
      List<List<String>> Function() answers,
    ) async {
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        final session = FakeLibrarySession();
        await session.open('/library', create: true);
        final plan = await planNewProject(
          session,
          folder: 'Mine',
          type: type(),
        );
        expect(plan.folders, hasLength(4), reason: language.name);
        final path = await makeProject(session, plan, type: type());
        final templates = {
          for (final it in await projectTemplates(session, type())) it.type: it,
        };
        for (final MapEntry(key: name, value: text) in notes().entries) {
          final [kind, ...values] = text.split('\n');
          final template = await session.readNote(templates[kind]!.path);
          var note = removeFrontmatterKey(template, 'niman');
          for (final value in values) {
            final colon = value.indexOf(': ');
            note = setFrontmatterKey(
              note,
              value.substring(0, colon),
              value.substring(colon + 2),
            );
          }
          await session.createNote(
            parentPath: 'Mine',
            name: name,
            content: note,
          );
        }
        final index = IndexedLibrary(session);
        await index.reindex();
        final state = ProjectsState(session);
        await state.refresh();
        final reader = ViewReader(state);
        final blocks = [
          for (final fence in RegExp(
            r'```view\n(.*?)```',
            dotAll: true,
          ).allMatches(await session.readNote(path)))
            fence[1]!,
        ];
        expect([
          for (final it in blocks) ...ViewBlock.parse(it).errors,
        ], isEmpty);
        final read = [
          for (final block in blocks) (await reader.read(path, block))!,
        ];
        expect(
          [
            for (final answer in read)
              [
                for (final row in answer.rows) row.title,
                if (answer.block.show == ViewShow.counts)
                  for (final count in answer.groups)
                    '${count.name}: ${count.count}',
              ],
          ],
          answers(),
          reason: language.name,
        );
        // Headed in words, never in the search's own grammar.
        expect(
          [for (final answer in read) answer.head],
          everyElement(isNot(matches(RegExp('[:=*]')))),
          reason: language.name,
        );
        state.dispose();
        await session.close();
        await session.dispose();
        await index.db.close();
      }
    }

    test(
      'of a course (#1603)',
      () => expectOverview(
        () => AppStrings.courseType,
        () => {
          'One':
              'lesson\nwhen: 2026-10-05\n'
              'status: "${AppStrings.courseReviewed}"',
          'Two':
              'lesson\nwhen: 2026-10-12\n'
              'status: "${AppStrings.courseAttended}"',
          'Essay': 'assignment\ndue: 2026-11-20',
          'Sheet': 'assignment\ndue: 2026-10-30',
          'Past': 'assignment\nstatus: "${AppStrings.courseHandedIn}"',
        },
        () => [
          [
            '${AppStrings.courseAttended}: 1',
            '${AppStrings.courseReviewed}: 1',
          ],
          ['Sheet', 'Essay'],
          ['One', 'Two'],
          ['Two'],
        ],
      ),
    );

    test(
      'of a research (#1604)',
      () => expectOverview(
        () => AppStrings.researchType,
        () => {
          'Why': 'question',
          'How': 'question\nstatus: "${AppStrings.researchPartly}"',
          'Reed': 'source\nquestions: ["[[How]]"]',
          'Shaw':
              'source\nagainst: ["[[How]]"]\n'
              'status: "${AppStrings.researchRead}"',
          'First':
              'experiment\nwhen: 2026-10-05\nquestions: ["[[How]]"]\n'
              'status: "${AppStrings.kanbanColumnDoing}"',
          'Second': 'experiment',
          'Paper': 'draft\ndue: 2026-12-01',
          'Poster': 'draft\ndue: 2026-11-01',
        },
        () => [
          ['How', 'Why'],
          ['First'],
          ['Poster', 'Paper'],
          ['${AppStrings.researchToRead}: 1', '${AppStrings.researchRead}: 1'],
          ['Shaw'],
          ['Second'],
        ],
      ),
    );

    test(
      'of a thesis',
      () => expectOverview(
        () => AppStrings.thesisType,
        () => {
          'How': 'question\nstatus: "${AppStrings.researchPartly}"',
          'Reed': 'source\nquestions: ["[[How]]"]',
          'First':
              'experiment\nwhen: 2026-10-05\nquestions: ["[[How]]"]\n'
              'status: "${AppStrings.kanbanColumnDoing}"',
          'Method': 'scene\ndue: 2026-12-01',
          'Preface': 'scene\ndue: 2026-11-01',
        },
        () => [
          <String>[],
          <String>[],
          ['How'],
          ['First'],
          ['Preface', 'Method'],
          ['${AppStrings.researchToRead}: 1'],
          <String>[],
          <String>[],
          <String>[],
        ],
      ),
    );

    test(
      'of a software (#1604)',
      () => expectOverview(
        () => AppStrings.softwareType,
        () => {
          'v1':
              'version\nwhen: 2026-10-05\n'
              'status: "${AppStrings.softwareReleased}"',
          'v2': 'version\nwhen: 2026-12-05',
          'Search': 'work\nversion: "[[v2]]"',
          'Crash':
              'problem\nversion: "[[v1]]"\n'
              'severity: "${AppStrings.softwareSevere}"',
          'Slow': 'problem\nstatus: "${AppStrings.softwareSolved}"',
          'Markdown':
              'decision\nwhy: Any program reads it\n'
              'status: "${AppStrings.softwareInForce}"',
          'Rust': 'decision',
        },
        () => [
          ['v2', 'v1'],
          ['Search'],
          ['Crash'],
          ['Markdown'],
          ['Rust'],
        ],
      ),
    );
  });
}
