// #1601: the screen of the project types — a type copied and changed without
// opening a file, everything it writes read back from the templates.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/guide_button.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/types/project_types_page.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession session;
  late List<String> opened;

  Finder key(String name) => find.byKey(Key(name));

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(900, 1200),
    Map<String, String> notes = const {},
  }) async {
    setSurfaceSize(tester, size);
    session = FakeLibrarySession();
    await session.open('/library', create: true);
    for (final MapEntry(key: name, value: text) in notes.entries) {
      await session.createNote(parentPath: '', name: name, content: text);
    }
    final state = ProjectsState(session);
    opened = [];
    final sheets = ProjectSheets(
      state: state,
      pickLink: (_, _, _) async => null,
      make: (_, _, _, _) async => null,
      linkTo: (path) async => '[[$path]]',
      openNote: opened.add,
    );
    final library = session;
    addTearDown(() async {
      sheets.dispose();
      state.dispose();
      await library.close();
      await library.dispose();
    });
    await state.refresh();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showProjectTypes(context, sheets),
            child: const Text('types'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('types'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.pumpAndSettle();
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  Future<String> template(String type, String name) =>
      session.readNote('Templates/$projectTypesFolder/$type/$name.md');

  Future<List<String>> keys(String type, String kind) async => [
    for (final it in await projectTemplates(session, type))
      if (it.type == kind)
        for (final field in it.declaration.fields) field.key,
  ];

  testWidgets('a type of one`s own is made from the Novel', (tester) async {
    await pump(tester);
    // Shown before the library has it, and not written for being looked at.
    expect(find.text(AppStrings.novelPov), findsOneWidget);
    expect(await projectTemplates(session, AppStrings.novelType), isEmpty);
    // What a type is, said to who has changed none.
    expect(find.text(AppStrings.typeIntroKindsHint), findsOneWidget);
    expect(
      tester.widget<GuideButton>(find.byType(GuideButton)).address,
      Uri.parse(
        'https://nihmar.github.io/Niman/docs/user/projects.html'
        '#changing-a-type',
      ),
    );

    await tap(tester, 'type-duplicate');
    await tester.enterText(find.byType(TextField), 'Saga');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(await projectTypeNames(session), [
      AppStrings.novelType,
      AppStrings.courseType,
      AppStrings.researchType,
      AppStrings.thesisType,
      AppStrings.softwareType,
      'Saga',
    ]);
    expect(
      await projectTemplates(session, 'Saga'),
      hasLength(novelTemplates().length),
    );
    expect(await template('Saga', AppStrings.novelType), contains('Saga'));

    // A field: its property follows its name, and its values are lines.
    await tap(tester, 'type-kind-character');
    await tap(tester, 'field-add');
    await tester.enterText(key('field-label'), 'Eye colour');
    await tester.pump();
    await tap(tester, 'field-kind');
    await tap(tester, 'field-kind-choice');
    expect(
      tester.widget<FilledButton>(key('field-save')).onPressed,
      isNull,
      reason: 'a choice of nothing',
    );
    // A value is a row; Enter makes the next, and one can be dragged.
    await tester.enterText(key('field-choice-0'), 'blue, or so');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap(tester, 'field-choice-add');
    await tester.enterText(key('field-choice-2'), 'grey');
    await tester.pump();
    await tap(tester, 'field-choice-remove-1');
    await tester.timedDrag(
      find
          .descendant(
            of: key('field-dialog'),
            matching: find.byIcon(Icons.drag_indicator),
          )
          .last,
      const Offset(0, -80),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.fieldChoiceHint), findsOneWidget);
    expect(find.text('eye_colour: grey'), findsOneWidget);
    await tap(tester, 'field-show-list');
    await tap(tester, 'field-save');
    expect(key('field-eye_colour'), findsOneWidget);
    expect(
      await template('Saga', AppStrings.novelCharacter),
      contains(
        '    eye_colour:\n'
        '      label: Eye colour\n'
        '      choice: [grey, "blue, or so"]\n'
        '      show: list\n',
      ),
    );
    // The type it was copied from is as it was: not there.
    expect(await projectTemplates(session, AppStrings.novelType), isEmpty);

    // A property there is already cannot be taken.
    await tap(tester, 'field-add');
    await tester.enterText(key('field-key'), 'Role');
    await tester.pump();
    expect(find.text(AppStrings.frontmatterKeyUnavailable), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Taken off, and put back.
    await tap(tester, 'field-remove-role');
    expect(await keys('Saga', 'character'), isNot(contains('role')));
    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect((await keys('Saga', 'character')).indexOf('role'), 1);

    // A kind of note.
    await tap(tester, 'type-kind-add');
    await tester.enterText(key('kind-one'), 'Magic item');
    await tester.enterText(key('kind-many'), 'Magic items');
    await tester.pump();
    final inProjects = tester.widget<AppSwitchListTile>(key('kind-projects'));
    expect(inProjects.value, isFalse);
    expect(inProjects.onChanged, isNull);
    await tap(tester, 'kind-create');
    // It has a panel in the Overview new projects start with.
    expect(
      await template('Saga', AppStrings.novelType),
      allOf(
        contains('```view\nshow: progress\n```\n\n'),
        endsWith(
          '## Magic items\n\n```view\nfind: type:magic-item\n'
          'limit: 8\nwidth: half\n```\n',
        ),
      ),
    );
    expect(find.text(AppStrings.frontmatterNoFields), findsOneWidget);
    await tap(tester, 'field-add');
    await tester.enterText(key('field-label'), 'Owner');
    await tester.pump();
    await tap(tester, 'field-kind');
    await tap(tester, 'field-kind-link');
    await tap(tester, 'field-links-to');
    await tap(tester, 'field-links-to-character');
    await tap(tester, 'field-save');
    expect(
      await template('Saga', 'Magic item'),
      '---\nniman:\n  folder: "{{project}}/Magic items"\n  fields:\n'
      '    owner:\n      label: Owner\n      link: character\n'
      'type: magic-item\nowner:\n---\n',
    );
    expect(find.textContaining(AppStrings.novelCharacter), findsWidgets);
    expect(tester.takeException(), isNull);

    await tap(tester, 'type-open-template');
    expect(opened, ['Templates/Projects/Saga/Magic item.md']);
    expect(key('project-types'), findsNothing);
  });

  testWidgets('a property renamed is renamed in the notes when asked', (
    tester,
  ) async {
    await pump(
      tester,
      size: const Size(400, 900),
      notes: {
        'Tides': '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
        'Ilde': '---\ntype: character\nrole: Ally # for now\n---\nIlde.\n',
        'Teo': '---\ntype: character\nrole:\n---\n',
        'Fog': '---\ntype: scene\nrole: Ally\n---\n',
      },
    );
    await tap(tester, 'type-kind-character');
    await tap(tester, 'field-role');
    await tester.enterText(key('field-key'), 'part');
    await tester.pump();
    await tap(tester, 'field-save');
    expect(await keys(AppStrings.novelType, 'character'), contains('part'));
    expect(find.text(AppStrings.tagRenameCount(1)), findsOneWidget);
    expect(await session.readNote('Ilde.md'), contains('role: Ally'));
    await tap(tester, 'field-rename-notes-yes');
    expect(
      await session.readNote('Ilde.md'),
      '---\ntype: character\npart: Ally # for now\n---\nIlde.\n',
    );
    expect(await session.readNote('Teo.md'), contains('\npart:\n'));
    expect(await session.readNote('Fog.md'), contains('role: Ally'));

    // Dragged by its handle under the one after it.
    final before = await keys(AppStrings.novelType, 'character');
    final handle = find.descendant(
      of: key('field-portrait'),
      matching: find.byIcon(Icons.drag_indicator),
    );
    await tester.ensureVisible(handle);
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 200));
    for (var step = 0; step < 6; step++) {
      await drag.moveBy(const Offset(0, 15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    final after = await keys(AppStrings.novelType, 'character');
    expect(after.take(2), [before[1], before[0]]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a type copied by an earlier version gets what came later', (
    tester,
  ) async {
    await pump(tester);
    // Nothing is new in what the library has not copied, or has just copied.
    TextButton news() => tester.widget<TextButton>(key('type-news'));
    expect(news().onPressed, isNull);
    final type = AppStrings.novelType;
    final folder = 'Templates/$projectTypesFolder/$type';
    await ensureProjectType(session, type);
    // As it was: no calendar, no end of an event, nothing on whiteboards, and
    // a label of the user's own.
    await session.ops!.delete('$folder/${AppStrings.featureNameCalendar}.md');
    final event = '$folder/${AppStrings.novelEvent}.md';
    final before = (await session.readNote(event))
        .replaceFirst(
          '    until:\n      label: ${AppStrings.novelUntil}\n'
              '      type: story-date\n',
          '',
        )
        .replaceFirst('\nuntil:\n', '\n')
        .replaceFirst('[timeline, whiteboard]', 'timeline')
        .replaceFirst('label: ${AppStrings.novelWhen}', 'label: The day');
    expect(before, isNot(contains('until')));
    await session.saveNote(event, before);
    await tap(tester, 'type-pick');
    await tap(tester, 'type-pick-${AppStrings.courseType}');
    expect(news().onPressed, isNull);
    await tap(tester, 'type-pick');
    await tap(tester, 'type-pick-$type');

    await tap(tester, 'type-news');
    expect(key('type-update-2'), findsOneWidget);
    expect(key('type-update-3'), findsNothing);
    await tap(tester, 'type-updates-add');
    expect(await keys(type, 'event'), contains('until'));
    final after = await session.readNote(event);
    expect(after, contains('label: The day'));
    expect(after, contains('show: [timeline, whiteboard]'));
    expect(
      await template(type, AppStrings.featureNameCalendar),
      contains('type: story-calendar'),
    );
    expect(news().onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Overview of a type is changed, and a kind of note goes in '
      'that of the projects there are when asked', (tester) async {
    await pump(
      tester,
      notes: {
        'Book': '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
      },
    );
    await tap(tester, 'type-overview');
    expect(find.text(AppStrings.typeOverviewAbout), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
    expect(await projectTemplates(session, AppStrings.novelType), isEmpty);
    // Two changes, the second before the first is on the disk.
    await tester.tap(key('panel-remove-0'));
    await tester.pump();
    await tester.tap(key('panel-down-0'));
    await tester.pumpAndSettle();
    final text = await template(AppStrings.novelType, AppStrings.novelType);
    expect(text, startsWith('---\n'));
    expect(text, isNot(contains('show: progress')));
    expect(
      text.indexOf('show: counts'),
      lessThan(text.indexOf('## ${AppStrings.overviewLast}')),
    );
    await tap(tester, 'overview-undo');
    expect(
      await template(AppStrings.novelType, AppStrings.novelType),
      isNot(text),
    );

    await tap(tester, 'type-kind-add');
    await tester.enterText(key('kind-one'), 'Faction');
    await tester.enterText(key('kind-many'), 'Factions');
    await tester.pump();
    await tap(tester, 'kind-overview');
    await tap(tester, 'kind-projects');
    await tap(tester, 'kind-create');
    expect(
      await session.readNote('Book.md'),
      allOf(
        startsWith('---\ntype: project\n'),
        contains('show: progress'),
        endsWith(
          '## Factions\n\n```view\nfind: type:faction\nlimit: 8\n'
          'width: half\n```\n',
        ),
      ),
    );
    expect(
      await template(AppStrings.novelType, AppStrings.novelType),
      isNot(contains('faction')),
    );
    // The page is on the new kind, and the Overview lists it among the notes.
    expect(find.text(AppStrings.frontmatterNoFields), findsOneWidget);
    await tap(tester, 'type-overview');
    await tap(tester, 'overview-add');
    expect(key('panel-add-faction'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a template with a mistake is opened, not changed', (
    tester,
  ) async {
    await pump(tester);
    await ensureProjectType(session, AppStrings.novelType);
    final path =
        'Templates/Projects/${AppStrings.novelType}/'
        '${AppStrings.novelScene}.md';
    await session.saveNote(
      path,
      '---\nniman:\n  fields:\n    when:\n      kind: x\ntype: scene\n---\n',
    );
    await tap(tester, 'type-pick');
    await tap(tester, 'type-pick-${AppStrings.novelType}');
    await tap(tester, 'type-kind-scene');
    expect(find.text(AppStrings.sheetBrokenTemplate), findsOneWidget);
    expect(key('field-when'), findsNothing);
    expect(tester.widget<ListTile>(key('field-add')).enabled, isFalse);
  });
}
