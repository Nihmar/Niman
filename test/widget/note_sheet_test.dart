// #1591: the sheet of a project's note — every kind of field set, changed and
// cleared under a pointer and under a thumb, the rest of the frontmatter left
// as it was; and where the sheet stands in the note.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/projects/note_sheet_form.dart';
import 'package:niman/src/ui/projects/sheet_actions.dart';
import 'package:niman/src/ui/projects/sheet_file.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_files.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

/// A field of every kind.
const List<ProjectField> _fields = [
  ProjectField(key: 'wants', label: 'Wants'),
  ProjectField(key: 'age', label: 'Age', kind: ProjectFieldKind.number),
  ProjectField(key: 'met', label: 'Met', kind: ProjectFieldKind.date),
  ProjectField(key: 'born', label: 'Born', kind: ProjectFieldKind.storyDate),
  ProjectField(key: 'alive', label: 'Alive', kind: ProjectFieldKind.boolean),
  ProjectField(
    key: 'role',
    label: 'Role',
    kind: ProjectFieldKind.choice,
    choices: ['Ally', 'No one'],
  ),
  ProjectField(
    key: 'home',
    label: 'Lives at',
    kind: ProjectFieldKind.link,
    linksTo: 'place',
  ),
  ProjectField(
    key: 'ties',
    label: 'Ties',
    kind: ProjectFieldKind.links,
    linksTo: 'character',
  ),
  ProjectField(key: 'portrait', label: 'P', kind: ProjectFieldKind.picture),
  ProjectField(key: 'diary', label: 'Diary', kind: ProjectFieldKind.file),
];

/// A frontmatter whose own shape an edit must not touch.
const String _before = '''
---
# who she is
type:   character
wants: 'To light the lamp'   # still
age: 31
met: 2026-01-02
born:
alive: true
role: Ally
home: "[[Orsa]]"
ties:
  - "[[Teo Varga|Teo]]"
  - [[Nerina]]
portrait: assets/ilde.png
diary: assets/ilde.pdf
Mood: {today: grim}
tags: [a, "b, c"]
---
''';

void main() {
  Finder key(String name) => find.byKey(Key(name));

  group('a field', () {
    late String head;
    late String link;
    late List<String> opened;

    Future<void> show(
      WidgetTester tester, {
      required bool pointer,
      String text = _before,
    }) async {
      head = text;
      opened = [];
      await tester.binding.setSurfaceSize(const Size(420, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            visualDensity: pointer
                ? VisualDensity.compact
                : VisualDensity.standard,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => NoteSheetForm(
                  head: head,
                  fields: _fields,
                  actions: SheetActions(
                    onSet: (key, yaml) => setState(
                      () => head = setFrontmatterKey(head, key, yaml),
                    ),
                    onRemove: (key) =>
                        setState(() => head = removeFrontmatterKey(head, key)),
                    onOpenLink: (_, link) => opened.add(link),
                    pickLink: (_, field) async => link,
                    pickPicture: () async => 'assets/new.png',
                    pickFile: (_, field) async => link,
                    findPicture: (_) async => null,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String name) async {
      await tester.ensureVisible(key(name));
      await tester.tap(key(name));
      await tester.pumpAndSettle();
    }

    /// The head with the line of [was] in place of [now], and nothing else.
    void expectLine(String was, String now, {String text = _before}) =>
        expect(head, text.replaceFirst('$was\n', '$now\n'));

    /// Types [text] into the field of [name], as each shape does it.
    Future<void> type(WidgetTester tester, String name, String text) async {
      await tap(tester, 'sheet-value-$name');
      await tester.enterText(find.byType(TextField), text);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    for (final pointer in [true, false]) {
      final shape = pointer ? 'under a pointer' : 'under a thumb';

      testWidgets('is typed, $shape', (tester) async {
        const was = "wants: 'To light the lamp'   # still";
        await show(tester, pointer: pointer);
        await type(tester, 'wants', 'Rest: at last');
        expectLine(was, 'wants: "Rest: at last" # still');

        await show(tester, pointer: pointer);
        await type(tester, 'wants', '');
        expectLine(was, 'wants: # still');

        await show(tester, pointer: pointer);
        await type(tester, 'age', '32');
        expectLine('age: 31', 'age: 32');
      });

      testWidgets('is a day of the story, picked and cleared, $shape', (
        tester,
      ) async {
        await show(tester, pointer: pointer);
        await tap(tester, 'sheet-value-born');
        await tester.enterText(key('story-date-year'), '281');
        await tester.pump();
        await tap(tester, 'story-date-month');
        await tap(tester, 'story-date-month-9');
        await tap(tester, 'story-date-day-4');
        await tap(tester, 'story-date-ok');
        expectLine('born:', 'born: 281-09-04');
        await tap(tester, 'sheet-clear-born');
        expect(head, _before);

        // What is no day is shown as it is, until one is picked.
        final vague = _before.replaceFirst('born:', 'born: 9 Smoke');
        await show(tester, pointer: pointer, text: vague);
        expect(find.text('9 Smoke'), findsOneWidget);
      });

      testWidgets('is a day, picked and cleared, $shape', (tester) async {
        await show(tester, pointer: pointer);
        await tap(tester, 'sheet-value-met');
        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();
        if (!pointer) {
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
        }
        expectLine('met: 2026-01-02', 'met: 2026-01-15');
        await tap(tester, 'sheet-clear-met');
        expectLine('met: 2026-01-02', 'met:');
        expect(
          tester
              .widget<IconButton>(
                find.descendant(
                  of: key('sheet-clear-met'),
                  matching: find.byType(IconButton),
                ),
              )
              .onPressed,
          isNull,
        );
      });

      testWidgets('is yes, no or nothing, $shape', (tester) async {
        await show(tester, pointer: pointer);
        await tap(tester, 'sheet-value-alive');
        expectLine('alive: true', 'alive:');
        await tap(tester, 'sheet-value-alive');
        expectLine('alive: true', 'alive: false');
        await tap(tester, 'sheet-value-alive');
        expect(head, _before);
      });

      testWidgets('is chosen from its list, $shape', (tester) async {
        await show(tester, pointer: pointer);
        await tap(tester, 'sheet-value-role');
        await tap(tester, 'sheet-choice-role-No one');
        expectLine('role: Ally', 'role: No one');
        await tap(tester, 'sheet-value-role');
        await tap(tester, 'sheet-choice-role-');
        expectLine('role: Ally', 'role:');
      });

      testWidgets('is a link, followed, changed and cleared, $shape', (
        tester,
      ) async {
        await show(tester, pointer: pointer);
        await tester.tap(find.text('Orsa'));
        expect(opened, ['[[Orsa]]']);
        link = '[[Port Cinder]]';
        await tap(tester, 'sheet-pick-home');
        expectLine('home: "[[Orsa]]"', 'home: "[[Port Cinder]]"');
        await tester.tap(
          find.descendant(
            of: key('sheet-link-home-0'),
            matching: find.byTooltip(AppStrings.actionClear),
          ),
        );
        await tester.pumpAndSettle();
        expectLine('home: "[[Orsa]]"', 'home:');
      });

      testWidgets('is several links, the others kept as written, $shape', (
        tester,
      ) async {
        const was = 'ties:\n  - "[[Teo Varga|Teo]]"\n  - [[Nerina]]';
        await show(tester, pointer: pointer);
        expect(find.text('Teo'), findsOneWidget);
        link = '[[Ilde]]';
        await tap(tester, 'sheet-pick-ties');
        expectLine(
          was,
          'ties: ["[[Teo Varga|Teo]]", "[[Nerina]]", "[[Ilde]]"]',
        );
        // The same one again is not a second.
        await tap(tester, 'sheet-pick-ties');
        expect('[[Ilde]]'.allMatches(head), hasLength(1));
        for (var i = 0; i < 3; i++) {
          await tester.tap(
            find.descendant(
              of: key('sheet-link-ties-0'),
              matching: find.byTooltip(AppStrings.actionClear),
            ),
          );
          await tester.pumpAndSettle();
        }
        expectLine(was, 'ties:');
      });

      testWidgets('is a picture, changed and cleared, $shape', (tester) async {
        await show(tester, pointer: pointer);
        // There is no such file: its value is shown.
        expect(find.text('assets/ilde.png'), findsOneWidget);
        await tap(tester, 'sheet-pick-portrait');
        expectLine('portrait: assets/ilde.png', 'portrait: assets/new.png');
        await tap(tester, 'sheet-clear-portrait');
        expectLine('portrait: assets/ilde.png', 'portrait:');
      });
    }

    testWidgets('is a file, opened, changed and cleared (#1604)', (
      tester,
    ) async {
      const was = 'diary: assets/ilde.pdf';
      Future<void> press() => tap(tester, 'sheet-link-diary-0');
      // A path or an address written by hand opens as a link does.
      await show(tester, pointer: true);
      await press();
      expect(opened, ['[[assets/ilde.pdf]]']);
      const address = 'https://example.org/a_(b).pdf';
      await show(
        tester,
        pointer: true,
        text: _before.replaceFirst(was, 'diary: $address'),
      );
      await press();
      expect(opened, hasLength(1));
      expect(
        wholeLinkOf(opened.single),
        isA<MarkdownLink>().having((it) => it.href, 'href', address),
      );

      await show(tester, pointer: false);
      link = '[[ab12.pdf|Diary, 1912.pdf]]';
      await tap(tester, 'sheet-pick-diary');
      expectLine(was, 'diary: "[[ab12.pdf|Diary, 1912.pdf]]"');
      expect(find.text('Diary, 1912.pdf'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: key('sheet-link-diary-0'),
          matching: find.byTooltip(AppStrings.actionClear),
        ),
      );
      await tester.pumpAndSettle();
      expectLine(was, 'diary:');
    });

    testWidgets('that does not hold what is declared is shown as written', (
      tester,
    ) async {
      const text = '''
---
wants: [a, {b: c}]
age: thirtyish
alive: maybe
role: Stranger
home: by the sea
---
''';
      await show(tester, pointer: true, text: text);
      for (final written in [
        '[a, {b: c}]',
        'thirtyish',
        'maybe',
        'Stranger',
        'by the sea',
      ]) {
        expect(find.text(written), findsOneWidget, reason: written);
      }
      // A structure is not typed over, but can be taken away.
      expect(key('sheet-value-wants'), findsNothing);
      await tap(tester, 'sheet-clear-wants');
      expectLine('wants: [a, {b: c}]', 'wants:', text: text);
    });

    testWidgets('the type does not declare is under the others', (
      tester,
    ) async {
      await show(tester, pointer: true);
      expect(key('sheet-other-type'), findsNothing);
      expect(
        find.descendant(
          of: key('sheet-other-Mood'),
          matching: find.text('{today: grim}'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(key('sheet-other-tags')).dy,
        greaterThan(tester.getTopLeft(key('sheet-field-portrait')).dy),
      );
      await tap(tester, 'sheet-remove-tags');
      expect(head, _before.replaceFirst('tags: [a, "b, c"]\n', ''));
      // One the note lacks is set as the first edit of it.
      await tap(tester, 'sheet-add');
      await tester.enterText(key('frontmatter-key-field'), 'eyes');
      await tester.enterText(key('frontmatter-value-field'), 'grey');
      await tester.pump();
      await tap(tester, 'frontmatter-save');
      expect(head, contains('\neyes: grey\n---'));
    });
  });

  testWidgets('the file of a field is one of the library, or one of the '
      'device copied in under its own name (#1604)', (tester) async {
    late Directory dir;
    late File outside;
    await tester.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('niman_sheet_file_');
      outside = File(p.join(dir.path, 'Diary.pdf'))..writeAsStringSync('x');
    });
    addTearDown(() => dir.delete(recursive: true));
    final root = p.join(dir.path, 'library');
    final services = NoteServices(
      libraryRoot: root,
      findNotes: (_) async => ['Books/Dune.epub', 'Arrakis.md'],
      pickImagePath: () async => outside.path,
      importImage: (_, _) async => 'assets/ab12.pdf',
    );
    String? link;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => link = await pickSheetFile(
                context,
                title: 'Diary',
                note: 'Arrakis.md',
                services: services,
                files: WhiteboardFiles(
                  root: () => root,
                  services: () => services,
                  attachmentsFolder: () => 'assets',
                  messenger: () => null,
                ),
              ),
              child: const Text('pick'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    // The note itself is not offered.
    expect(find.textContaining('Arrakis'), findsNothing);
    await tester.tap(find.textContaining('Dune'));
    await tester.pumpAndSettle();
    expect(link, '[[Dune.epub]]');

    link = null;
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await tester.tap(key('whiteboard-note-picker-device'));
    // Whether it is there is asked of the disk.
    for (var turn = 0; turn < 500 && link == null; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }
    expect(link, '[[ab12.pdf|Diary.pdf]]');
  });

  group('in the shell', () {
    late FakeLibrarySession controller;
    late Directory dir;

    setUp(() async {
      controller = FakeLibrarySession();
      // The open note is read off the disk.
      dir = await Directory.systemTemp.createTemp('niman_sheet_');
    });

    tearDown(() async {
      await controller.close();
      await controller.dispose();
      await dir.delete(recursive: true);
    });

    const ilde =
        '---\ntype: character\nage: 31\nhome:\n---\n\nThe last keeper.\n';

    Future<void> boot(WidgetTester tester, Size size) async {
      setSurfaceSize(tester, size);
      await controller.open(dir.path, create: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
            windowControllerProvider.overrideWithValue(FakeWindowController()),
          ],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await settle(tester);
      await ensureProjectType(controller, AppStrings.novelType);
      Future<void> note(String name, String content) async {
        File(p.join(dir.path, '$name.md')).writeAsStringSync(content);
        await controller.createNote(
          parentPath: '',
          name: name,
          content: content,
        );
      }

      await note(
        'Orsa',
        '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
      );
      await note('Ilde', ilde);
      await note('Port Cinder', '---\ntype: place\n---\n');
      await note(
        'Arrival',
        '---\ntype: scene\npov: "[[Ilde]]"\nwhen: 16 Frost\n---\n',
      );
      await settle(tester);
    }

    Future<void> tap(WidgetTester tester, String name) async {
      await tester.ensureVisible(key(name));
      await tester.tap(key(name));
      await settle(tester);
    }

    Future<void> open(WidgetTester tester, String name) async {
      await tester.tap(noteRow(name));
      // Read off the disk on an isolate: real turns, until it is there.
      for (var turn = 0; turn < 200; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        if (find.byType(MarkdownSourceView).evaluate().isNotEmpty) break;
      }
      expect(find.byType(MarkdownSourceView), findsOneWidget);
      await settle(tester);
    }

    testWidgets('it is beside the text where there is room, folds to a line '
        'over it, and its edits are undone', (tester) async {
      await boot(tester, const Size(1500, 900));
      await open(tester, 'Ilde.md');
      expect(key('note-sheet-beside'), findsOneWidget);
      expect(key('frontmatter-fields'), findsNothing);
      // The scene that is told from her side.
      expect(key('sheet-named-by-Arrival.md'), findsOneWidget);
      expect(find.text('16 Frost'), findsOneWidget);

      await tap(tester, 'sheet-pick-home');
      expect(key('project-note-Ilde.md'), findsNothing);
      await tap(tester, 'project-note-Port Cinder.md');
      await settle(tester);
      expect(find.text('Port Cinder'), findsWidgets);
      expect(key('sheet-link-home-0'), findsOneWidget);

      String text() => tester
          .widget<MarkdownSourceView>(find.byType(MarkdownSourceView))
          .buffer
          .text;
      expect(text(), ilde.replaceFirst('home:', 'home: "[[Port Cinder]]"'));
      // One edit, one step back; and the sheet reads the text as it is.
      tester
          .widget<MarkdownSourceView>(find.byType(MarkdownSourceView))
          .surface!
          .undo();
      await settle(tester);
      expect(text(), ilde);
      expect(key('sheet-link-home-0'), findsNothing);

      await tap(tester, 'note-sheet-toggle');
      expect(key('note-sheet-beside'), findsNothing);
      expect(key('note-sheet-above'), findsOneWidget);
      expect(key('sheet-field-home'), findsNothing);
      await tap(tester, 'note-sheet-toggle');
      expect(key('note-sheet-beside'), findsOneWidget);
    });

    testWidgets('it is above the text on a phone, and a link of it can be a '
        'note made there', (tester) async {
      await boot(tester, const Size(400, 900));
      await open(tester, 'Ilde.md');
      expect(key('note-sheet-beside'), findsNothing);
      expect(key('note-sheet-above'), findsOneWidget);
      await tap(tester, 'sheet-pick-home');
      await tester.enterText(key('project-note-filter'), 'Orsa Lighthouse');
      await tester.pump();
      await tap(tester, 'project-make-place');
      await settle(tester);
      expect(
        controller.contentOf('World/Orsa Lighthouse.md'),
        contains('type: place'),
      );
      // The note stayed where it was, and has the link.
      expect(find.text('Orsa Lighthouse'), findsWidgets);
      expect(key('sheet-link-home-0'), findsOneWidget);
    });

    testWidgets('a type with no template for the note says so', (tester) async {
      await boot(tester, const Size(1500, 900));
      final templates = await (await controller.templateSource)!.templates();
      final character = templates.firstWhere(
        (it) => it.name.endsWith('/${AppStrings.novelCharacter}'),
      );
      await controller.ops!.delete(character.path);
      controller.notify();
      await settle(tester);
      await open(tester, 'Ilde.md');
      expect(key('note-sheet-beside'), findsNothing);
      expect(
        find.text(AppStrings.sheetNoTemplate('character')),
        findsOneWidget,
      );
      expect(key('frontmatter-fields'), findsOneWidget);
    });

    testWidgets('a note outside a project keeps its panel', (tester) async {
      await boot(tester, const Size(1500, 900));
      unawaited(controller.ops!.delete('Orsa.md'));
      controller.notify();
      await settle(tester);
      await open(tester, 'Ilde.md');
      expect(key('frontmatter-fields'), findsOneWidget);
      expect(key('note-sheet-beside'), findsNothing);
    });
  });
}
