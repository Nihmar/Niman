// #1599: a `view` block — what its lines ask, what the index answers, and the
// page it is printed on.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/todo/todo_block_error.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/export_view_blocks.dart';
import 'package:niman/src/views/view_answer.dart';
import 'package:niman/src/views/view_block.dart';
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
          AppStrings.wordCount(1240),
        ]);
        expect(printedView(days).labels, hasLength(2));
      },
    );

    test('shows a picture as one', () async {
      final cards = await ask(
        'find: type:character\nshow: cards\nfields: portrait, role',
      );
      expect(cards.rows.single.cells.first.picture, 'ilde.png');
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

  test('the Overview of a course is what its own note asks (#1603)', () async {
    addTearDown(() => AppLanguages.choice = AppLanguage.system);
    for (final language in AppLanguages.supported) {
      AppLanguages.choice = language;
      final session = FakeLibrarySession();
      await session.open('/library', create: true);
      final type = AppStrings.courseType;
      final plan = await planNewProject(session, folder: 'Physics', type: type);
      expect(plan.folders, hasLength(4), reason: language.name);
      final path = await makeProject(session, plan, type: type);
      for (final MapEntry(key: name, value: text) in {
        'One':
            'lesson\nwhen: 2026-10-05\nstatus: "${AppStrings.courseReviewed}"',
        'Two':
            'lesson\nwhen: 2026-10-12\nstatus: "${AppStrings.courseAttended}"',
        'Essay': 'assignment\ndue: 2026-11-20',
        'Sheet': 'assignment\ndue: 2026-10-30',
        'Past': 'assignment\nstatus: "${AppStrings.courseHandedIn}"',
      }.entries) {
        await session.createNote(
          parentPath: 'Physics',
          name: name,
          content: '---\ntype: $text\n---\n',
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
      expect([for (final it in blocks) ...ViewBlock.parse(it).errors], isEmpty);
      expect(
        [
          for (final block in blocks.skip(1))
            [
              for (final row in (await reader.read(path, block))!.rows)
                row.title,
            ],
        ],
        [
          ['Sheet', 'Essay'],
          ['One', 'Two'],
          ['Two'],
        ],
        reason: language.name,
      );
      state.dispose();
      await session.close();
      await session.dispose();
      await index.db.close();
    }
  });
}
