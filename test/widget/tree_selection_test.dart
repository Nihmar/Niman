// #1549: several rows of the files tree selected on a phone and a tablet — the
// row menu's Select starts it, a tap marks, the bars take the places of the
// app bar and the bottom navigation (the column's header and foot, on a
// tablet) at their heights, Back leaves it, and its actions go through the
// desktop menu's.
import 'dart:async';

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
import 'package:niman/src/ui/palette/palette_swipe.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const _phone = Size(390, 844);
const _tablet = Size(1000, 800);

void main() {
  late FakeLibrarySession session;
  late FakeFilePicker filePicker;

  setUp(() {
    session = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  /// The app in a window [size] big, with a title bar of its own when
  /// [ownBar]: a tablet has none, a desktop has.
  Future<void> openShell(
    WidgetTester tester,
    Size size, {
    bool ownBar = false,
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(session),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: ownBar),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await session.createFolder(parentPath: '', name: 'Zulu');
    await session.createNote(parentPath: 'Zulu', name: 'inner');
    for (final name in ['alpha', 'bravo', 'charlie']) {
      await session.createNote(parentPath: '', name: name);
    }
    await settle(tester);
  }

  Finder key(String name) => find.byKey(Key(name));

  /// Starts the selection on [row] from its menu, held.
  Future<void> startOn(WidgetTester tester, String row) async {
    await tester.longPress(noteRow(row));
    await settle(tester);
    await tester.tap(key('menu-select'));
    await settle(tester);
  }

  /// Opens the folder [row] with its chevron, or folds it.
  Future<void> chevron(
    WidgetTester tester,
    String row, {
    required bool open,
  }) async {
    await tester.tap(
      find.descendant(
        of: find
            .ancestor(of: noteRow(row), matching: find.byType(InkWell))
            .first,
        matching: find.byIcon(open ? Icons.chevron_right : Icons.expand_more),
      ),
    );
    await settle(tester);
  }

  Future<void> tapRow(WidgetTester tester, String row) async {
    await tester.tap(noteRow(row));
    await settle(tester);
  }

  /// Whether the bar's [action] button answers a tap.
  bool enabled(WidgetTester tester, String action) {
    final button = key('selection-bar-$action');
    final widget = tester.widget(button);
    return switch (widget) {
      InkWell(:final onTap) => onTap != null,
      IconButton(:final onPressed) => onPressed != null,
      _ => throw StateError('no button: $widget'),
    };
  }

  group('on a phone', () {
    testWidgets("Select is the row menu's first entry, and starts it", (
      tester,
    ) async {
      await openShell(tester, _phone);
      await tester.longPress(noteRow('alpha.md'));
      await settle(tester);
      final select = tester.getTopLeft(key('menu-select'));
      expect(select.dx, lessThan(tester.getTopLeft(key('menu-rename')).dx));
      expect(select.dy, lessThan(tester.getTopLeft(key('menu-new-note')).dy));

      await tester.tap(key('menu-select'));
      await settle(tester);

      expect(find.text('Selected: 1'), findsOne);
      expect(key('selection-bar'), findsOne);
      expect(key('selection-app-bar'), findsOne);
      // No note opened under the menu's tap.
      expect(key('full-note'), findsNothing);
    });

    testWidgets("the folder's menu has Select too; pinned copies have none", (
      tester,
    ) async {
      await openShell(tester, _phone);
      await session.setPinned('bravo.md', pinned: true);
      await settle(tester);

      await tester.longPress(noteRow('Zulu'));
      await settle(tester);
      expect(key('menu-select'), findsOne);
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      // The pinned block's copy is the first of the two rows of the note.
      await tester.longPress(find.text('bravo.md').first);
      await settle(tester);
      expect(key('menu-history'), findsOne);
      expect(key('menu-select'), findsNothing);
    });

    testWidgets('the bars take the places of the app bar, the navigation and '
        'the FAB, and no row moves', (tester) async {
      await openShell(tester, _phone);
      final appBar = tester.getRect(find.byType(AppBar));
      final nav = tester.getRect(key('shell-tabs'));
      final first = tester.getTopLeft(noteRow('Zulu'));
      final tree = tester.getRect(noteTree());
      expect(key('shell-tab-fab'), findsOne);

      await startOn(tester, 'alpha.md');

      expect(tester.getRect(find.byType(AppBar)), appBar);
      expect(tester.getRect(key('selection-bar')), nav);
      expect(key('shell-tabs'), findsNothing);
      expect(key('shell-tab-fab'), findsNothing);
      expect(tester.getTopLeft(noteRow('Zulu')), first);
      expect(tester.getRect(noteTree()), tree);

      await tester.tap(key('selection-close'));
      await settle(tester);

      expect(tester.getRect(find.byType(AppBar)), appBar);
      expect(tester.getRect(key('shell-tabs')), nav);
      expect(tester.getTopLeft(noteRow('Zulu')), first);
      expect(tester.getRect(noteTree()), tree);
      expect(key('shell-tab-fab'), findsOne);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('a tap marks and unmarks, and opens nothing; the last mark '
        'let go ends it', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');
      expect(find.text('Selected: 2'), findsOne);
      expect(key('full-note'), findsNothing);

      await tapRow(tester, 'bravo.md');
      expect(find.text('Selected: 1'), findsOne);
      await tapRow(tester, 'alpha.md');
      expect(key('selection-count'), findsNothing);
      expect(key('shell-tabs'), findsOne);
      expect(key('full-note'), findsNothing);
    });

    testWidgets('each row wears its box, in a slot that does not move the '
        'rest of the row', (tester) async {
      await openShell(tester, _phone);
      final icon = find.descendant(
        of: noteTree(),
        matching: find.byIcon(Icons.description_outlined),
      );
      final before = tester.getTopLeft(icon.first);

      await startOn(tester, 'alpha.md');

      expect(find.byIcon(Icons.check_box), findsOne);
      expect(find.byIcon(Icons.check_box_outline_blank), findsNWidgets(3));
      // The slot is at the end of the row, and the leading icon stays.
      expect(tester.getTopLeft(icon.first), before);
      final slot = tester.getRect(key('row-box-alpha.md'));
      expect(slot.width, 48);
      expect(slot.right, tester.getRect(noteTree()).right);
    });

    testWidgets('the rows are told to a reader as checked and selected', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');

      expect(
        tester.getSemantics(key('row-box-alpha.md')),
        matchesSemantics(
          label: 'alpha.md',
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(key('row-box-bravo.md')),
        matchesSemantics(
          label: 'bravo.md',
          hasCheckedState: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a folder is marked by its row and unfolded by its chevron, '
        'and a mark under a folder folded stays', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'Zulu');
      expect(find.text('Selected: 2'), findsOne);
      expect(noteRow('inner.md'), findsNothing, reason: 'a tap did not open');

      await tester.tap(
        find.descendant(
          of: find
              .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
              .first,
          matching: find.byIcon(Icons.chevron_right),
        ),
      );
      await settle(tester);
      expect(noteRow('inner.md'), findsOne);
      expect(find.text('Selected: 2'), findsOne);

      await tapRow(tester, 'inner.md');
      expect(find.text('Selected: 3'), findsOne);
      // Folded again: the mark under it is still one.
      await tester.tap(
        find.descendant(
          of: find
              .ancestor(of: noteRow('Zulu'), matching: find.byType(InkWell))
              .first,
          matching: find.byIcon(Icons.expand_more),
        ),
      );
      await settle(tester);
      expect(noteRow('inner.md'), findsNothing);
      expect(find.text('Selected: 3'), findsOne);
    });

    testWidgets('a folder menu selects all its files, recursively, and no '
        'folders', (tester) async {
      await openShell(tester, _phone);
      await session.createFolder(parentPath: 'Zulu', name: 'Deep');
      await session.createNote(parentPath: 'Zulu/Deep', name: 'nested');
      await settle(tester);
      await tester.longPress(noteRow('Zulu'));
      await settle(tester);
      expect(key('menu-select-all-folder'), findsOne);
      await tester.tap(key('menu-select-all-folder'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(key('selection-bar'), findsOne);
      // Neither the folder nor a folder inside it is marked.
      expect(key('selection-count'), findsOne);
      await tester.tap(key('selection-close'));
      await settle(tester);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('the selection header selects all files in the folder of '
        'the anchor', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      expect(key('selection-select-all'), findsOne);
      await tester.tap(key('selection-select-all'));
      await settle(tester);
      // The four files of the library, under the root and Zulu; the folder
      // itself is not marked.
      expect(find.text('Selected: 4'), findsOne);
    });

    testWidgets("the header's button lets the folder's files go once they are "
        'all marked, in its place, and says so', (tester) async {
      await openShell(tester, _phone);
      IconButton button() =>
          tester.widget<IconButton>(key('selection-select-all'));
      await startOn(tester, 'alpha.md');
      final place = tester.getRect(key('selection-select-all'));
      expect(button().tooltip, AppStrings.selectAllInFolderAction);

      // Zulu, marked, is the folder: its one file takes its place.
      await tapRow(tester, 'Zulu');
      await tester.tap(key('selection-select-all'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(button().tooltip, AppStrings.deselectInFolderAction);
      expect((button().icon as Icon).icon, Icons.deselect);
      expect(tester.getRect(key('selection-select-all')), place);

      await tester.tap(key('selection-select-all'));
      await settle(tester);
      expect(find.text('Selected: 1'), findsOne, reason: 'alpha stays');
      expect(button().tooltip, AppStrings.selectAllInFolderAction);
      expect((button().icon as Icon).icon, Icons.select_all);

      await tester.tap(key('selection-select-all'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne, reason: 'and back');
      expect(
        tester.widget<IconButton>(key('selection-close')).tooltip,
        'Deselect all',
      );
    });

    testWidgets('the files of a folder that was marked are selected without '
        'it', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'Zulu');
      await tester.tap(key('selection-select-all'));
      await settle(tester);
      expect(find.text('Selected: 1'), findsOne);
    });

    testWidgets('a selection closed while its files are read stays closed', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      final held = Completer<void>();
      session.pathsHeld = held.future;
      await tester.tap(key('selection-select-all'));
      await tester.pump();
      await tester.tap(key('selection-close'));
      await settle(tester);
      held.complete();
      await settle(tester);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('a hold marks a row and opens no menu', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');

      await tester.longPress(noteRow('charlie.md'));
      await settle(tester);

      expect(find.text('Selected: 2'), findsOne);
      expect(key('menu-select'), findsNothing);
      // A hold on a marked row leaves it marked.
      await tester.longPress(noteRow('charlie.md'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
    });

    testWidgets('Back leaves the selection, and only then does the rest', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);

      expect(key('selection-count'), findsNothing);
      expect(key('shell-tabs'), findsOne);
      expect(noteRow('alpha.md'), findsOne);
    });

    testWidgets('the actions that do not apply are grey, in their places', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'Zulu');
      await settle(tester);
      await tester.pump();

      // A folder alone: nothing to pin and nothing to duplicate.
      expect(enabled(tester, 'pin'), isFalse);
      expect(enabled(tester, 'duplicate'), isFalse);
      expect(enabled(tester, 'convert'), isTrue);
      expect(enabled(tester, 'move'), isTrue);
      expect(enabled(tester, 'delete'), isTrue);
      final places = [
        for (final action in ['convert', 'move', 'pin', 'duplicate', 'delete'])
          tester.getRect(key('selection-bar-$action')),
      ];

      await tapRow(tester, 'alpha.md');
      await tester.pump();

      expect(enabled(tester, 'pin'), isTrue);
      expect(enabled(tester, 'duplicate'), isTrue);
      expect(places, [
        for (final action in ['convert', 'move', 'pin', 'duplicate', 'delete'])
          tester.getRect(key('selection-bar-$action')),
      ]);
    });

    testWidgets('pin pins every marked note, and ends the selection', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await tester.tap(key('selection-bar-pin'));
      await settle(tester);

      expect((await session.find('alpha.md'))!.pinned, isTrue);
      expect((await session.find('bravo.md'))!.pinned, isTrue);
      expect((await session.find('charlie.md'))!.pinned, isFalse);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('duplicate copies the files, and ends the selection', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await tester.tap(key('selection-bar-duplicate'));
      await settle(tester);

      expect(await session.find('alpha_1.md'), isNotNull);
      expect(await session.find('bravo_1.md'), isNotNull);
      expect(await session.find('charlie_1.md'), isNull);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('delete takes them to the trash with one Undo', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await tester.tap(key('selection-bar-delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(noteRow('alpha.md'), findsNothing);
      expect(noteRow('bravo.md'), findsNothing);
      expect(noteRow('charlie.md'), findsOne);
      expect(key('selection-count'), findsNothing);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(noteRow('alpha.md'), findsOne);
      expect(noteRow('bravo.md'), findsOne);
    });

    testWidgets('move asks for a folder; cancelled, the selection stays', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await tester.tap(key('selection-bar-move'));
      await settle(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);

      expect(find.text('Selected: 2'), findsOne);
      expect(await session.find('alpha.md'), isNotNull);

      await tester.tap(key('selection-bar-move'));
      await settle(tester);
      await tester.tap(find.text('Zulu').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Move'));
      await settle(tester);

      expect(await session.find('Zulu/alpha.md'), isNotNull);
      expect(await session.find('Zulu/bravo.md'), isNotNull);
      expect(key('selection-count'), findsNothing);
    });

    testWidgets('a delete still reports after the last row left the index and '
        'the bar with it: the Undo is there', (tester) async {
      final held = {
        'alpha.md': Completer<void>(),
        'bravo.md': Completer<void>(),
      };
      session.deletesHeldAfter.addAll(held);
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await tester.tap(key('selection-bar-delete'));
      await settle(tester);
      held['alpha.md']!.complete();
      await settle(tester);
      held['bravo.md']!.complete();
      // Not yet: the index lost both rows, the selection and its bar went,
      // and the delete is still in flight.
      await tester.pump();
      expect(key('selection-bar'), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Undo'), findsOne);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(noteRow('alpha.md'), findsOne);
      expect(noteRow('bravo.md'), findsOne);
    });

    testWidgets('a move still reports after the bar went with the last row', (
      tester,
    ) async {
      final held = {
        'alpha.md': Completer<void>(),
        'bravo.md': Completer<void>(),
      };
      session.movesHeldAfter.addAll(held);
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');
      await tester.tap(key('selection-bar-move'));
      await settle(tester);
      await tester.tap(find.text('Zulu').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Move'));
      await settle(tester);
      held['alpha.md']!.complete();
      await settle(tester);
      held['bravo.md']!.complete();
      await tester.pump();
      expect(key('selection-bar'), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.textContaining('Moved'), findsOne);
    });

    testWidgets('a marked row that is gone is let go of, the last one ends '
        'the selection', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await session.delete('alpha.md');
      await settle(tester);
      expect(find.text('Selected: 1'), findsOne);
      await session.delete('bravo.md');
      await settle(tester);
      expect(key('selection-count'), findsNothing);
      expect(key('shell-tabs'), findsOne);
    });
    testWidgets('a note opened another way ends it', (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      final centre = tester.getCenter(find.byType(PaletteSwipe));
      final fingers = [
        await tester.startGesture(centre + const Offset(-12, 0)),
        await tester.startGesture(centre + const Offset(12, 0)),
      ];
      for (var step = 0; step < 4; step++) {
        for (final finger in fingers) {
          await finger.moveBy(const Offset(0, PaletteSwipe.distance / 3));
        }
        await tester.pump();
      }
      for (final finger in fingers) {
        await finger.up();
      }
      await settle(tester);
      await tester.enterText(
        find.descendant(
          of: key('command-palette'),
          matching: find.byType(TextField),
        ),
        'charlie',
      );
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);

      expect(key('full-note'), findsOne);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(key('selection-count'), findsNothing);
      expect(key('shell-tabs'), findsOne);
    });
  });

  group('on a tablet', () {
    testWidgets("the header covers the pane's own, the bar stands at the foot, "
        'and no row moves', (tester) async {
      await openShell(tester, _tablet);
      final header = tester.getRect(key('tree-header'));
      final island = tester.getRect(key('tree-island'));
      final first = tester.getTopLeft(noteRow('Zulu'));
      final tree = tester.getRect(noteTree());
      expect(key('selection-bar'), findsNothing);

      await startOn(tester, 'alpha.md');

      expect(tester.getRect(key('selection-header')), header);
      final bar = tester.getRect(key('selection-bar'));
      expect(bar.bottom, island.bottom, reason: 'the foot of the column');
      expect(bar.width, island.width);
      expect(tester.getTopLeft(noteRow('Zulu')), first);
      // The pane gives the bar its height from its bottom edge: nothing
      // above moves.
      expect(tester.getTopLeft(noteTree()), tree.topLeft);
      expect(tester.getRect(noteTree()).bottom, bar.top);
      expect(find.text('Selected: 1'), findsOne);
      // The bar holds the actions only: the header has the count.
      expect(
        find.descendant(
          of: key('selection-bar'),
          matching: key('selection-count'),
        ),
        findsNothing,
      );

      await tapRow(tester, 'bravo.md');
      expect(find.text('Selected: 2'), findsOne);
      await tester.tap(key('selection-close'));
      await settle(tester);

      expect(key('selection-header'), findsNothing);
      expect(key('selection-bar'), findsNothing);
      expect(tester.getTopLeft(noteRow('Zulu')), first);
      expect(tester.getRect(noteTree()), tree);
    });

    testWidgets('an action goes through the same methods; Back leaves it', (
      tester,
    ) async {
      await openShell(tester, _tablet);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');
      await tester.pump();

      await tester.tap(key('selection-bar-pin'));
      await settle(tester);
      expect((await session.find('alpha.md'))!.pinned, isTrue);
      expect((await session.find('bravo.md'))!.pinned, isTrue);
      expect(key('selection-count'), findsNothing);

      await startOn(tester, 'charlie.md');
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(key('selection-count'), findsNothing);
      expect(key('selection-bar'), findsNothing);
    });

    testWidgets('leaving the Files destination ends it', (tester) async {
      await openShell(tester, _tablet);
      await startOn(tester, 'alpha.md');

      await tester.tap(key('rail-todo'));
      await settle(tester);
      await tester.tap(key('rail-files'));
      await settle(tester);

      expect(key('selection-count'), findsNothing);
      expect(key('selection-bar'), findsNothing);
    });

    testWidgets('with a keyboard Shift+click and Ctrl+click start the '
        'selection, and Esc leaves it', (tester) async {
      Future<void> click(String row, LogicalKeyboardKey held) async {
        await tester.sendKeyDownEvent(held);
        await tester.tap(noteRow(row), kind: PointerDeviceKind.mouse);
        await tester.sendKeyUpEvent(held);
        await settle(tester);
      }

      await openShell(tester, _tablet);
      await tapRow(tester, 'alpha.md');
      await click('charlie.md', LogicalKeyboardKey.shiftLeft);
      expect(find.text('Selected: 3'), findsOne);
      expect(key('selection-bar'), findsOne);
      await click('bravo.md', LogicalKeyboardKey.shiftLeft);
      expect(find.text('Selected: 2'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('selection-bar'), findsNothing);

      // The open note is one of the two.
      await click('charlie.md', LogicalKeyboardKey.controlLeft);
      expect(find.text('Selected: 2'), findsOne);
      // A finger goes on from there.
      await tapRow(tester, 'bravo.md');
      expect(find.text('Selected: 3'), findsOne);
    });

    testWidgets("a pinned note's copy is not marked by a tap", (tester) async {
      await openShell(tester, _tablet);
      await session.setPinned('bravo.md', pinned: true);
      await settle(tester);
      await startOn(tester, 'alpha.md');

      await tester.tap(find.text('bravo.md').first);
      await settle(tester);

      expect(find.text('Selected: 1'), findsOne);
      expect(find.byIcon(Icons.check_box_outline_blank), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(const Key('pinned-bravo.md')),
          matching: find.byIcon(Icons.check_box_outline_blank),
        ),
        findsNothing,
      );
    });
  });

  group('on a desktop', () {
    final linux = TargetPlatformVariant.only(TargetPlatform.linux);

    testWidgets(
      'the right-click menu starts it, the header carries the count',
      (tester) async {
        await openShell(tester, const Size(1400, 900), ownBar: true);
        final header = tester.getRect(key('tree-header'));
        final island = tester.getRect(key('tree-island'));
        final first = tester.getTopLeft(noteRow('Zulu'));

        await tester.tap(noteRow('alpha.md'), buttons: kSecondaryButton);
        await settle(tester);
        await tester.tap(key('menu-select'));
        await settle(tester);

        expect(find.text('Selected: 1'), findsOne);
        expect(tester.getRect(key('selection-header')), header);
        expect(tester.getRect(key('selection-bar')).bottom, island.bottom);
        // The header has the count, the bar the actions.
        expect(
          find.descendant(
            of: key('selection-header'),
            matching: key('selection-count'),
          ),
          findsOne,
        );
        expect(tester.getTopLeft(noteRow('Zulu')), first);
        // A click marks, as a tap does.
        await tapRow(tester, 'bravo.md');
        expect(find.text('Selected: 2'), findsOne);

        await tester.tap(key('selection-close'));
        await settle(tester);
        expect(key('selection-bar'), findsNothing);
      },
      variant: linux,
    );
    testWidgets('from the row the menu selected, Shift+click takes the rows '
        'between, and gives the tree the keys', (tester) async {
      await openShell(tester, const Size(1400, 900), ownBar: true);
      await tapRow(tester, 'Zulu');
      await tester.tap(
        noteRow('alpha.md'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      await tester.tap(key('menu-select'), kind: PointerDeviceKind.mouse);
      await settle(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      await tester.tap(noteRow('charlie.md'), kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await settle(tester);
      expect(find.text('Selected: 3'), findsOne);
      expect(find.byIcon(Icons.check_box), findsNWidgets(3));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('selection-bar'), findsNothing);
    }, variant: linux);

    testWidgets('a mark under a folder folded stays in the selection and goes '
        "in the desktop's own marks (#979)", (tester) async {
      await openShell(tester, const Size(1400, 900), ownBar: true);
      await chevron(tester, 'Zulu', open: true);

      // The desktop's marks: Zulu and the note in it, by Shift+click.
      await tapRow(tester, 'Zulu');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(noteRow('inner.md'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await settle(tester);
      await tester.tap(noteRow('inner.md'), buttons: kSecondaryButton);
      await settle(tester);
      expect(find.text('Selected: 2'), findsNWidgets(2)); // And the header's.
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);

      await chevron(tester, 'Zulu', open: false);
      await tester.tap(noteRow('Zulu'), buttons: kSecondaryButton);
      await settle(tester);
      expect(key('menu-rename'), findsOne, reason: "one mark is a row's own");
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);

      // The selection's: they stay, and the count says so.
      await chevron(tester, 'Zulu', open: true);
      await startOn(tester, 'inner.md');
      await tapRow(tester, 'alpha.md');
      await chevron(tester, 'Zulu', open: false);
      expect(find.text('Selected: 2'), findsOne);
    }, variant: linux);
  });

  group('in the grid', () {
    /// Shows the library as tiles, as the sort menu's choice does.
    Future<void> showGrid(WidgetTester tester) async {
      await session.setTreeView(TreeView.grid);
      session.notify();
      await settle(tester);
      expect(find.byType(FolderGrid), findsOne);
    }

    Finder tile(String path) => key('grid-tile-$path');

    Future<void> startOnTile(WidgetTester tester, String path) async {
      await tester.longPress(tile(path));
      await settle(tester);
      await tester.tap(key('menu-select'));
      await settle(tester);
    }

    testWidgets('Select starts it, a tap marks a tile, and no tile moves', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await showGrid(tester);
      final first = tester.getRect(tile('alpha.md'));

      await startOnTile(tester, 'alpha.md');

      expect(find.text('Selected: 1'), findsOne);
      expect(tester.getRect(tile('alpha.md')), first);
      expect(find.byIcon(Icons.check_box), findsOne);
      await tester.tap(tile('bravo.md'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(key('full-note'), findsNothing);
      await tester.tap(tile('bravo.md'));
      await settle(tester);
      expect(find.text('Selected: 1'), findsOne);
    });

    testWidgets('a folder is marked by its tile and entered by its corner', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await showGrid(tester);
      await startOnTile(tester, 'alpha.md');
      expect(key('tile-open-alpha.md'), findsNothing);

      await tester.tap(tile('Zulu'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(tester.widget<FolderGrid>(find.byType(FolderGrid)).folder, '');

      await tester.tap(key('tile-open-Zulu'));
      await settle(tester);
      expect(tester.widget<FolderGrid>(find.byType(FolderGrid)).folder, 'Zulu');
      // The marks went along into the folder.
      expect(find.text('Selected: 2'), findsOne);
      await tester.tap(tile('Zulu/inner.md'));
      await settle(tester);
      expect(find.text('Selected: 3'), findsOne);
    });

    testWidgets("the same marks are the list's and the grid's", (tester) async {
      await openShell(tester, _phone);
      await startOn(tester, 'alpha.md');
      await tapRow(tester, 'bravo.md');

      await showGrid(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(find.byIcon(Icons.check_box), findsNWidgets(2));
      await tester.tap(tile('charlie.md'));
      await settle(tester);

      await session.setTreeView(TreeView.list);
      session.notify();
      await settle(tester);
      expect(find.text('Selected: 3'), findsOne);
      expect(find.byIcon(Icons.check_box), findsNWidgets(3));
    });

    testWidgets('Back leaves the selection before it steps out of a folder', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await showGrid(tester);
      await startOnTile(tester, 'alpha.md');
      await tester.tap(key('tile-open-Zulu'));
      await settle(tester);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(key('selection-count'), findsNothing);
      expect(tester.widget<FolderGrid>(find.byType(FolderGrid)).folder, 'Zulu');

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(tester.widget<FolderGrid>(find.byType(FolderGrid)).folder, '');
    });

    testWidgets('the selection header selects the files of the folder shown', (
      tester,
    ) async {
      await openShell(tester, _phone);
      await session.createNote(parentPath: 'Zulu', name: 'second');
      await settle(tester);
      await showGrid(tester);
      await tester.tap(tile('Zulu'));
      await settle(tester);
      expect(key('selection-bar'), findsNothing);
      // Start on one of Zulu's files, then select all of its files.
      await startOnTile(tester, 'Zulu/inner.md');
      await tester.tap(key('selection-select-all'));
      await settle(tester);
      expect(find.text('Selected: 2'), findsOne);
      expect(key('full-note'), findsNothing);
    });

    testWidgets('an action goes through the bar, and ends it', (tester) async {
      await openShell(tester, _phone);
      await showGrid(tester);
      await startOnTile(tester, 'alpha.md');
      await tester.tap(tile('bravo.md'));
      await settle(tester);

      await tester.tap(key('selection-bar-pin'));
      await settle(tester);

      expect((await session.find('alpha.md'))!.pinned, isTrue);
      expect((await session.find('bravo.md'))!.pinned, isTrue);
      expect(key('selection-count'), findsNothing);
    });
  });
}
