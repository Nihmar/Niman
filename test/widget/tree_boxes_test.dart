// #1549: the desktop's setting "Checkboxes always visible" — a box at the end
// of every row, a click on it marks, a click on the row opens the note and
// leaves the marks, `Esc` lets them go; off, a plain click lets them go.
import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/folder_grid.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_row_metrics.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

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

  /// The app over a folder, `Zulu`, and three notes. With [onDisk] the notes
  /// are files too, which the editor reads.
  Future<void> openShell(
    WidgetTester tester, {
    required bool boxes,
    bool onDisk = false,
    Size size = const Size(1400, 900),
  }) async {
    setSurfaceSize(tester, size);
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
    if (onDisk) {
      final dir = Directory.systemTemp.createTempSync('niman_boxes_');
      addTearDown(() => dir.deleteSync(recursive: true));
      for (final name in ['alpha', 'bravo', 'charlie']) {
        File(p.join(dir.path, '$name.md')).writeAsStringSync('Some words\n');
      }
      await session.open(dir.path, create: false);
      await settle(tester);
    } else {
      await openLibrary(tester, filePicker);
    }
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

  /// Ticks alpha's box and takes the rows down to charlie, with a mouse.
  Future<void> tickThree(WidgetTester tester) async {
    await tester.tap(key('row-box-alpha.md'), kind: PointerDeviceKind.mouse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(noteRow('charlie.md'), kind: PointerDeviceKind.mouse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, [
    List<LogicalKeyboardKey> held = const [],
  ]) async {
    await sendWithModifiers(tester, key, held);
    await settle(tester);
  }

  /// The open note's text once it is read off the disk, and a click in it,
  /// which takes the keyboard.
  Future<void> clickText(WidgetTester tester) async {
    final text = find.byType(MarkdownSourceView);
    final reading = Stopwatch()..start();
    while (text.evaluate().isEmpty) {
      expect(reading.elapsed, lessThan(const Duration(minutes: 1)));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    await tester.tap(text, kind: PointerDeviceKind.mouse);
    await settle(tester);
    expect(
      tester
          .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
          .focusNode
          .hasFocus,
      isTrue,
    );
  }

  testWidgets('a box ticked puts the count and the close button over the '
      'header, no row moves, and a click still opens', (tester) async {
    await openShell(tester, boxes: true);
    final header = tester.getRect(key('tree-header'));
    final tree = tester.getRect(noteTree());
    expect(key('selection-header'), findsNothing);

    await click(tester, key('row-box-alpha.md'));
    expect(find.text('Selected: 1'), findsOne);
    expect(tester.getRect(key('selection-header')), header);
    expect(tester.getRect(noteTree()), tree);

    // The marks are the desktop's: no bar at the foot, and a click opens.
    expect(key('selection-bar'), findsNothing);
    await click(tester, noteRow('bravo.md'));
    expect(noteOpen('bravo.md'), findsOne);
    expect(find.text('Selected: 1'), findsOne);

    await click(tester, key('selection-close'));
    expect(find.byIcon(Icons.check_box), findsNothing);
    expect(key('selection-header'), findsNothing);
    expect(tester.getRect(noteTree()), tree);
  }, variant: linux);

  testWidgets('the grid has the same header', (tester) async {
    await openShell(tester, boxes: true);
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    await click(tester, key('tile-box-alpha.md'));
    expect(find.text('Selected: 1'), findsOne);
    await click(tester, key('selection-close'));
    expect(find.byIcon(Icons.check_box), findsNothing);
    expect(key('selection-header'), findsNothing);
  }, variant: linux);

  testWidgets('a narrow window has them in its app bar, and Esc there needs '
      'no focus', (tester) async {
    await openShell(tester, boxes: true, size: const Size(420, 900));
    await click(tester, key('row-box-alpha.md'));
    expect(key('selection-app-bar'), findsOne);
    expect(find.text('Selected: 1'), findsOne);
    expect(key('selection-bar'), findsNothing);
    await click(tester, key('selection-close'));
    expect(find.byIcon(Icons.check_box), findsNothing);

    await click(tester, key('row-box-alpha.md'));
    FocusManager.instance.primaryFocus?.unfocus();
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byIcon(Icons.check_box), findsNothing);
    expect(key('selection-app-bar'), findsNothing);
  }, variant: linux);

  testWidgets('without the boxes the header comes with the second mark; with '
      'them turned on, for one', (tester) async {
    await openShell(tester, boxes: false);
    Future<void> pick(String row) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(noteRow(row), kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
    }

    await pick('alpha.md');
    expect(key('selection-header'), findsNothing);
    await pick('charlie.md');
    expect(find.text('Selected: 2'), findsOne);
    await click(tester, key('selection-close'));
    expect(key('selection-header'), findsNothing);

    await pick('alpha.md');
    await session.setTreeBoxes(enabled: true);
    await settle(tester);
    expect(find.text('Selected: 1'), findsOne);
    await session.setTreeBoxes(enabled: false);
    await settle(tester);
    expect(key('selection-header'), findsNothing);
  }, variant: linux);

  testWidgets("a folder's menu lets its marked files go, at any depth, and "
      'leaves the other marks; with none it does not offer to', (tester) async {
    await openShell(tester, boxes: true);
    await session.createNote(parentPath: 'Zulu', name: 'inner');
    await session.createFolder(parentPath: 'Zulu', name: 'Deep');
    await session.createNote(parentPath: 'Zulu/Deep', name: 'nested');
    await settle(tester);
    await click(tester, key('row-box-alpha.md'));

    Future<void> menu() async {
      await tester.tap(noteRow('Zulu'), buttons: kSecondaryButton);
      await settle(tester);
    }

    await menu();
    expect(key('menu-deselect-folder'), findsNothing);
    await click(tester, key('menu-select-all-folder'));
    expect(find.text('Selected: 3'), findsOne);

    await menu();
    expect(find.text(AppStrings.deselectInFolderAction), findsOne);
    await click(tester, key('menu-deselect-folder'));
    expect(find.text('Selected: 1'), findsOne);
    expect(find.byIcon(Icons.check_box), findsOne);
  }, variant: linux);

  testWidgets("the header's button goes on with the folder after a note was "
      'opened', (tester) async {
    await openShell(tester, boxes: true);
    await click(tester, key('row-box-alpha.md'));
    await click(tester, noteRow('bravo.md'));
    await click(tester, key('selection-select-all'));
    expect(find.text('Selected: 3'), findsOne);
  }, variant: linux);

  testWidgets("a tile's menu in the grid lets the folder's files go", (
    tester,
  ) async {
    await openShell(tester, boxes: true);
    await session.createNote(parentPath: 'Zulu', name: 'inner');
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    Future<void> menu(String entry) async {
      await tester.tap(key('grid-tile-Zulu'), buttons: kSecondaryButton);
      await settle(tester);
      await click(tester, key(entry));
    }

    await menu('menu-select-all-folder');
    expect(find.text('Selected: 1'), findsOne);
    await menu('menu-deselect-folder');
    expect(key('selection-header'), findsNothing);
  }, variant: linux);

  final elsewhere = <String, Future<void> Function(WidgetTester tester)>{
    'the window was left': (tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await settle(tester);
      }
    },
    'another place was shown': (tester) async {
      await click(tester, key('rail-todo'));
      await click(tester, key('rail-files'));
    },
    'the caret went to a note': (tester) async {
      await click(tester, noteRow('bravo.md'));
      await clickText(tester);
    },
  };
  for (final MapEntry(key: what, value: leave) in elsewhere.entries) {
    testWidgets('Esc lets the marks go after $what', (tester) async {
      await openShell(tester, boxes: true, onDisk: true);
      await tickThree(tester);
      await leave(tester);
      expect(find.byIcon(Icons.check_box), findsNWidgets(3));

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byIcon(Icons.check_box), findsNothing);
    }, variant: linux);
  }

  testWidgets('Esc lets the marks of the grid go from the note too', (
    tester,
  ) async {
    await openShell(tester, boxes: true, onDisk: true);
    await session.setTreeView(TreeView.grid);
    session.notify();
    await settle(tester);
    await click(tester, key('tile-box-alpha.md'));
    await click(tester, key('grid-tile-bravo.md'));
    await clickText(tester);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byIcon(Icons.check_box), findsNothing);
  }, variant: linux);

  testWidgets('Esc is first of what holds the keyboard or lies over the '
      'pane: the find bar, the format panel, a dialog, a menu', (tester) async {
    await openShell(tester, boxes: true, onDisk: true);
    await tickThree(tester);
    await click(tester, noteRow('bravo.md'));
    await clickText(tester);

    await press(tester, LogicalKeyboardKey.keyF, [
      LogicalKeyboardKey.controlLeft,
    ]);
    expect(key('source-find-input'), findsOne);
    await press(tester, LogicalKeyboardKey.escape);
    expect(key('source-find-input'), findsNothing);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));

    await click(tester, key('format-panel-button'));
    expect(key('format-popover'), findsOne);
    await press(tester, LogicalKeyboardKey.escape);
    expect(key('format-popover'), findsNothing);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));

    // A dialog that Esc does not close keeps the key from the pane under it.
    final context = tester.element(find.byType(NoteView));
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(key: Key('asking')),
      ),
    );
    await settle(tester);
    await press(tester, LogicalKeyboardKey.escape);
    expect(key('asking'), findsOne);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));
    Navigator.of(tester.element(key('asking'))).pop();
    await settle(tester);

    await tester.tap(noteRow('Zulu'), buttons: kSecondaryButton);
    await settle(tester);
    expect(key('menu-rename'), findsOne);
    await press(tester, LogicalKeyboardKey.escape);
    expect(key('menu-rename'), findsNothing);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byIcon(Icons.check_box), findsNothing);
  }, variant: linux);

  testWidgets('Esc leaves Zen, and the marks the pane did not show stand', (
    tester,
  ) async {
    await openShell(tester, boxes: true, onDisk: true);
    await tickThree(tester);
    await click(tester, noteRow('bravo.md'));
    await clickText(tester);
    await press(tester, LogicalKeyboardKey.f11);
    expect(key('zen-title-bar'), findsOne);

    await press(tester, LogicalKeyboardKey.escape);
    expect(key('zen-title-bar'), findsNothing);
    expect(find.byIcon(Icons.check_box), findsNWidgets(3));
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
    expect(find.text('Selected: 2'), findsNWidgets(2)); // And the header's.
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
    expect(find.text('Selected: 3'), findsNWidgets(2)); // And the header's.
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
    expect(find.text('Selected: 2'), findsNWidgets(2)); // And the header's.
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
    expect(find.text('Selected: 2'), findsNWidgets(2)); // And the header's.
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
