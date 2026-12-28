// #1590: the Projects in the shell — a list in the left column of a wide
// window, a page under More on a phone; a novel made from the form in both;
// the bar over the notes of a project; and none of it with the switch off.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/projects/new_project_dialog.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> boot(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await settle(tester);
  }

  /// Makes the novel called [name] with the form that is up.
  Future<void> fillForm(WidgetTester tester, String name) async {
    expect(
      tester.widget<FilledButton>(key('new-project-create')).onPressed,
      isNull,
    );
    await tester.enterText(key('new-project-name'), name);
    await settle(tester);
    expect(
      tester.widget<Text>(key('new-project-preview')).data,
      '$name.md\nManuscript.md\nScenes/\nCharacters/\nWorld/',
    );
    await tap(tester, 'new-project-create');
  }

  testWidgets('a novel is made on a wide window, and its column and its bar '
      'lead to what is in it', (tester) async {
    await boot(tester, const Size(1400, 900));
    await tap(tester, 'rail-projects');
    expect(find.text(AppStrings.projectsEmpty), findsOneWidget);
    await tap(tester, 'projects-new');
    await fillForm(tester, 'Orsa');

    expect(controller.contentOf('Projects/Orsa/Orsa.md'), contains('project'));
    // Its note is on screen, under the project's bar.
    expect(key('project-bar'), findsOneWidget);
    expect(key('project-row-Projects/Orsa'), findsOneWidget);
    await tap(tester, 'project-fold-Projects/Orsa');
    expect(key('project-row-Projects/Orsa/Manuscript.md'), findsOneWidget);
    expect(key('project-row-Projects/Orsa/Scenes'), findsOneWidget);

    // A second project note is no project, and is here to be put right.
    await controller.createNote(
      parentPath: 'Projects/Orsa',
      name: 'Copy',
      content: '---\ntype: project\n---\n',
    );
    await settle(tester);
    expect(key('project-row-Projects/Orsa/Copy.md'), findsOneWidget);
    expect(key('project-row-Projects/Orsa/Orsa.md'), findsNothing);

    // A new character, from the bar, named as it was typed.
    await tap(tester, 'project-bar-Projects/Orsa/Characters');
    await tester.enterText(key('project-note-filter'), 'Ilde');
    await tester.pump();
    await tap(tester, 'project-make-character');
    expect(
      controller.contentOf('Projects/Orsa/Characters/Ilde.md'),
      contains('type: character'),
    );
    await tap(tester, 'project-bar-Projects/Orsa/Characters');
    expect(
      key('project-note-Projects/Orsa/Characters/Ilde.md'),
      findsOneWidget,
    );
  });

  testWidgets('a book made part of a series picks from it, and is on its '
      'Overview (#1602)', (tester) async {
    await boot(tester, const Size(1400, 1100));
    await tap(tester, 'rail-projects');
    await tap(tester, 'projects-new');
    expect(key('new-project-part-of'), findsNothing);
    await fillForm(tester, 'Cycle');
    await tap(tester, 'project-bar-Projects/Cycle/Characters');
    await tester.enterText(key('project-note-filter'), 'Ilde');
    await tester.pump();
    await tap(tester, 'project-make-character');

    await tap(tester, 'projects-new');
    await tap(tester, 'new-project-part-of');
    await tap(tester, 'new-project-part-of-Projects/Cycle');
    await tester.enterText(key('new-project-name'), 'Tides');
    await settle(tester);
    await tap(tester, 'new-project-create');
    expect(
      controller.contentOf('Projects/Tides/Tides.md'),
      contains('part_of: "[[Cycle]]"'),
    );
    await tap(tester, 'project-bar-Projects/Tides/Characters');
    final ilde = key('project-note-Projects/Cycle/Characters/Ilde.md');
    expect(
      find.descendant(of: ilde, matching: find.text('Cycle')),
      findsOneWidget,
    );
    await tester.tap(ilde);
    await settle(tester);
    // Her own project is the series'.
    await tap(tester, 'project-bar-overview');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a novel is made on a phone, from the page under More', (
    tester,
  ) async {
    await boot(tester, const Size(400, 800));
    expect(key('tab-projects'), findsNothing);
    await openPlace(tester, 'projects');
    await tap(tester, 'projects-new-first');
    await fillForm(tester, 'Orsa');
    expect(key('project-bar'), findsOneWidget);
    expect(controller.contentOf('Projects/Orsa/Manuscript.md'), isNotNull);
  });

  testWidgets('the form says a name is taken, and creates nothing', (
    tester,
  ) async {
    await boot(tester, const Size(1400, 900));
    final _ = await controller.ops!.ensureFolder('Projects/Orsa');
    await settle(tester);
    await tap(tester, 'rail-projects');
    await tap(tester, 'projects-new');
    await tester.enterText(key('new-project-name'), 'Orsa');
    await settle(tester);
    expect(find.text(AppStrings.projectFolderTaken), findsOneWidget);
    expect(
      tester.widget<FilledButton>(key('new-project-create')).onPressed,
      isNull,
    );
  });

  testWidgets('Create waits for the answer given just before it', (
    tester,
  ) async {
    await controller.open('/library', create: true);
    final link = Completer<String>();
    final answers = <NewProjectAnswer?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(
              await showNewProjectDialog(
                context,
                session: controller,
                projects: const [Project(notePath: 'Cycle/Cycle.md')],
                linkTo: (_) => link.future,
              ),
            ),
            child: const Text('new'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('new'));
    await settle(tester);
    await tester.enterText(key('new-project-name'), 'Orsa');
    await settle(tester);
    await tap(tester, 'new-project-part-of');
    await tap(tester, 'new-project-part-of-Cycle');
    // Twice: the second finds the form answered.
    await tap(tester, 'new-project-create');
    await tap(tester, 'new-project-create');
    expect(answers, isEmpty);
    link.complete('[[Cycle]]');
    await settle(tester);
    expect(
      answers.single!.plan.notes['Orsa/Orsa.md'],
      contains('part_of: "[[Cycle]]"'),
    );
    expect(find.text('new'), findsOneWidget);
  });

  testWidgets('a folder is made a project from its menu, once', (tester) async {
    await boot(tester, const Size(1400, 900));
    final _ = await controller.ops!.ensureFolder('Old');
    await settle(tester);
    await tester.longPress(noteRow('Old'));
    await settle(tester);
    await tap(tester, 'menu-make-project');
    expect(tester.widget<Text>(key('new-project-preview')).data, 'Old.md');
    await tap(tester, 'new-project-create');
    expect(controller.contentOf('Old/Old.md'), contains('type: project'));
    expect(await controller.ops!.find('Old/Scenes'), isNull);

    await tester.longPress(noteRow('Old'));
    await settle(tester);
    expect(key('menu-make-project'), findsNothing);
  });

  testWidgets('off, there is no place, no bar and no entry', (tester) async {
    await boot(tester, const Size(1400, 900));
    controller.features.value = const Features().withSwitch(
      LibraryFeature.projects,
      on: false,
    );
    await controller.createNote(
      parentPath: '',
      name: 'Thesis',
      content: '---\ntype: project\n---\n',
    );
    await settle(tester);
    expect(key('rail-projects'), findsNothing);
    await tester.tap(noteRow('Thesis.md'));
    await settle(tester);
    expect(key('project-bar'), findsNothing);
  });
}
