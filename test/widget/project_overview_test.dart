// #1593: what a project note opens on — its Overview, in two columns or one,
// each of its rows leading to the notes it counts; and the note's own text.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/overview_blocks.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/indexed_library.dart';
import '../fakes/phone_nav.dart';
import '../fakes/shell_harness.dart';

const _notes = {
  'Tides/Tides.md':
      '---\ntype: project\nproject: TYPE\ngoal: 20\n---\nA light goes *out*.\n',
  'Tides/Manuscript.md':
      '---\ntype: manuscript\n---\n\n## Low water\n\n- [[Fog]]\n',
  'Tides/Scenes/Fog.md':
      '---\ntype: scene\nstatus: IDEA\npov: "[[Ilde]]"\n---\nShe comes.\n',
  'Tides/Scenes/Loose.md': '---\ntype: scene\n---\n',
  'Tides/Scenes/Lost.md': '---\ntype: scene\n---\n',
  'Tides/Characters/Ilde.md': '---\ntype: character\n---\n',
  'Tides/Characters/Oste.md': '---\ntype: character\n---\n',
};

const _series = {
  'Cycle/Cycle.md': '---\ntype: project\n---\n',
  'Salt/Salt.md': '---\ntype: project\npart_of: "[[Cycle]]"\n---\n',
  'Salt/Storm.md': '---\ntype: scene\n---\nFour words of it.\n',
};

void main() {
  late FakeLibrarySession controller;
  late Directory dir;
  IndexedLibrary? index;

  Finder key(String name) => find.byKey(Key(name));

  Future<void> write(Map<String, String> notes) async {
    for (final MapEntry(key: path, value: text) in notes.entries) {
      final cut = path.lastIndexOf('/');
      final content = text
          .replaceFirst('TYPE', AppStrings.novelType)
          .replaceFirst('IDEA', AppStrings.novelIdea);
      final _ = await controller.ensureFolder(path.substring(0, cut));
      await controller.createNote(
        parentPath: path.substring(0, cut),
        name: path.substring(cut + 1, path.length - 3),
        content: content,
      );
      File(p.joinAll([dir.path, ...path.split('/')]))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }
  }

  setUp(() async {
    controller = FakeLibrarySession();
    // A real directory: the open note is read off the disk.
    dir = Directory.systemTemp.createTempSync('niman_overview_');
    await controller.open(dir.path, create: true);
    await ensureProjectType(controller, AppStrings.novelType);
    await write(_notes);
  });

  tearDown(() async {
    await index?.db.close();
    index = null;
    await controller.close();
    await controller.dispose();
    dir.deleteSync(recursive: true);
  });

  Future<void> boot(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: ['Name the winds [[Tides]]', 'Milk']),
          ),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await settle(tester);
  }

  /// Gives the read of the open note, on an isolate, its turns until
  /// [finder] has something.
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

  /// Waits until the note at [path] was saved with [text] in it: a save looks
  /// at the file first, which is real I/O.
  Future<void> written(WidgetTester tester, String path, String text) async {
    for (
      var turn = 0;
      turn < 500 && !controller.contentOf(path)!.contains(text);
      turn++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await settle(tester);
  }

  testWidgets('on a wide window it says what the project holds, and leads '
      'there', (tester) async {
    await boot(tester, const Size(1500, 1100));
    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Tides');
    await comes(tester, key('overview-check-loose'));
    expect(find.textContaining('A light goes', findRichText: true), findsOne);
    expect(find.text(AppStrings.projectWordsOf(2, 20)), findsOneWidget);
    expect(find.text('10%'), findsOneWidget);
    expect(find.text('1. Low water'), findsOneWidget);
    // The tasks that link the project's note, and no other.
    // The links of the tasks follow the index after a moment.
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.textContaining('Name the winds'), findsOneWidget);
    expect(find.textContaining('Milk'), findsNothing);
    final chapters = tester.getTopLeft(key('overview-chapter-0'));
    expect(
      tester.getTopLeft(key('overview-check-loose')).dx,
      greaterThan(chapters.dx),
    );

    // Two scenes: it asks which. One character: it opens.
    await tap(tester, 'overview-check-loose');
    expect(key('project-note-Tides/Scenes/Loose.md'), findsOneWidget);
    expect(key('project-note-Tides/Scenes/Fog.md'), findsNothing);
    await tap(tester, 'project-note-Tides/Scenes/Lost.md');
    expect(key('project-overview'), findsNothing);
    await tap(tester, 'project-bar-overview');
    await comes(tester, key('overview-check-alone'));
    await tap(tester, 'overview-check-alone');
    expect(key('project-overview'), findsNothing);

    // The timeline is on the same note, until the Overview is asked for.
    await tap(tester, 'project-bar-timeline');
    await comes(tester, key('timeline'));
    expect(key('project-overview'), findsNothing);
    await tap(tester, 'project-bar-overview');
    await comes(tester, key('project-overview'));
    expect(key('timeline'), findsNothing);

    // The pencil is the note as Markdown. Opened again, the note is read again.
    await comes(tester, key('kind-edit-raw'));
    await tap(tester, 'kind-edit-raw');
    expect(key('project-overview'), findsNothing);
    await tap(tester, 'kind-show-list');
    expect(key('project-overview'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('the project’s own pages open with the side panel shut, its '
      'other notes have it', (tester) async {
    await boot(tester, const Size(1500, 1100));
    final dock = key('right-dock');
    // A page of the project shows its toggle to the Markdown.
    Future<void> page(String name) async {
      await tester.tap(key(name));
      await tester.pump();
      // Not there while the note is read either.
      expect(dock, findsNothing);
      await comes(tester, key('kind-edit-raw'));
      expect(dock, findsNothing);
    }

    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Tides');
    await comes(tester, key('project-overview'));
    expect(dock, findsNothing);
    await page('project-bar-manuscript');
    await page('project-bar-timeline');
    // Its Markdown is a note's, and has the panel as the notes do.
    await tap(tester, 'kind-edit-raw');
    expect(dock, findsOneWidget);
    await tap(tester, 'kind-show-list');
    expect(dock, findsNothing);
    // Asked for there, it is there.
    await tester.tap(key('dock-toggle').first);
    await settle(tester);
    expect(dock, findsOneWidget);

    // For that page alone.
    await tap(tester, 'project-bar-manuscript');
    await comes(tester, find.text('Low water'));
    expect(dock, findsNothing);
    await tap(tester, 'project-bar-Tides/Characters');
    await tap(tester, 'project-note-Tides/Characters/Oste.md');
    await comes(tester, dock);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('a series has its books, and each leads back to it (#1602)', (
    tester,
  ) async {
    await write(_series);
    await boot(tester, const Size(1500, 1100));
    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Cycle');
    await comes(tester, key('overview-part-Salt'));
    // Its own words are its book's.
    expect(find.text(AppStrings.wordCount(4)), findsOneWidget);
    await tap(tester, 'overview-part-Salt');
    await comes(tester, key('overview-whole'));
    expect(find.text('${AppStrings.projectPartOf}: Cycle'), findsOneWidget);
    await tap(tester, 'overview-whole');
    await comes(tester, key('overview-customise'));
    await tap(tester, 'overview-customise');
    await comes(tester, key('overview-part-Salt'));
    expect(key('overview-customise'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('a book is put in a series from its Overview, and the books in '
      'their order', (tester) async {
    await write({..._series, 'Ash/Ash.md': '---\ntype: project\n---\n'});
    await boot(tester, const Size(1500, 1100));
    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Ash');
    await comes(tester, key('overview-part-of'));
    expect(key('overview-whole'), findsNothing);
    await tap(tester, 'overview-part-of');
    // Not itself.
    expect(key('overview-part-of-Ash'), findsNothing);
    await tap(tester, 'overview-part-of-Cycle');
    await comes(tester, key('overview-whole'));
    expect(
      await controller.readNote('Ash/Ash.md'),
      contains('part_of: "[[Cycle]]"'),
    );

    await tap(tester, 'overview-whole');
    await comes(tester, key('overview-part-Ash'));
    double top(String name) => tester.getTopLeft(key('overview-part-$name')).dy;
    expect(top('Ash'), lessThan(top('Salt')));
    await tester.timedDrag(
      key('overview-part-drag-Salt'),
      const Offset(0, -80),
      const Duration(milliseconds: 400),
    );
    await settle(tester);
    expect(top('Salt'), lessThan(top('Ash')));
    expect(
      await controller.readNote('Cycle/Cycle.md'),
      contains('parts: ["[[Salt]]", "[[Ash]]"]'),
    );
    expect(tester.takeException(), isNull);
    // The open note has read what was written, and does not write over it.
    await tap(tester, 'kind-edit-raw');
    await comes(tester, find.textContaining('parts: [', findRichText: true));
    await tap(tester, 'kind-show-list');
    await tap(tester, 'overview-customise');
    await tap(tester, 'panel-down-0');
    await tap(tester, 'overview-done');
    await comes(tester, key('overview-part-Salt'));
    await tester.pump(const Duration(seconds: 31));
    await written(tester, 'Cycle/Cycle.md', 'show: projects');
    expect(
      await controller.readNote('Cycle/Cycle.md'),
      allOf(
        contains('parts: ["[[Salt]]", "[[Ash]]"]'),
        contains('show: projects'),
      ),
    );

    // And out of it again.
    await tap(tester, 'project-row-Ash');
    await comes(tester, key('overview-whole'));
    await tap(tester, 'overview-part-of');
    await tap(tester, 'overview-part-of-');
    expect(key('overview-whole'), findsNothing);
    expect(await controller.readNote('Ash/Ash.md'), isNot(contains('part_of')));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('customised, its panels are blocks of the note, and without them '
      'it is back (#1600)', (tester) async {
    index = IndexedLibrary(controller);
    await index!.reindex();
    // All the notes were made in the same second.
    await index!.db.customStatement(
      "UPDATE notes SET modified = modified + 9 WHERE name = 'Fog.md'",
    );
    await boot(tester, const Size(1500, 2400));
    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Tides');
    await comes(tester, key('overview-customise'));
    final said = [
      AppStrings.projectWordsOf(2, 20),
      '1. Low water',
      AppStrings.overviewLast,
      AppStrings.overviewLoose,
      AppStrings.overviewAlone,
      AppStrings.novelIdea,
      'She comes.',
    ];
    for (final text in said) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    // To look at the panels writes nothing; to move one does.
    await tap(tester, 'overview-customise');
    await comes(tester, key('overview-check-loose'));
    expect(key('overview-customise'), findsNothing);
    expect(key('view-block'), findsNWidgets(6));
    await tap(tester, 'overview-done');
    expect(await controller.readNote('Tides/Tides.md'), isNot(contains('```')));
    await tap(tester, 'overview-customise');
    await tap(tester, 'panel-up-1');
    await tap(tester, 'overview-undo');
    expect(await controller.readNote('Tides/Tides.md'), isNot(contains('```')));
    await tap(tester, 'panel-up-1');
    await tap(tester, 'overview-done');
    await comes(tester, key('overview-check-loose'));
    expect(key('view-block'), findsNWidgets(6));
    for (final text in said) {
      // The outline beside it has the title too.
      expect(find.text(text, findRichText: true), findsWidgets, reason: text);
    }
    expect(key('view-row-Tides/Characters/Oste.md'), findsOneWidget);
    // Those half as wide are side by side.
    final last = tester.getTopLeft(key('view-card-Tides/Scenes/Fog.md'));
    final counts = tester.getTopLeft(key('view-count-${AppStrings.novelIdea}'));
    expect(counts.dx, greaterThan(last.dx + 200));
    expect(tester.takeException(), isNull);

    await tap(tester, 'overview-check-alone');
    expect(key('project-overview'), findsNothing);
    await tester.pump(const Duration(seconds: 31));
    await written(tester, 'Tides/Tides.md', '```view');
    final own = await controller.readNote('Tides/Tides.md');
    expect(own, contains('```view\nshow: progress\n```'));
    expect(own, contains('A light goes *out*.'));
    expect(hasOwnOverview(own), isTrue);
    expect(hasOwnOverview(own.replaceAll('```view', '```text')), isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('a view of a note is made and changed in its editor, and is '
      'written in the note (#1599)', (tester) async {
    // Outside of a project: the kinds are those the notes of the library say.
    const text = 'All of them.\n\n```view\nfeild: title\n```\n\nEnd.\n';
    await controller.createNote(parentPath: '', name: 'Index', content: text);
    File(p.join(dir.path, 'Index.md')).writeAsStringSync(text);
    index = IndexedLibrary(controller);
    await index!.reindex();
    await boot(tester, const Size(1500, 1100));
    // The place it is on hides its panel.
    await tap(tester, 'rail-files');
    await tap(tester, 'rail-files');
    await tester.tap(find.text('Index.md'));
    await settle(tester);
    // From the read pane, and then from the editor.
    await tap(tester, 'note-mode-read');
    await comes(tester, key('view-block-fix'));
    await tap(tester, 'view-block-fix');
    await comes(tester, key('view-kind-scene'));
    await tap(tester, 'view-kind-scene');
    await tap(tester, 'view-editor-save');
    await comes(tester, key('view-row-Tides/Scenes/Fog.md'));
    await tap(tester, 'note-mode-edit');
    await tester.tap(find.text('WYSIWYG'));
    await comes(tester, key('view-row-Tides/Scenes/Fog.md'));
    await tap(tester, 'view-block-edit');
    await comes(tester, key('view-kind-character'));
    await tap(tester, 'view-kind-character');
    await tap(tester, 'view-kind-scene');
    await tap(tester, 'view-editor-save');
    await comes(tester, key('view-row-Tides/Characters/Ilde.md'));
    await tester.pump(const Duration(seconds: 31));
    await settle(tester);
    expect(
      await controller.readNote('Index.md'),
      'All of them.\n\n```view\nfind: type:character\n```\n\nEnd.\n',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('its panels are changed, taken off and added to in their place '
      '(#1600)', (tester) async {
    index = IndexedLibrary(controller);
    await index!.reindex();
    await boot(tester, const Size(1500, 3000));
    await tap(tester, 'rail-projects');
    await tap(tester, 'project-row-Tides');
    await comes(tester, key('overview-customise'));
    await tap(tester, 'overview-customise');
    await comes(tester, key('panel-edit-3'));
    String name(int at) => tester
        .widget<Text>(
          find.descendant(
            of: key('panel-name-$at'),
            matching: find.byType(Text),
          ),
        )
        .data!;
    // The text of the note is a panel too, with no title to change.
    expect(key('panel-name-0'), findsNothing);
    expect(name(1), AppStrings.courseProgress);
    expect(name(2), AppStrings.overviewLast);

    // One is dragged, one is made whole, one is taken off.
    await tester.timedDrag(
      find.descendant(
        of: find
            .ancestor(of: key('panel-name-1'), matching: find.byType(Row))
            .first,
        matching: find.byIcon(Icons.drag_indicator),
      ),
      const Offset(0, -300),
      const Duration(milliseconds: 400),
    );
    await settle(tester);
    expect(name(0), AppStrings.courseProgress);
    await tap(tester, 'panel-size-2');
    await tap(tester, 'panel-remove-3');

    // One of the kind of note the type has, one of the user's, a text.
    await tap(tester, 'overview-add');
    expect(find.text(AppStrings.overviewPresent), findsWidgets);
    await tap(tester, 'panel-add-place');
    await tap(tester, 'overview-add');
    await tap(tester, 'panel-add-view');
    await comes(tester, key('view-kind-character'));
    await tap(tester, 'view-kind-character');
    await tap(tester, 'view-editor-save');
    await tap(tester, 'overview-add');
    await tap(tester, 'panel-add-text');
    await tester.enterText(key('panel-text'), 'Low tide at *six*.');
    await tap(tester, 'panel-text-save');
    // And the pencil of one.
    await tap(tester, 'panel-name-2');
    await tester.enterText(find.byType(TextField).last, 'Go on');
    await tester.tap(find.text(AppStrings.actionOk));
    await settle(tester);
    await tap(tester, 'overview-done');
    await tester.pump(const Duration(seconds: 31));
    await written(tester, 'Tides/Tides.md', '```view');
    final note = await controller.readNote('Tides/Tides.md');
    expect(note, startsWith('---\ntype: project\n'));
    expect(
      note.substring(note.indexOf('```view')),
      allOf(
        startsWith(
          '```view\nshow: progress\n```\n\nA light goes *out*.\n\n'
          '## Go on\n\n```view\n',
        ),
        contains('limit: 1\n```'),
        isNot(contains('show: counts')),
        contains(
          '```view\nfind: type:place\nlimit: 8\nwidth: half\n```\n\n'
          '```view\nfind: type:character\n```\n\nLow tide at *six*.\n',
        ),
      ),
    );

    // The pencil of a view opens it from the Overview itself.
    final last = find.descendant(
      of: key('view-block').last,
      matching: key('view-block-edit'),
    );
    await comes(tester, last);
    await tester.tap(last);
    await settle(tester);
    await comes(tester, key('view-kind-place'));
    await tap(tester, 'view-kind-place');
    await tap(tester, 'view-editor-save');
    await tester.pump(const Duration(seconds: 31));
    await settle(tester);
    expect(
      await controller.readNote('Tides/Tides.md'),
      allOf(
        contains('A light goes *out*.'),
        contains('find: type:character OR type:place\n'),
      ),
    );

    // And the standard one is a press away.
    await comes(tester, key('overview-customise'));
    await tap(tester, 'overview-customise');
    await tap(tester, 'overview-standard');
    await tap(tester, 'overview-done');
    await comes(tester, key('overview-chapter-0'));
    expect(
      hasOwnOverview(await controller.readNote('Tides/Tides.md')),
      isFalse,
    );
    expect(
      await controller.readNote('Tides/Tides.md'),
      contains('A light goes *out*.\n\nLow tide at *six*.'),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('on a phone it is one column', (tester) async {
    await boot(tester, const Size(400, 800));
    await openPlace(tester, 'projects');
    await tap(tester, 'project-Tides');
    await comes(tester, key('overview-check-loose'));
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(key('overview-check-loose')).dy,
      greaterThan(tester.getTopLeft(key('overview-chapter-0')).dy),
    );
    await tap(tester, 'overview-customise');
    await comes(tester, key('panel-up-1'));
    expect(key('panel-size-1'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });
}
