// #1589: the project note, the project types and the fields they declare. A
// note's project is the nearest folder up its path that holds one, its fields
// are what the type's template says under `niman: fields:`, and a library with
// no project, or with the switch off, has none of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_fields_reader.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/templates/checker.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

String _template(String fields, {String type = 'character'}) =>
    '---\nniman:\n  fields:\n$fields\ntype: $type\n---\n';

void main() {
  group('the project of a note', () {
    final projects = LibraryProjects(const [
      Project(notePath: 'P/Series/Series.md', type: 'Novel'),
      Project(notePath: 'P/Series/Book/Book.md', type: 'Novel'),
      Project(notePath: 'P/Series/Book/Other.md'),
      Project(notePath: 'Templates/Projects/Novel/Novel.md', type: 'Novel'),
    ], templateFolder: 'Templates');

    test('is the nearest folder up its path that holds one', () {
      expect(projects.of('P/Series/World/Orsa.md')?.name, 'Series');
      expect(projects.of('P/Series/Book/Scenes/One.md')?.name, 'Book');
      expect(projects.of('P/Series/Book')?.name, 'Book');
      expect(projects.of('P/Series/Bookish/One.md')?.name, 'Series');
      expect(projects.of('P/Elsewhere.md'), isNull);
    });

    test('is never among the templates', () {
      expect(projects.of('Templates/Projects/Novel/Scene.md'), isNull);
    });

    test('is the library itself for a project note at its root', () {
      final root = LibraryProjects(const [
        Project(notePath: 'Thesis.md'),
      ], templateFolder: 'Templates');
      expect(root.of('Notes/One.md')?.folder, '');
      expect(root.of('One.md')?.name, 'Thesis');
    });

    test('and the projects are listed one inside another', () {
      expect(
        [
          for (final (:project, :depth) in projects.nested)
            '$depth ${project.name}',
        ],
        ['0 Series', '1 Book'],
      );
      final root = LibraryProjects(const [
        Project(notePath: 'A/A.md'),
        Project(notePath: 'Thesis.md'),
      ], templateFolder: '');
      expect(
        [
          for (final (:project, :depth) in root.nested)
            '$depth ${project.name}',
        ],
        ['0 Thesis', '1 A'],
      );
    });
  });

  group('the fields of a template', () {
    test('are read with their kinds, in the order they are written', () {
      final read = readProjectFields(
        _template(
          '    role:\n      label: Role\n      choice: [ally, "a, b"]\n'
          '      show: [list, Timeline]\n'
          '    age:\n      type: number\n'
          '    born:\n      type: story-date\n'
          '    home:\n      link: Place\n'
          '    ties:\n      links: character\n'
          '    see:\n      link:\n'
          '    wants:\n',
        ),
      );
      expect(read.type, 'character');
      expect(read.usable, isTrue);
      expect(
        [for (final f in read.fields) (f.key, f.label, f.kind, f.linksTo)],
        [
          ('role', 'Role', ProjectFieldKind.choice, null),
          ('age', 'age', ProjectFieldKind.number, null),
          ('born', 'born', ProjectFieldKind.storyDate, null),
          ('home', 'home', ProjectFieldKind.link, 'place'),
          ('ties', 'ties', ProjectFieldKind.links, 'character'),
          ('see', 'see', ProjectFieldKind.link, null),
          ('wants', 'wants', ProjectFieldKind.text, null),
        ],
      );
      expect(read.fields.first.choices, ['ally', 'a, b']);
      expect(read.fields.first.show, {'list', 'timeline'});
    });

    test('a template that declares none has none, and no fault', () {
      final read = readProjectFields('---\ntype: scene\n---\n');
      expect(read.fields, isEmpty);
      expect(read.mistakes, isEmpty);
      expect(read.error, isNull);
      expect(read.usable, isFalse);
    });

    test('a mistake is marked by the checker where it is written', () {
      final source = _template(
        '    age:\n      type: numbr\n'
        '    role:\n      choise: [a, b]\n'
        '    home: place\n'
        '    status:\n      choice: idea\n',
      );
      final errors = checkTemplateSyntax(source);
      expect(
        [
          for (final e in errors)
            (e.problem, source.substring(e.offset, e.end), e.suggestion),
        ],
        [
          (TemplateProblem.fieldKind, 'numbr', 'number'),
          (TemplateProblem.fieldSetting, 'choise', 'choice'),
          (TemplateProblem.fieldEmpty, 'home', null),
          (TemplateProblem.fieldChoice, 'idea', null),
        ],
      );
      expect(readProjectFields(source).usable, isFalse);
    });
  });

  group('{{project}}', () {
    const source =
        '---\nniman:\n  folder: "{{project}}/Scenes"\n---\nin {{project}}\n';

    test('is the folder of the project', () {
      const context = TemplateContext(project: 'P/Book');
      expect(
        readTemplateDirectives(source, context: context).folder,
        'P/Book/Scenes',
      );
      expect(
        renderTemplate(source, title: 'x', context: context),
        'in P/Book\n',
      );
    });

    test('of a project that is the library leaves the rest', () {
      expect(
        readTemplateDirectives(
          source,
          context: const TemplateContext(project: ''),
        ).folder,
        'Scenes',
      );
    });

    test('outside a project says nothing of the folder', () {
      expect(
        readTemplateDirectives(source, context: TemplateContext.empty).folder,
        isNull,
      );
    });
  });

  group('the types the app brings', () {
    tearDown(() => AppLanguages.choice = AppLanguage.system);

    test('reads back whole in every language', () {
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        expect(
          {for (final type in builtInTypes()) type.name},
          hasLength(builtInTypes().length),
          reason: language.name,
        );
        for (final (name: type, about: _, :templates) in builtInTypes()) {
          final folders = <String>[];
          final written = templates();
          expect(
            written,
            hasLength(switch (type) {
              _ when type == AppStrings.novelType => 7,
              _ when type == AppStrings.thesisType => 6,
              _ => 5,
            }),
            reason: '$language $type: two names alike',
          );
          for (final MapEntry(key: name, value: text) in written.entries) {
            final read = readProjectFields(text);
            final where = '$language $name\n$text';
            expect(read.error, isNull, reason: where);
            expect(read.mistakes, isEmpty, reason: where);
            expect(checkTemplateSyntax(text), isEmpty, reason: where);
            if (type != AppStrings.novelType &&
                    !ownNoteKinds.contains(read.type) ||
                projectNoteKinds.contains(read.type)) {
              expect(read.usable, isTrue, reason: where);
            }
            // One value of a choice is told from another.
            for (final ProjectField(:choices) in read.fields) {
              expect(
                {for (final choice in choices) choice.toLowerCase()},
                hasLength(choices.length),
                reason: where,
              );
            }
            if (type != AppStrings.novelType && read.type != 'project') {
              folders.add(
                readTemplateDirectives(
                  text,
                  context: const TemplateContext(project: 'P'),
                ).folder!,
              );
            }
          }
          expect(folders.toSet(), hasLength(folders.length), reason: type);
        }
        expect(
          {
            AppStrings.novelScenes,
            AppStrings.novelCharacters,
            AppStrings.novelWorld,
          },
          hasLength(3),
          reason: language.name,
        );
      }
    });
  });

  group('in a library', () {
    late FakeLibrarySession session;

    setUp(() async {
      session = FakeLibrarySession();
      await session.open('/lib', create: true);
    });

    tearDown(() async {
      await session.close();
      await session.dispose();
    });

    Future<void> write(String folder, String name, String content) async {
      final parent = await session.ops!.ensureFolder(folder);
      await session.ops!.createNote(
        parentPath: parent.path,
        name: name,
        content: content,
      );
    }

    Future<ProjectNote?> character(String path) =>
        projectNoteOf(session, path: path, type: 'character');

    test('a novel gives its notes the fields of its type', () async {
      await ensureProjectType(session, AppStrings.novelType);
      await write('Book', 'Book', '---\ntype: project\nproject: Novel\n---\n');
      final note = await character('Book/Characters/Ilde.md');
      expect(note?.project.folder, 'Book');
      expect(note?.fault, isNull);
      expect(
        [for (final field in note!.declaration.fields) field.key],
        ['portrait', 'role', 'age', 'born', 'home', 'wants', 'fears', 'ties'],
      );
      expect(await character('Elsewhere/Ilde.md'), isNull);
      expect(
        await projectNoteOf(session, path: 'Book/One.md', type: 'kanban'),
        isNull,
      );
    });

    test('a type copied and edited by hand gives the edited fields', () async {
      await write(
        'Templates/Projects/My saga',
        'Hero',
        _template('    house:\n      label: House\n'),
      );
      await write(
        'Saga',
        'Saga',
        '---\ntype: project\nproject: My Saga\n---\n',
      );
      final note = await character('Saga/Ann.md');
      expect(note?.declaration.fields.single.label, 'House');
    });

    test('the Novel type is never written over', () async {
      await write('Templates/Projects/Novel', 'Mine', _template('    a:\n'));
      await ensureProjectType(session, AppStrings.novelType);
      expect(await projectTemplates(session, 'novel'), hasLength(1));
    });

    test('a declaration missing or broken says so', () async {
      await write('Book', 'Book', '---\ntype: project\nproject: Novel\n---\n');
      expect(
        (await character('Book/Ilde.md'))?.fault,
        ProjectFieldsFault.missing,
      );
      await write(
        'Templates/Projects/Novel',
        'Character',
        _template('    age:\n      type: many\n'),
      );
      final note = await character('Book/Ilde.md');
      expect(note?.fault, ProjectFieldsFault.broken);
      expect(note?.templatePath, 'Templates/Projects/Novel/Character.md');
    });

    test('a new novel is what the form said it would be', () async {
      final plan = await planNewProject(
        session,
        folder: 'Projects/Orsa',
        type: AppStrings.novelType,
      );
      expect(plan.notes.keys, [
        'Projects/Orsa/Orsa.md',
        'Projects/Orsa/Manuscript.md',
      ]);
      expect(plan.folders, [
        'Projects/Orsa/Scenes',
        'Projects/Orsa/Characters',
        'Projects/Orsa/World',
      ]);
      // Saying it creates nothing.
      expect(await session.ops!.find('Projects'), isNull);

      final made = await makeProject(session, plan, type: AppStrings.novelType);
      expect(made, 'Projects/Orsa/Orsa.md');
      for (final MapEntry(:key, :value) in plan.notes.entries) {
        expect(await session.ops!.readNote(key), value);
      }
      for (final folder in plan.folders) {
        expect((await session.ops!.find(folder))?.isDir, isTrue);
      }
      final project = (await libraryProjects(session)).of(made);
      expect(project?.type, AppStrings.novelType);
      expect(
        [
          for (final section in projectSections(
            project!,
            await projectTemplates(session, project.type!),
          ))
            '${section.name} ${section.kinds.join(',')}',
        ],
        ['Characters character', 'World event,place,story-calendar'],
      );
    });

    test('a type brings its whiteboards, with their paths in the project '
        '(#1619)', () async {
      await write(
        'Templates/Projects/Saga',
        'Book',
        '---\ntype: project\n---\n',
      );
      const text = r'''
{ "nodes": [
  {"id":"a","type":"file","file":"{{project}}/{{title}}.md","x":0,"y":0,"width":10,"height":10},
  {"id":"b","type":"text","text":"Of \"{{title}}\" {no}","x":0,"y":20,"width":10,"height":10, "mine": [ 1 ]}
], "edges": [] }
''';
      Future<void> board(String folder, String name, String content) async {
        final _ = await session.ops!.ensureFolder(folder);
        await session.ops!.createNote(
          parentPath: folder,
          name: name,
          content: content,
          extension: '.canvas',
        );
      }

      await board('Templates/Projects/Saga', 'Plot', text);
      await board('Templates/Projects/Saga/Maps', 'World', 'not JSON');
      final plan = await planNewProject(
        session,
        folder: 'Projects/Orsa',
        type: 'Saga',
      );
      await makeProject(session, plan, type: 'Saga');
      final plot =
          'Projects/Orsa/${AppStrings.featureNameWhiteboards}/Plot.canvas';
      expect(plan.notes.keys, [
        'Projects/Orsa/Orsa.md',
        'Projects/Orsa/Maps/World.canvas',
        plot,
      ]);
      expect(
        await session.ops!.readNote(plot),
        text
            .replaceAll('{{project}}', 'Projects/Orsa')
            .replaceAll('{{title}}', 'Orsa'),
      );
      expect(
        await session.ops!.readNote('Projects/Orsa/Maps/World.canvas'),
        'not JSON',
      );

      await session.setFeatures(
        const Features().withSwitch(LibraryFeature.whiteboards, on: false),
      );
      expect(
        (await planNewProject(session, folder: 'Other', type: 'Saga')).notes,
        hasLength(1),
      );
    });

    test('the Overview counts what the Manuscript names (#1593)', () async {
      await ensureProjectType(session, AppStrings.novelType);
      await write(
        'Book',
        'Book',
        '---\ntype: project\nproject: Novel\ngoal: 10\n---\n',
      );
      await write(
        'Book',
        'Manuscript',
        '---\ntype: manuscript\n---\n## One\n\n- [[Fog]]\n- [[Gone]]\n\n'
            '## Two\n',
      );
      Future<void> scene(String name, String head, String text) =>
          write('Book/Scenes', name, '---\ntype: scene\n$head---\n$text\n');
      await scene(
        'Fog',
        'status: Draft\npov: "[[Ilde]]"\n',
        '\n> **She** comes.',
      );
      await scene('Loose', 'status: Lost\n', 'One two three');
      await write('Book/Characters', 'Ilde', '---\ntype: character\n---\n');
      await write('Book/Characters', 'Oste', '---\ntype: character\n---\n');
      final state = ProjectsState(session);
      addTearDown(state.dispose);
      await state.refresh();
      final project = state.projects.of('Book/Book.md')!;
      final read = await readProjectOverview(state, project);
      final fog = read.chapters.first.words;
      expect(fog, greaterThan(0));
      expect(read.chapters, [
        (name: 'One', words: fog),
        (name: 'Two', words: 0),
      ]);
      expect(read.words, fog);
      expect(read.goal, 10);
      expect(read.statuses, [
        (value: 'Idea', count: 0),
        (value: 'Draft', count: 1),
        (value: 'Revision', count: 0),
        (value: 'Done', count: 0),
        // Not in the list, and said all the same.
        (value: 'Lost', count: 1),
      ]);
      expect(
        [for (final it in read.characters) (it.note.name, it.scenes)],
        [('Ilde', 1), ('Oste', 0)],
      );
      expect([for (final note in read.loose) note.name], ['Loose']);
      expect([for (final note in read.alone) note.name], ['Oste']);

      // The scene edited last, without the marks of its text.
      await session.ops!.saveNote(
        'Book/Scenes/Fog.md',
        '---\ntype: scene\n---\n\n> **She** goes.\n',
      );
      session.setNoteMetrics('Book/Scenes/Fog.md', modified: DateTime(2100));
      await state.refresh();
      final after = (await readProjectOverview(state, project)).last!;
      expect(after.note.name, 'Fog');
      expect(after.place, (chapter: 'One', number: 1));
      expect(after.line, 'She goes.');
    });

    test('its calendars read its dates, and the ones they have not are to '
        'sort out (#1595)', () async {
      await ensureProjectType(session, AppStrings.novelType);
      await write(
        'Book',
        'Book',
        '---\ntype: project\nproject: Novel\ncalendar: "[[Tides]]"\n---\n',
      );
      await write(
        'Book/World',
        'Tides',
        '---\ntype: story-calendar\nmonths: [Sowing 36, Wind 36]\n---\n',
      );
      await write(
        'Book/World',
        'Nets',
        '---\ntype: story-calendar\nmonths: [Heron 28]\nday_one: 2-01-01\n'
            '---\n',
      );
      for (final (name, date) in [
        ('Fog', '3-02-36'),
        ('Late', '3-02-37'),
        ('Vague', 'the third day'),
        ('Undated', ''),
      ]) {
        await write(
          'Book/Scenes',
          name,
          '---\ntype: scene\nwhen: $date\n---\n',
        );
      }
      final state = ProjectsState(session);
      addTearDown(state.dispose);
      await state.refresh();
      final project = state.projects.of('Book/Book.md')!;
      final calendars = await state.calendarsOf(project);
      expect(calendars.main.name, 'Tides');
      expect(calendars.others.single.name, 'Nets');
      Future<List<String>> outside() async => [
        for (final note in (await readProjectOverview(state, project)).outside)
          note.name,
      ];
      expect(await outside(), unorderedEquals(['Late', 'Vague']));

      // By its name too, and the real one while it has no months.
      await session.ops!.saveNote(
        'Book/Book.md',
        '---\ntype: project\nproject: Novel\ncalendar: nets\n---\n',
      );
      await state.refresh();
      final now = await state.calendarsOf(project);
      expect(now.main.name, 'Nets');
      expect(now.others, isEmpty);
      await session.ops!.saveNote(
        'Book/World/Nets.md',
        '---\ntype: story-calendar\n---\n',
      );
      await state.refresh();
      final empty = await state.calendarsOf(project);
      expect(empty.main.isReal, isTrue);
      expect(empty.named, 'Book/World/Nets.md');
    });

    test('a project called as its Manuscript has both notes', () async {
      final name = AppStrings.novelManuscript;
      final plan = await planNewProject(
        session,
        folder: name,
        type: AppStrings.novelType,
      );
      expect(plan.notes.keys, ['$name/$name.md', '$name/$name 1.md']);
      expect(plan.notes['$name/$name.md'], contains('type: project'));
      expect(plan.notes['$name/$name 1.md'], contains('type: manuscript'));
    });

    test('an empty project is its note, and a folder keeps its own', () async {
      final empty = await planNewProject(session, folder: 'Bare', type: null);
      expect(empty.notes.keys, ['Bare/Bare.md']);
      expect(empty.folders, isEmpty);
      await write('Old/World', 'Orsa', 'kept');
      final plan = await planNewProject(
        session,
        folder: 'Old',
        type: AppStrings.novelType,
        noteOnly: true,
      );
      await makeProject(session, plan, type: AppStrings.novelType);
      expect(plan.notes.keys, ['Old/Old.md']);
      expect(await session.ops!.readNote('Old/World/Orsa.md'), 'kept');
      expect(await session.ops!.find('Old/Scenes'), isNull);
      expect(
        (await libraryProjects(session)).of('Old/World/Orsa.md')?.name,
        'Old',
      );
    });

    test('a project moved or renamed is still that project', () async {
      await write('Book', 'Book', '---\ntype: project\nproject: Novel\n---\n');
      await write('Book/Scenes', 'One', '---\ntype: scene\n---\n');
      final state = ProjectsState(session);
      addTearDown(state.dispose);
      await state.refresh();
      await session.ops!.rename('Book', 'Tides');
      await state.refresh();
      final project = state.projects.of('Tides/Scenes/One.md');
      expect(project?.folder, 'Tides');
      expect(
        [for (final note in await state.notesOf(project!)) note.path],
        ['Tides/Book.md', 'Tides/Scenes/One.md'],
      );
    });

    test('with the switch off there is no project', () async {
      await ensureProjectType(session, AppStrings.novelType);
      await write('Book', 'Book', '---\ntype: project\nproject: Novel\n---\n');
      await session.setFeatures(
        const Features().withSwitch(LibraryFeature.projects, on: false),
      );
      expect((await libraryProjects(session)).isEmpty, isTrue);
      expect(await character('Book/Ilde.md'), isNull);
    });
  });
}
