// #1549: the desktop's setting "Checkboxes always visible" — a box at the end
// of every row, a click on it marks, a click on the row opens the note and
// leaves the marks, `Esc` lets them go; off, a plain click lets them go.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/folder_grid.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/tree_row_metrics.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession session;
  late FakeFilePicker filePicker;
  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  setUp(() {
    session = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  Future<void> openShell(WidgetTester tester, {required bool boxes}) async {
    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await session.setTreeBoxes(enabled: boxes);
    await session.createFolder(parentPath: '', name: 'Zulu');
    for (final name in ['alpha', 'bravo', 'charlie']) {
      await session.createNote(parentPath: '', name: name);
    }
    await settle(tester);
  }

  Finder key(String name) => find.byKey(Key(name));

  /// Whether a note view shows the note at [path].
  Finder noteOpen(String path) => find.byWidgetPredicate(
    (w) => w is NoteView && w.path.endsWith(path),
    skipOffstage: false,
  );

  Future<void> click(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('every row has its box, and a click on a box marks the row and '
      'opens nothing', (tester) async {
    await openShell(tester, boxes: true);
    expect(find.byIcon(Icons.check_box_outline_blank), findsNWidgets(4));
    final slot = tester.getRect(key('row-box-alpha.md'));
    expect(slot.width, TreeRowMetrics.pointer.boxSlot);
    expect(slot.right, tester.getRect(noteTree()).right);

    await click(tester, key('row-box-alpha.md'));
    expect(find.byIcon(Icons.check_box), findsOne);
    expect(noteOpen('alpha.md'), findsNothing);
    await click(tester, key('row-box-alpha.md'));
    expect(find.byIcon(Icons.check_box), findsNothing);
  }, variant: linux);

  testWidgets('a click on the row opens the note and keeps the marks, Esc '
      'lets them go', (tester) async {
    await openShell(tester, boxes: true);
    await click(tester, key('row-box-alpha.md'));
    await click(tester, key('row-box-charlie.md'));

    await click(tester, noteRow('bravo.md'));
    expect(noteOpen('bravo.md'), findsOne);
    expect(find.byIcon(Icons.check_box), findsNWidgets(2));

    // The note took the keys; a click on a folder gives them back to the tree.
    await click(tester, noteRow('Zulu'));
    expect(find.byIcon(Icons.check_box), findsNWidgets(2));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsNothing);
    expect(find.byIcon(Icons.check_box_outline_blank), findsNWidgets(4));
  }, variant: linux);

  testWidgets('Shift+click and Space still mark; the boxes show them', (
    tester,
  ) async {
    await openShell(tester, boxes: true);
    await click(tester, noteRow('alpha.md'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(noteRow('charlie.md'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));
  }, variant: linux);

  testWidgets('a right click is the marked rows menu among several, the '
      'rows own menu with one, and the marks stay', (tester) async {
    await openShell(tester, boxes: true);
    await click(tester, key('row-box-alpha.md'));

    await tester.tap(noteRow('alpha.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(key('menu-rename'), findsOne);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsOne);

    await click(tester, key('row-box-bravo.md'));
    await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(find.text('Selected: 2'), findsOne);
    expect(key('marked-menu-delete'), findsOne);
  }, variant: linux);

  testWidgets(
    'a folder folded over marks lets them go, as the desktop marks do',
    (tester) async {
      await session.createNote(parentPath: '', name: 'zz');
      await openShell(tester, boxes: true);
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await settle(tester);
      final chevron = find.descendant(
        of: find
            .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
            .first,
        matching: find.byIcon(Icons.chevron_right),
      );
      await click(tester, chevron);
      await click(tester, key('row-box-Zulu/inner.md'));
      expect(find.byIcon(Icons.check_box), findsOne);

      await click(
        tester,
        find.descendant(
          of: find
              .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
              .first,
          matching: find.byIcon(Icons.expand_more),
        ),
      );
      expect(find.byIcon(Icons.check_box), findsNothing);
    },
    variant: linux,
  );

  testWidgets('with the setting off there is no box, and a plain click lets '
      'the marks go', (tester) async {
    await openShell(tester, boxes: false);
    expect(key('row-box-alpha.md'), findsNothing);
    await click(tester, noteRow('alpha.md'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(noteRow('charlie.md'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);

    await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(find.text('Selected: 3'), findsOne);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    await click(tester, noteRow('bravo.md'));
    await tester.tap(noteRow('alpha.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(key('menu-rename'), findsOne, reason: 'the marks went');
  }, variant: linux);

  testWidgets('the setting reaches the grid: its tiles have boxes too', (
    tester,
  ) async {
    await openShell(tester, boxes: true);
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    expect(find.byType(FolderGrid), findsOne);

    await click(tester, key('tile-box-alpha.md'));
    expect(find.byIcon(Icons.check_box), findsOne);
    await click(tester, key('grid-tile-bravo.md'));
    expect(find.byIcon(Icons.check_box), findsOne, reason: 'a tap opens');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
  }, variant: linux);

  /// The grid on Zulu with Zulu folded in the tree behind it: entered in the
  /// grid, which opens it in the tree, then folded there.
  Future<void> gridOnFoldedZulu(WidgetTester tester) async {
    await session.createNote(parentPath: 'Zulu', name: 'inner');
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    await click(tester, key('grid-tile-Zulu'));
    await session.setTreeView(TreeView.list);
    session.notify();
    await settle(tester);
    await click(
      tester,
      find.descendant(
        of: find
            .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
            .first,
        matching: find.byIcon(Icons.expand_more),
      ),
    );
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    expect(key('grid-tile-Zulu/inner.md'), findsOne);
  }

  testWidgets('a mark made in the grid survives the tree behind it, where '
      'the folder is folded; on the list the folded marks go', (tester) async {
    await openShell(tester, boxes: true);
    await gridOnFoldedZulu(tester);
    await click(tester, key('tile-box-Zulu/inner.md'));
    expect(find.byIcon(Icons.check_box), findsOne);

    // The index changes — an autosave is enough — and the hidden tree reads.
    await session.createNote(parentPath: '', name: 'zz');
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsOne);

    // Back on the list, the folded folder has no mark to act on out of sight.
    await session.setTreeView(TreeView.list);
    session.notify();
    await settle(tester);
    await click(
      tester,
      find.descendant(
        of: find
            .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
            .first,
        matching: find.byIcon(Icons.chevron_right),
      ),
    );
    expect(key('row-box-Zulu/inner.md'), findsOne);
    expect(find.byIcon(Icons.check_box), findsNothing);
  }, variant: linux);

  testWidgets('a mark of the selection stays through the same switch', (
    tester,
  ) async {
    await openShell(tester, boxes: false);
    await gridOnFoldedZulu(tester);
    await tester.longPress(key('grid-tile-Zulu/inner.md'));
    await settle(tester);
    await tester.tap(key('menu-select'));
    await settle(tester);

    await session.setTreeView(TreeView.list);
    session.notify();
    await settle(tester);

    expect(find.text('Selected: 1'), findsOne);
  }, variant: linux);

  Future<void> gridWithTwoMarked(WidgetTester tester) async {
    await openShell(tester, boxes: true);
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    await click(tester, key('tile-box-alpha.md'));
    await click(tester, key('tile-box-bravo.md'));
    expect(find.byIcon(Icons.check_box), findsNWidgets(2));
  }

  testWidgets('in the grid a right click on one of several marked tiles opens '
      'their menu, on one alone its own, the marks standing', (tester) async {
    await gridWithTwoMarked(tester);

    await tester.tap(key('grid-tile-bravo.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(find.text('Selected: 2'), findsOne);
    expect(key('marked-menu-delete'), findsOne);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    // A tile that is not marked: its own menu, and the marks stand.
    await tester.tap(key('grid-tile-charlie.md'), buttons: kSecondaryButton);
    await settle(tester);
    expect(key('menu-rename'), findsOne);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsNWidgets(2));
  }, variant: linux);

  testWidgets('in the grid the menu key does the same from the cursor', (
    tester,
  ) async {
    await gridWithTwoMarked(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await settle(tester);
    expect(find.text('Selected: 2'), findsOne);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await settle(tester);
    expect(key('menu-rename'), findsOne);
  }, variant: linux);

  testWidgets('in the grid Delete on a marked tile deletes the marked ones', (
    tester,
  ) async {
    await gridWithTwoMarked(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(await session.find('alpha.md'), isNull);
    expect(await session.find('bravo.md'), isNull);
    expect(await session.find('charlie.md'), isNotNull);
    expect(find.text('Undo'), findsOne);
  }, variant: linux);

  testWidgets('in the grid Delete on any other tile deletes that tile alone '
      'and the marks let go', (tester) async {
    await gridWithTwoMarked(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(await session.find('charlie.md'), isNull);
    expect(await session.find('alpha.md'), isNotNull);
    expect(await session.find('bravo.md'), isNotNull);
    expect(find.byIcon(Icons.check_box), findsNothing);
  }, variant: linux);

  testWidgets('a touch device never shows them, whatever the file says', (
    tester,
  ) async {
    await openShell(tester, boxes: true);
    expect(key('row-box-alpha.md'), findsNothing);
  });
}
