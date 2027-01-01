// "Search in this folder" (#1462): a folder's menu opens Search with the
// folder's `in:` typed in and the caret after it, on the wide shell and on
// the phone's.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

Note _row({required bool isDir}) => Note(
  id: 1,
  path: 'Row',
  parent: 0,
  name: 'Row',
  nameKey: nameSortKey('Row'),
  isDir: isDir,
  size: 0,
  modified: DateTime(2026),
  created: DateTime(2026),
  pinned: false,
);

void main() {
  Set<String> values(Note note, Features features) => {
    for (final group in rowMenuGroups(
      note,
      isQuickNote: false,
      features: features,
    ))
      for (final entry in group) entry.value,
  };

  group('the entry', () {
    test('is on a folder and not on a note', () {
      expect(
        values(_row(isDir: true), const Features()),
        contains(searchInFolderAction),
      );
      expect(
        values(_row(isDir: false), const Features()),
        isNot(contains(searchInFolderAction)),
      );
    });

    test('goes with the Search feature', () {
      final off = const Features().withSwitch(LibraryFeature.search, on: false);
      expect(
        values(_row(isDir: true), off),
        isNot(contains(searchInFolderAction)),
      );
    });
  });

  group('in the shell', () {
    late FakeLibrarySession controller;
    late FakeFilePicker filePicker;
    late UnsavedTracker unsaved;

    setUp(() {
      controller = FakeLibrarySession();
      filePicker = useFakeFilePicker();
      unsaved = UnsavedTracker();
    });

    Future<void> pumpShell(WidgetTester tester, Size size) async {
      setSurfaceSize(tester, size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            unsavedTrackerProvider.overrideWithValue(unsaved),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
            windowControllerProvider.overrideWithValue(
              FakeWindowController(customTitleBar: true),
            ),
          ],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, filePicker);
    }

    Future<void> searchInFolder(WidgetTester tester, String folder) async {
      await tester.longPress(noteRow(folder));
      await settle(tester);
      final item = find.byKey(const Key('menu-search-folder'));
      await tester.ensureVisible(item);
      await settle(tester);
      await tester.tap(item);
      await settle(tester);
    }

    TextEditingController box(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('search-query')),
            matching: find.byType(EditableText),
          ),
        )
        .controller;

    for (final (name, size) in [
      ('wide', const Size(1200, 900)),
      ('phone', const Size(390, 844)),
    ]) {
      testWidgets('$name: the box holds the folder, the caret after it', (
        tester,
      ) async {
        await pumpShell(tester, size);
        await controller.createFolder(parentPath: '', name: 'Docs');
        await settle(tester);

        await searchInFolder(tester, 'Docs');

        final text = box(tester);
        expect(text.text, 'in:Docs ');
        expect(text.selection, const TextSelection.collapsed(offset: 8));
        // Ready to type: the field has the focus.
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).first)
              .focusNode
              .hasFocus,
          isTrue,
        );
        // The scope is the filter of the grammar, nothing else.
        final query = parseQuery(text.text);
        expect(query.filters.single.value, 'Docs');
        expect(query.hasWords, isFalse);
      });

      testWidgets('$name: a name with a space is quoted', (tester) async {
        await pumpShell(tester, size);
        await controller.createFolder(parentPath: '', name: 'My notes');
        await settle(tester);

        await searchInFolder(tester, 'My notes');

        expect(box(tester).text, 'in:"My notes" ');
        expect(parseQuery(box(tester).text).filters.single.value, 'My notes');
      });
    }
  });

  group('on the search screen', () {
    testWidgets('a second ask replaces what was typed', (tester) async {
      final requests = ValueNotifier<SearchRequest?>(null);
      addTearDown(requests.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchScreen(
              controller: FakeLibrarySession(),
              onOpenNote: (_) {},
              source: FakeSearchSource(),
              requests: requests,
            ),
          ),
        ),
      );
      final box = find.byKey(const Key('search-query'));
      requests.value = SearchRequest.inFolder('Docs');
      await tester.pump();
      await tester.pump();
      await tester.enterText(box, 'in:Docs plans');
      requests.value = SearchRequest.inFolder('My notes/2026');
      await tester.pump();
      await tester.pump();
      final text = tester.widget<TextField>(box).controller!;
      expect(text.text, 'in:"My notes/2026" ');
      expect(text.selection, TextSelection.collapsed(offset: text.text.length));
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('a request made before the screen mounted is typed in', (
      tester,
    ) async {
      final requests = ValueNotifier<SearchRequest?>(
        SearchRequest.inFolder('Docs'),
      );
      addTearDown(requests.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchScreen(
              controller: FakeLibrarySession(),
              onOpenNote: (_) {},
              source: FakeSearchSource(),
              requests: requests,
            ),
          ),
        ),
      );
      await tester.pump();
      final field = tester.widget<TextField>(
        find.byKey(const Key('search-query')),
      );
      expect(field.controller!.text, 'in:Docs ');
      expect(field.focusNode!.hasFocus, isTrue);
      await tester.pump(const Duration(milliseconds: 500));

      // The shell keeps the last request; a screen that mounts later (another
      // layout, a library opened again) does not answer it again.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchScreen(
              controller: FakeLibrarySession(),
              onOpenNote: (_) {},
              source: FakeSearchSource(),
              requests: requests,
            ),
          ),
        ),
      );
      await tester.pump();
      final again = tester.widget<TextField>(
        find.byKey(const Key('search-query')),
      );
      expect(again.controller!.text, isEmpty);
      expect(again.focusNode!.hasFocus, isFalse);
    });
  });
}
