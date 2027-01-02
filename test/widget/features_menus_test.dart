// #1109: the menus and the dock leave out what a feature that is off owns,
// from the same answer the palette gives — the tree row's entries, the
// ☰ menu's groups, the dock's journal pane.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/app_menu.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/row_menu_pointer.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/workspace/workspace.dart';

Features off(Iterable<LibraryFeature> features) =>
    [for (final feature in features) feature]
        .fold(const Features(), (all, f) => all.withSwitch(f, on: false));

Note noteRow({required bool isDir, String name = 'Row.md'}) => Note(
  id: 1,
  path: name,
  parent: 0,
  name: name,
  nameKey: nameSortKey(name),
  isDir: isDir,
  size: 0,
  modified: DateTime(2026),
  created: DateTime(2026),
  pinned: false,
);

void main() {
  Set<String> values(Note note, Features features, {bool recognize = false}) =>
      {
        for (final group in rowMenuGroups(
          note,
          isQuickNote: false,
          offersRecognize: recognize,
          features: features,
        ))
          for (final entry in group) entry.value,
      };

  group("the tree row menu in a pointer's order", () {
    List<List<String>> order(Note note) => [
      for (final group in pointerRowGroups(
        rowMenuGroups(
          note,
          isQuickNote: false,
          offersNewTab: true,
          offersSelect: true,
        ),
      ))
        [
          for (final row in group)
            switch (row) {
              RowMenuAction(:final entry) => entry.value,
              RowMenuSubmenu(:final entries) =>
                '(${entries.map((entry) => entry.value).join(' ')})',
            },
        ],
    ];

    test('a note opens first, then what is done to the file, Select last', () {
      final groups = order(noteRow(isDir: false));
      expect(groups.first, ['newtab', 'beside']);
      expect(groups[1], ['rename', 'duplicate', 'move', 'delete']);
      expect(
        groups.expand((group) => group),
        containsAll(['(note template)', '(copypath copywikilink)']),
      );
      expect(groups.last, ['select']);
    });

    test('a folder is made in first, and its entries are rows', () {
      final groups = order(noteRow(isDir: true, name: 'Books'));
      expect(groups.first, containsAllInOrder(['note', 'template', 'folder']));
      expect(groups.last, ['select', 'selectallfolder']);
    });

    test('no entry is lost, and none is there twice', () {
      for (final dir in [true, false]) {
        final note = noteRow(isDir: dir);
        final all = [
          for (final group in rowMenuGroups(
            note,
            isQuickNote: false,
            offersNewTab: true,
            offersRecognize: true,
            offersSelect: true,
            offersDeselect: true,
            offersProject: true,
          ))
            for (final entry in group) entry,
        ];
        final shown = [
          for (final group in pointerRowGroups([all]))
            for (final row in group)
              ...switch (row) {
                RowMenuAction(:final entry) => [entry],
                RowMenuSubmenu(:final entries) => entries,
              },
        ];
        expect(shown, unorderedEquals(all));
      }
    });

    testWidgets('a submenu answers with the action picked in it', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.linux),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => picked = await showRowMenuAt(
                  context,
                  note: noteRow(isDir: false),
                  isQuickNote: false,
                  position: const Offset(40, 40),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('F2'), findsOneWidget);
      final copy = find.byKey(const Key('menu-copy'));
      final path = find.byKey(const Key('menu-copy-path'));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(copy));
      await mouse.moveBy(const Offset(4, 0));
      await tester.pumpAndSettle();
      expect(path, findsOneWidget, reason: 'the pointer on it is enough');
      expect(
        tester.getTopLeft(path).dx,
        greaterThan(tester.getCenter(copy).dx),
        reason: 'beside it, not over the rows under it',
      );
      // The click that follows keeps it; another row closes it.
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(path, findsOneWidget);
      await mouse.moveTo(tester.getCenter(find.text('F2')));
      await tester.pumpAndSettle();
      expect(path, findsNothing);
      await mouse.removePointer();
      await tester.tap(copy);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu-copy-path')));
      await tester.pumpAndSettle();
      expect(picked, 'copypath');
      expect(find.text('F2'), findsNothing);
    });
  });

  group('the tree row menu', () {
    test("a folder's creating entries follow their features", () {
      final folder = noteRow(isDir: true, name: 'Books');
      final all = values(folder, const Features());
      expect(
        all,
        containsAll(['template', 'audio', 'slides', 'flashcards', 'kanban']),
      );

      final none = values(
        folder,
        off([
          LibraryFeature.templates,
          LibraryFeature.kindAudio,
          LibraryFeature.kindSlides,
          LibraryFeature.kindFlashcards,
          LibraryFeature.kindKanban,
        ]),
      );
      expect(none, isNot(contains('template')));
      expect(none, isNot(contains('audio')));
      expect(none, isNot(contains('slides')));
      expect(none, isNot(contains('flashcards')));
      expect(none, isNot(contains('kanban')));
      // Notes and folders are core.
      expect(none, containsAll(['note', 'folder']));
    });

    test('pinning to a home widget is offered on Android alone', () {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final note = noteRow(isDir: false);
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        expect(
          values(note, const Features()).contains('pinwidget'),
          platform == TargetPlatform.android,
          reason: '$platform',
        );
      }
    });

    test("a note's roles follow theirs", () {
      final note = noteRow(isDir: false);
      expect(
        values(note, const Features()),
        containsAll(['quicknote', 'pinwidget', 'history']),
      );

      final none = values(
        note,
        off([LibraryFeature.quickNote, LibraryFeature.widgets]),
      );
      expect(none, isNot(contains('quicknote')));
      expect(none, isNot(contains('pinwidget')));
      expect(none, contains('history'), reason: 'history is core');
    });
  });

  group('the ☰ menu', () {
    Future<void> pump(WidgetTester tester, Features features) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: AppMenuButton(
              handlers: () => const {},
              features: () => features,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('app-menu')));
      await tester.pumpAndSettle();
    }

    testWidgets('a group left empty goes, and what is off is not listed', (
      tester,
    ) async {
      await pump(tester, const Features());
      expect(find.byKey(const Key('app-menu-group-journal')), findsOne);

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();
      await pump(tester, off([LibraryFeature.journal]));
      expect(find.byKey(const Key('app-menu-group-journal')), findsNothing);
      expect(find.byKey(const Key('app-menu-group-note')), findsOne);
    });

    testWidgets('a command of a group that stays is left out of it', (
      tester,
    ) async {
      await pump(tester, off([LibraryFeature.kindSlides]));
      await tester.tap(find.byKey(const Key('app-menu-group-note')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('app-menu-newSlides')), findsNothing);
      expect(find.byKey(const Key('app-menu-newNote')), findsOne);
    });
  });

  group('the dock', () {
    Future<void> pump(
      WidgetTester tester,
      Features features, {
      DockPane pane = DockPane.journal,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RightDock(
              features: features,
              pane: pane,
              onPane: (_) {},
              onClose: () {},
              paneBuilder: (pane) => Text('pane ${pane.name}'),
            ),
          ),
        ),
      );
    }

    testWidgets('the journal pane is a tab while the journal is on', (
      tester,
    ) async {
      await pump(tester, const Features());
      expect(find.byKey(const Key('dock-pane-journal')), findsOne);
      expect(find.text('pane journal'), findsOne);
    });

    testWidgets('with the journal off it has no tab, and the outline shows '
        'in its place', (tester) async {
      await pump(tester, off([LibraryFeature.journal]));
      expect(find.byKey(const Key('dock-pane-journal')), findsNothing);
      expect(find.byKey(const Key('dock-pane-outline')), findsOne);
      expect(find.text('pane journal'), findsNothing);
      expect(find.text('pane outline'), findsOne);
    });
  });
}
