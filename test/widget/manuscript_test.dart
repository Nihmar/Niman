// #1592: the Manuscript on screen — columns and a list on a wide window, the
// list on a phone; every action is an edit of the note, and the scenes are
// what the index says of them.
import 'dart:async';

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_kind.dart';
import 'package:niman/src/ui/projects/manuscript/manuscript_read.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

const _book = '''
---
type: manuscript
---

# Part one

## The keeper

Slow, all fog.

- [[Arrival]]
- check the tide tables
- [[Gone]]

## The harbour

- [[The lamp]]
''';

final class _Host implements NoteKindHost {
  new(this.value, this.projects, this.root);

  final String root;

  String value;
  final List<String> edits = [];
  final List<String> followed = [];
  VoidCallback? changed;

  @override
  final ProjectSheets? projects;

  @override
  String get text => value;

  @override
  void applyEdit(String newText) {
    edits.add(newText);
    value = newText;
    changed?.call();
  }

  @override
  String? get libraryRoot => root;

  @override
  String get notePath => '$root/Manuscript.md';

  @override
  String get attachmentsFolder => '';

  @override
  LinkType get linkType => LinkType.wikilink;

  @override
  Future<String?> resolveEmbed(String target) async => null;

  @override
  void openLink(BuildContext context, String href) => followed.add(href);

  @override
  void openWikiLink(BuildContext context, String inner) => followed.add(inner);

  @override
  VoidCallback? get showMarkdown => null;
}

void main() {
  late FakeLibrarySession controller;
  late ProjectsState state;
  late _Host host;
  late List<String> opened;

  Finder key(String name) => find.byKey(Key(name));

  Future<void> scene(String name, String head, {String text = ''}) =>
      controller.createNote(
        parentPath: '',
        name: name,
        content: '---\ntype: scene\n$head---\n$text\n',
      );

  Future<void> boot(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    String text = _book,
    String root = '/library',
  }) async {
    setSurfaceSize(tester, size);
    controller = FakeLibrarySession();
    addTearDown(() async {
      state.dispose();
      await controller.close();
      await controller.dispose();
    });
    await controller.open(root, create: true);
    await ensureProjectType(controller, AppStrings.novelType);
    await controller.createNote(
      parentPath: '',
      name: 'Orsa',
      content: '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
    );
    await scene(
      'Arrival',
      'pov: "[[Ilde]]"\nstatus: ${AppStrings.novelDraft}\nwhen: 16 Frost\n',
      text: 'She comes in the fog.',
    );
    await scene('The lamp', 'status: ${AppStrings.novelIdea}\n', text: 'Dark.');
    await scene('Loose', 'status: ${AppStrings.novelIdea}\n', text: 'One two');
    state = ProjectsState(controller);
    opened = [];
    host = _Host(
      text,
      ProjectSheets(
        state: state,
        pickLink: (_, _, _) async => null,
        make: (_, _, template, title) async {
          await scene(title, '');
          return '$title.md';
        },
        linkTo: (path) async => '[[${path.replaceAll('.md', '')}]]',
        openNote: opened.add,
      ),
      root,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              host.changed = () => setState(() {});
              return ManuscriptKindGui().buildBody(context, host);
            },
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await settle(tester);
  }

  Finder column(int index) =>
      find.byKey(const Key('kanban-column-name')).at(index);

  group('its book (#1594)', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('niman_read_'));
    tearDown(() => dir.deleteSync(recursive: true));

    /// Gives the read of the scenes, on an isolate, its turns.
    Future<void> comes(WidgetTester tester, Finder finder) async {
      for (var turn = 0; turn < 500 && finder.evaluate().isEmpty; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await settle(tester);
      expect(finder, findsOneWidget);
    }

    for (final wide in [true, false]) {
      testWidgets('is read, with the names of its scenes when asked, '
          '${wide ? 'on a wide window' : 'on a phone'}', (tester) async {
        for (final (name, text) in [
          ('Arrival', 'Fog.'),
          ('The lamp', 'Dark.'),
        ]) {
          File('${dir.path}/$name.md')
              .writeAsStringSync('---\na: b\n---\n$text');
        }
        await boot(
          tester,
          size: wide ? const Size(1400, 900) : const Size(400, 800),
          root: dir.path,
        );
        await (wide
            ? tester.tap(find.text(AppStrings.noteModeRead))
            : tester.tap(key('manuscript-reads')));
        final fog = find.textContaining('Fog.', findRichText: true);
        await comes(tester, fog);
        expect(
          find.textContaining('The keeper', findRichText: true),
          findsOneWidget,
        );
        // A line that is no scene is not in the book.
        expect(find.textContaining('tide', findRichText: true), findsNothing);
        final title = find.textContaining('Arrival', findRichText: true);
        expect(title, findsNothing);
        await tester.tap(key('manuscript-scene-titles'));
        await comes(tester, title);
        expect(host.value, contains('scene_titles: true'));
        await tester.tap(key('manuscript-scene-titles'));
        await settle(tester);
        expect(host.value, isNot(contains('scene_titles')));
        expect(tester.takeException(), isNull);
        // The next test starts from the columns, as the session does.
        await (wide
            ? tester.tap(find.text(AppStrings.manuscriptColumns))
            : tester.tap(key('manuscript-reads')));
        await settle(tester);
      });
    }
  });

  group('in columns', () {
    testWidgets('a chapter is a column and a scene a card, with what its note '
        'says', (tester) async {
      await boot(tester);
      expect(tester.widget<Text>(column(0)).data, 'The keeper');
      expect(find.text('Part one'), findsNWidgets(2));
      expect(find.text('Slow, all fog.'), findsOneWidget);
      expect(find.text('Arrival'), findsOneWidget);
      expect(find.textContaining('16 Frost'), findsOneWidget);
      expect(
        find.textContaining('Ilde · ${AppStrings.novelDraft}'),
        findsOneWidget,
      );
      // One whose note is gone, and a line that is no scene, are there.
      expect(find.text('Gone'), findsOneWidget);
      expect(find.text('check the tide tables'), findsOneWidget);
      // No box, no limit, no fold.
      expect(key('kanban-card-box'), findsNothing);
      await tester.tap(key('kanban-column-menu').first);
      await settle(tester);
      expect(key('kanban-column-limit'), findsNothing);
      expect(key('kanban-column-collapse'), findsNothing);
      await tester.tapAt(Offset.zero);
      await settle(tester);

      await tester.tap(find.text('Arrival'));
      await settle(tester);
      expect(host.followed, ['Arrival']);
      expect(host.edits, isEmpty);
    });

    testWidgets('a scene is made with its line, a chapter is added and moved, '
        'and each is one edit', (tester) async {
      await boot(tester);
      await tester.tap(find.text(AppStrings.newNoteTitle).last);
      await settle(tester);
      await tester.enterText(find.byType(TextField).last, 'Fog');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(controller.contentOf('Fog.md'), contains('type: scene'));
      expect(host.value, '$_book- [[Fog]]\n');
      expect(host.edits, hasLength(1));

      await tester.tap(key('kanban-column-menu').first);
      await settle(tester);
      await tap(tester, 'kanban-column-right');
      expect(host.edits, hasLength(2));
      expect(
        host.value.indexOf('## The harbour'),
        lessThan(host.value.indexOf('## The keeper')),
      );
    });

    testWidgets('a scene in no chapter is dragged into one, and one is '
        'dragged out', (tester) async {
      await boot(tester);
      expect(key('manuscript-unplaced-Loose.md'), findsOneWidget);
      expect(key('manuscript-unplaced-Arrival.md'), findsNothing);
      Future<void> drag(Finder from, Offset to) async {
        final gesture = await tester.startGesture(
          tester.getCenter(from),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(to);
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(to + const Offset(1, 1));
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.up();
        await settle(tester);
      }

      await drag(
        find.text('Loose'),
        tester.getCenter(find.text('The lamp')) + const Offset(0, 60),
      );
      expect(host.value, '$_book- [[Loose]]\n');
      expect(key('manuscript-unplaced-Loose.md'), findsNothing);

      await drag(
        find.text('Loose'),
        tester.getCenter(key('manuscript-not-placed')),
      );
      expect(host.value, _book);
      expect(key('manuscript-unplaced-Loose.md'), findsOneWidget);
      expect(controller.contentOf('Loose.md'), contains('One two'));
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('a scene in no chapter is put in one from a menu', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(
        find.descendant(
          of: key('manuscript-unplaced-Loose.md'),
          matching: find.byIcon(Icons.add),
        ),
      );
      await settle(tester);
      await tap(tester, 'manuscript-place-1');
      expect(host.value, '$_book- [[Loose]]\n');
    });
  });

  group('as a list', () {
    testWidgets('on a wide window it is filtered, ordered and grouped, and '
        'the note is not touched', (tester) async {
      await boot(tester);
      await tester.tap(find.text(AppStrings.manuscriptList));
      await settle(tester);
      addTearDown(() async {});
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Arrival'), lessThan(top('The lamp')));
      expect(find.text('check the tide tables'), findsOneWidget);
      expect(key('manuscript-handle-0-0'), findsOneWidget);

      await tap(tester, 'manuscript-by-name');
      expect(key('manuscript-handle-0-0'), findsNothing);
      await tap(tester, 'manuscript-group');
      await tap(tester, 'manuscript-group-status');
      // In the order of the choices: the idea before the draft.
      expect(top('The lamp'), lessThan(top('Arrival')));
      expect(find.text('${AppStrings.novelIdea} (1)'), findsOneWidget);
      // The one that says nothing is last.
      expect(top('Gone'), greaterThan(top('Arrival')));

      await tester.enterText(key('manuscript-filter'), 'ilde');
      await settle(tester);
      expect(find.text('Arrival'), findsOneWidget);
      expect(find.text('Gone'), findsNothing);
      expect(host.edits, isEmpty);
      await tester.tap(find.text(AppStrings.manuscriptColumns));
      await settle(tester);
      // The list is as it was left, and its field says so.
      await tester.tap(find.text(AppStrings.manuscriptList));
      await settle(tester);
      expect(find.widgetWithText(TextField, 'ilde'), findsOneWidget);
      expect(find.text('Gone'), findsNothing);
      await tester.enterText(key('manuscript-filter'), '');
      await settle(tester);
      expect(find.text('Gone'), findsOneWidget);
      // Back to the columns, for the tests after.
      await tester.tap(find.text(AppStrings.manuscriptColumns));
      await settle(tester);
    });

    testWidgets('on a phone a scene is moved by its handle and from a sheet, '
        'and taken out', (tester) async {
      await boot(tester, size: const Size(400, 900));
      expect(key('manuscript-mode'), findsNothing);
      expect(find.text('Part one'), findsOneWidget);

      final handle = await tester.startGesture(
        tester.getCenter(key('manuscript-handle-0-0')),
      );
      await tester.pump(const Duration(milliseconds: 50));
      final way =
          tester.getCenter(key('manuscript-handle-1-0')).dy +
          20 -
          tester.getCenter(key('manuscript-handle-0-0')).dy;
      // As a finger goes: the list decides by the places it passes.
      for (var step = 0; step < 40; step++) {
        await handle.moveBy(Offset(0, way / 40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await handle.up();
      await settle(tester);
      final moved = _book.replaceFirst('- [[Arrival]]\n', '');
      expect(host.value, '$moved- [[Arrival]]\n');

      await tester.longPress(find.text('Arrival'));
      await settle(tester);
      expect(key('kanban-card-edit'), findsNothing);
      await tap(tester, 'kanban-move-to-0');
      expect(
        host.value,
        _book
            .replaceFirst('- [[Arrival]]\n', '')
            .replaceFirst('- [[Gone]]\n', '- [[Gone]]\n- [[Arrival]]\n'),
      );

      await tester.longPress(find.text('Arrival'));
      await settle(tester);
      await tap(tester, 'kanban-card-delete');
      expect(host.value, moved);
      expect(controller.contentOf('Arrival.md'), contains('She comes'));
      await tester.scrollUntilVisible(
        key('manuscript-unplaced-Arrival.md'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
    });

    testWidgets('a chapter named while the note changes is not lost', (
      tester,
    ) async {
      await boot(tester, size: const Size(400, 900));
      Future<void> name(String name, {required String meanwhile}) async {
        await tester.enterText(find.byType(TextField).last, name);
        host.applyEdit(host.value.replaceFirst('## ', '## $meanwhile\n\n## '));
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settle(tester);
      }

      await tap(tester, 'manuscript-chapter-menu-1');
      await tap(tester, 'manuscript-chapter-rename');
      await name('The quay', meanwhile: 'Before');
      expect(host.value, contains('## The quay\n\n- [[The lamp]]'));
      expect(host.value, contains('## Before\n\n## The keeper'));

      await tap(tester, 'manuscript-add-chapter');
      await name('The end', meanwhile: 'Earlier');
      expect(host.value, contains('## The end'));
      expect(host.value, contains('## Earlier'));
    });

    testWidgets('on a phone a chapter is renamed, moved and added, and a scene '
        'made in it', (tester) async {
      await boot(tester, size: const Size(400, 900));
      await tap(tester, 'manuscript-chapter-menu-1');
      await tap(tester, 'manuscript-chapter-up');
      expect(
        host.value.indexOf('## The harbour'),
        lessThan(host.value.indexOf('## The keeper')),
      );
      await tap(tester, 'manuscript-add-scene-0');
      await tester.enterText(find.byType(TextField).last, 'Fog');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(host.value, contains('- [[The lamp]]\n- [[Fog]]\n'));
    });
  });

  testWidgets('outside a project it is no empty page after another was read', (
    tester,
  ) async {
    await boot(tester, size: const Size(400, 900));
    await tap(tester, 'manuscript-reads');
    expect(find.byType(ManuscriptRead), findsOneWidget);
    unawaited(controller.ops!.delete('Orsa.md'));
    controller.notify();
    await settle(tester);
    expect(find.byType(ManuscriptRead), findsNothing);
    expect(find.text('Arrival'), findsOneWidget);
    // One of a project is read, as it was left.
    await controller.createNote(
      parentPath: '',
      name: 'Orsa',
      content: '---\ntype: project\nproject: ${AppStrings.novelType}\n---\n',
    );
    controller.notify();
    await settle(tester);
    expect(find.byType(ManuscriptRead), findsOneWidget);
    await tap(tester, 'manuscript-reads');
  });

  testWidgets('outside a project the book is shown, and scenes are moved but '
      'not made', (tester) async {
    await boot(tester, size: const Size(400, 900));
    unawaited(controller.ops!.delete('Orsa.md'));
    controller.notify();
    await settle(tester);
    expect(find.text('Arrival'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.add).first,
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });
}
