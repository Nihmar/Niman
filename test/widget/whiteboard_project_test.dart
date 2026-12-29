// #1617: a whiteboard in a project — what its cards say of the project's
// notes, what its panel offers, and the bar that lists the whiteboards; no
// note is touched by any of it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_panel.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const _notes = {
  'Book/Book.md': '---\ntype: project\nproject: TYPE\n---\n',
  'Book/Manuscript.md':
      '---\ntype: manuscript\n---\n\n## Low water\n\n- [[Fog]]\n'
      '- [[Nerina lies]]\n',
  'Book/Scenes/Fog.md': '---\ntype: scene\n---\n',
  'Book/Scenes/Nerina lies.md':
      '---\ntype: scene\nwhen: 17 Frost 312\npov: "[[Ilde]]"\nstatus: x\n---\n'
      'She says nothing.\n',
  'Book/Scenes/Loose.md': '---\ntype: scene\n---\n',
  'Book/Characters/Ilde.md':
      '---\ntype: character\nrole: Protagonist\nage: 31\n---\n',
  'Book/World/Port.md': '---\ntype: place\nplace: "[[Sea|the sea]]"\n---\n',
  'Book/Loose words.md': 'Nothing of the kind.\n',
  'Elsewhere.md': '---\ntype: character\nrole: Nobody\n---\n',
};

/// The links of a library that is closing.
final class _Closed implements LibraryLinks {
  static int asked = 0;

  @override
  Object? noSuchMethod(Invocation invocation) {
    asked++;
    throw StateError('closed');
  }
}

void main() {
  late FakeLibrarySession controller;

  Finder key(String name) => find.byKey(Key(name));

  setUp(() async {
    controller = FakeLibrarySession();
    await controller.open('/library', create: true);
    await ensureProjectType(controller, AppStrings.novelType);
    for (final MapEntry(key: path, value: text) in _notes.entries) {
      final cut = path.lastIndexOf('/');
      final folder = cut < 0 ? '' : path.substring(0, cut);
      if (folder.isNotEmpty) {
        final _ = await controller.ensureFolder(folder);
      }
      await controller.createNote(
        parentPath: folder,
        name: path.substring(cut + 1, path.length - 3),
        content: text.replaceFirst('TYPE', AppStrings.novelType),
      );
    }
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  void expectNotesUntouched() {
    for (final MapEntry(key: path, value: text) in _notes.entries) {
      expect(
        controller.contentOf(path),
        text.replaceFirst('TYPE', AppStrings.novelType),
        reason: path,
      );
    }
  }

  group('its notes', () {
    late ProjectsState state;
    late WhiteboardCardSources sources;

    Future<void> read(WidgetTester tester) async {
      state = ProjectsState(controller);
      addTearDown(state.dispose);
      sources = WhiteboardCardSources(
        whiteboard: 'Book/Plot.canvas',
        services: NoteServices(
          libraryRoot: '/library',
          linkSource: await controller.linkSource,
          projects: ProjectSheets(
            state: state,
            pickLink: (_, _, _) async => null,
            make: (_, _, _, _) async => null,
            linkTo: (path) async => path,
            openNote: (_) {},
          ),
        ),
      );
      addTearDown(sources.dispose);
      await tester.pump(const Duration(seconds: 1));
      await sources.settled();
    }

    testWidgets('say on a card what their type shows, and where a scene is in '
        'the book', (tester) async {
      await read(tester);
      final project = sources.project!;
      List<(String, String)>? of(String path) => project
          .fieldsOf(path)
          ?.map((field) => (field.name, field.value))
          .toList();
      expect(of('Book/Scenes/Nerina lies.md'), [
        (AppStrings.manuscriptChapter, 'Low water · 2'),
        (AppStrings.novelWhen, '17 Frost 312'),
      ]);
      expect(of('Book/Characters/Ilde.md'), [
        (AppStrings.novelRole, 'Protagonist'),
        (AppStrings.novelScenes, '1'),
      ]);
      expect(of('Book/World/Port.md'), [(AppStrings.novelPlace, 'the sea')]);
      expect(of('Book/Scenes/Loose.md'), isEmpty);
      // The rest is drawn as anywhere else.
      expect(of('Book/Loose words.md'), isNull);
      expect(of('Elsewhere.md'), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: 200,
              child: WhiteboardCardView(
                node: const WhiteboardNode(
                  id: 'n',
                  type: 'file',
                  file: 'Book/Scenes/Nerina lies.md',
                  x: 0,
                  y: 0,
                  width: 300,
                  height: 200,
                ),
                detail: WhiteboardCardDetail.full,
                onOpen: () {},
                sources: sources,
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('Low water · 2'), findsOneWidget);
      expect(find.byIcon(Icons.history_edu_outlined), findsOneWidget);
      // Not the ones its type keeps for the note.
      expect(find.text('status'), findsNothing);
      expectNotesUntouched();
    });

    testWidgets('a read that fails leaves the cards as they are', (
      tester,
    ) async {
      await read(tester);
      final project = sources.project!;
      final before = project.fieldsOf('Book/Scenes/Nerina lies.md');
      expect(before, isNotEmpty);
      controller.linkSourceOverride = _Closed();
      await controller.createNote(
        parentPath: 'Book/Scenes',
        name: 'Another',
        content: '---\ntype: scene\n---\n',
      );
      await tester.pump(const Duration(seconds: 1));
      // An error here would be the export's that waits for it.
      await sources.settled();
      expect(_Closed.asked, isPositive);
      expect(project.fieldsOf('Book/Scenes/Nerina lies.md'), before);
    });

    testWidgets('are offered by kind, and only the ones not there yet when '
        'asked', (tester) async {
      await read(tester);
      final picked = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 288,
              child: WhiteboardFilePanel(
                find: (query) async => ['Elsewhere.md'],
                present: const {'Book/Scenes/Fog.md'},
                project: sources.project,
                draggable: true,
                onPicked: picked.add,
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      // The scenes in the order of the book, the one out of it last.
      expect(top('Fog'), lessThan(top('Nerina lies')));
      expect(top('Nerina lies'), lessThan(top('Loose')));
      expect(top('Loose'), lessThan(top('Ilde')));
      expect(find.text('Low water · 2 · 17 Frost 312'), findsOneWidget);
      expect(find.text('Loose words'), findsNothing);

      await tester.tap(key('whiteboard-only-absent'));
      await settle(tester);
      expect(find.text('Fog'), findsNothing);
      expect(find.text('Nerina lies'), findsOneWidget);

      await tester.tap(key('whiteboard-part-${AppStrings.novelCharacters}'));
      await settle(tester);
      expect(find.text('Ilde'), findsNothing);

      // What is typed looks in the whole library.
      await tester.enterText(key('whiteboard-note-search'), 'else');
      await settle(tester);
      expect(find.text('Elsewhere'), findsOneWidget);
      await tester.tap(find.text('Elsewhere'));
      expect(picked, ['Elsewhere.md']);
      expectNotesUntouched();
    });
  });

  group('a card and its note (#1618)', () {
    late List<String> saved;
    late Set<String> changed;

    const text = 'What if Teo put it out?\n\nTo cover for her.';
    const board = r'''
{"nodes":[
{"id":"t","type":"text","text":"What if Teo put it out?\n\nTo cover for her.","x":20,"y":100,"width":200,"height":120},
{"id":"n","type":"file","file":"Book/Characters/Ilde.md","x":400,"y":100,"width":200,"height":120}
],"edges":[{"id":"e","fromNode":"t","toNode":"n"}]}''';

    WhiteboardDocument last() => WhiteboardDocument.parse(saved.last);

    Future<ProjectsState> open(
      WidgetTester tester, {
      String note = 'Characters/Ilde',
    }) async {
      setSurfaceSize(tester, const Size(1000, 800));
      saved = [];
      changed = {};
      final tracker = UnsavedTracker();
      addTearDown(tracker.dispose);
      final heard = tracker.diskChanges.listen(changed.addAll);
      addTearDown(heard.cancel);
      final state = ProjectsState(controller);
      addTearDown(state.dispose);
      final services = NoteServices(
        unsavedTracker: tracker,
        libraryRoot: '/library',
        linkSource: await controller.linkSource,
        saveNote: (path, content, {required editSession, expected}) async {
          saved.add(content);
          return null;
        },
        projects: ProjectSheets(
          state: state,
          pickLink: (_, _, _) async => null,
          make: (_, project, template, title) async {
            final made = await controller.createNote(
              parentPath: '${project.folder}/Scenes',
              name: 'Teo',
              content: '---\ntype: ${template.type}\n---\n',
            );
            return made.path;
          },
          linkTo: (path) async => path,
          openNote: (_) {},
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhiteboardPane(
              path: '/library/Book/Plot.canvas',
              libraryPath: 'Book/Plot.canvas',
              root: '/library',
              services: services,
              initialMemento: const NoteMemento(
                canvasX: 0,
                canvasY: 0,
                canvasZoom: 1,
              ),
              onMemento: (_) {},
              load: () async => WhiteboardRead.read(
                WhiteboardDocument.parse(
                  board.replaceFirst('Characters/Ilde', note),
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      return state;
    }

    Future<void> press(WidgetTester tester, String name) async {
      await tester.tap(key('whiteboard-$name'));
      await settle(tester);
    }

    testWidgets('a text becomes a scene in its place, not placed in the book, '
        'and undo gives the text back', (tester) async {
      final state = await open(tester);
      await press(tester, 'card-t');
      await press(tester, 'turn');
      expect(key('whiteboard-turn-character'), findsOneWidget);
      expect(key('whiteboard-turn-manuscript'), findsNothing);
      expect(key('whiteboard-turn-note'), findsOneWidget);
      await press(tester, 'turn-scene');
      await tester.pump(const Duration(seconds: 1));
      final card = last().node('t')!;
      expect((card.type, card.file), ('file', 'Book/Scenes/Teo.md'));
      expect((card.x, card.y, card.text), (20, 100, null));
      expect(last().edge('e')!.fromNode, 't');
      expect(
        controller.contentOf('Book/Scenes/Teo.md'),
        '---\ntype: scene\n---\n\n$text',
      );
      final project = state.projects.of('Book/Plot.canvas')!;
      expect(
        (await state.placesOf(project)).keys,
        isNot(contains('Book/Scenes/Teo.md')),
      );
      expectNotesUntouched();

      await press(tester, 'undo');
      await tester.pump(const Duration(seconds: 1));
      expect(last().node('t')!.text, text);
      expect(controller.contentOf('Book/Scenes/Teo.md'), contains(text));
    });

    testWidgets('a calendar is made from the date of a scene', (tester) async {
      final _ = await open(tester, note: 'Scenes/Fog');
      await press(tester, 'card-n');
      await press(tester, 'fields');
      await tester.tap(key('sheet-value-when'));
      await settle(tester);
      await tester.tap(key('story-date-calendar'));
      await settle(tester);
      await tester.tap(key('story-date-calendar--1'));
      await settle(tester);
      expect(key('whiteboard-card-fields'), findsNothing);
      await tester.enterText(find.byType(TextField).last, 'Tides');
      await tester.tap(find.text(AppStrings.actionOk));
      await settle(tester);
      expect(
        controller.contentOf('Book/Scenes/Teo.md'),
        '---\ntype: story-calendar\n---\n',
      );
    });

    testWidgets('a field changed from the card is that line of the note', (
      tester,
    ) async {
      final _ = await open(tester);
      await press(tester, 'card-n');
      await press(tester, 'fields');
      expect(key('whiteboard-card-fields'), findsOneWidget);
      Future<void> tap(String name) async {
        await tester.tap(key('sheet-$name'));
        await settle(tester);
      }

      await tap('value-role');
      await tap('choice-role-${AppStrings.novelAlly}');
      expect(
        controller.contentOf('Book/Characters/Ilde.md'),
        '---\ntype: character\nrole: ${AppStrings.novelAlly}\nage: 31\n---\n',
      );
      await tap('value-age');
      await tester.enterText(find.byType(TextField).last, '32');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(
        controller.contentOf('Book/Characters/Ilde.md'),
        contains('role: ${AppStrings.novelAlly}\nage: 32\n'),
      );
      // A tab that has the note open is told, and nothing was saved here.
      expect(changed, {p.join('/library', 'Book', 'Characters', 'Ilde.md')});
      await tester.pump(const Duration(seconds: 1));
      expect(saved, isEmpty);
    });
  });

  testWidgets('the bar lists the whiteboards of the project, and a new one '
      'goes in their folder', (tester) async {
    await controller.createNote(
      parentPath: 'Book',
      name: 'Plot',
      content: '{}',
      extension: '.canvas',
    );
    await controller.createNote(
      parentPath: '',
      name: 'Other',
      content: '{}',
      extension: '.canvas',
    );
    setSurfaceSize(tester, const Size(1400, 900));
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
    await settle(tester);
    await tester.tap(key('rail-projects'));
    await settle(tester);
    await tester.tap(key('project-row-Book'));
    await settle(tester);
    await tester.ensureVisible(key('project-bar-whiteboards'));
    await tester.tap(key('project-bar-whiteboards'));
    await settle(tester);
    expect(key('project-note-Book/Plot.canvas'), findsOneWidget);
    expect(key('project-note-Other.canvas'), findsNothing);
    // Typed with its extension, it is not written twice.
    await tester.enterText(key('project-note-filter'), 'Who did it.canvas');
    await tester.pump();
    await tester.tap(key('project-make-${AppStrings.newWhiteboardTitle}'));
    await settle(tester);
    expect(
      controller.contentOf(
        'Book/${AppStrings.featureNameWhiteboards}/Who did it.canvas',
      ),
      contains('"nodes"'),
    );

    await tester.ensureVisible(key('project-bar-whiteboards'));
    await tester.tap(key('project-bar-whiteboards'));
    await settle(tester);
    await tester.tap(key('project-make-${AppStrings.whiteboardLayOutScenes}'));
    await settle(tester);
    // #1619: named after the Manuscript, with its scenes in its chapter.
    final laid = WhiteboardDocument.parse(
      controller.contentOf(
        'Book/${AppStrings.featureNameWhiteboards}/Manuscript.canvas',
      )!,
    );
    expect(
      [for (final node in laid.nodes) node.label ?? node.file],
      ['Low water', 'Book/Scenes/Fog.md', 'Book/Scenes/Nerina lies.md'],
    );
    expectNotesUntouched();
    await tester.pumpWidget(const SizedBox());
    // The file is not on this disk: the watch over its read runs out.
    await tester.pump(const Duration(seconds: 31));
  });
}
