// #1593: what a project note opens on — its Overview, in two columns or one,
// each of its rows leading to the notes it counts; and the note's own text.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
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

void main() {
  late FakeLibrarySession controller;
  late Directory dir;

  Finder key(String name) => find.byKey(Key(name));

  setUp(() async {
    controller = FakeLibrarySession();
    // A real directory: the open note is read off the disk.
    dir = Directory.systemTemp.createTempSync('niman_overview_');
    await controller.open(dir.path, create: true);
    await ensureNovelType(controller);
    for (final MapEntry(key: path, value: text) in _notes.entries) {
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
  });

  tearDown(() async {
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
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  });
}
