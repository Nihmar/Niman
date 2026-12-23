// #712: several tree rows at once, and the tree's last keys — Shift+click
// and Shift+the arrows mark rows, Space marks one, Esc lets go; a right
// click on a marked row opens the rows' menu, Delete deletes them all;
// Ctrl+Enter opens a note in a new tab, and letters jump by name.
//
// And the selection as a system's file manager makes one: a range from the
// row picked first, Ctrl/Cmd to pick one more, everything, and nothing.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:niman/src/ui/tree_marks.dart';
import 'package:niman/src/ui/tree_row_tile.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession session;
  late _Calls calls;

  setUp(() {
    session = FakeLibrarySession();
    calls = _Calls();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
    calls.marks.dispose();
  });

  Future<void> pump(WidgetTester tester) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Zulu');
    for (final name in ['alpha', 'bravo', 'charlie', 'delta']) {
      await session.createNote(parentPath: '', name: name);
    }
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _Host(session: session, calls: calls),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A folder's click gives the tree the keys.
    await tester.tap(noteRow('Zulu'));
    await tester.pumpAndSettle();
  }

  Future<void> shiftTap(WidgetTester tester, String name) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(noteRow(name));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
  }

  testWidgets('Shift+click marks a range; a right click on it opens the '
      "rows' menu, Delete deletes them all", (tester) async {
    await pump(tester);
    await tester.tap(noteRow('alpha.md'));
    await tester.pumpAndSettle();
    await shiftTap(tester, 'charlie.md');
    expect(calls.opened, ['Zulu', 'alpha.md'], reason: 'a mark opens none');

    await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.menus.single, {'alpha.md', 'bravo.md', 'charlie.md'});
    expect(calls.rowMenus, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(calls.deleted.single, {'alpha.md', 'bravo.md', 'charlie.md'});

    // The marks went with the delete: a right click is a row's again.
    await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.rowMenus, ['bravo.md']);
  });

  testWidgets('Shift+arrows and Space mark from the keyboard, Esc lets go', (
    tester,
  ) async {
    await pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    await tester.tap(noteRow('charlie.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.menus.single, {'Zulu', 'alpha.md', 'bravo.md', 'charlie.md'});

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.tap(noteRow('charlie.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.rowMenus, ['charlie.md']);
  });

  testWidgets('Delete on a marked row deletes the marks; on any other row it '
      'deletes that row alone and the marks let go (#979)', (tester) async {
    await pump(tester);
    await tester.tap(noteRow('alpha.md'));
    await tester.pumpAndSettle();
    await shiftTap(tester, 'charlie.md');

    // The cursor leaves the marks by a plain arrow: they stay marked.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(calls.deleted, isEmpty);
    expect(calls.deletedOne, ['delta.md']);

    // They let go with it: back on a once-marked row, Delete is its own.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(calls.deleted, isEmpty);
    expect(calls.deletedOne, ['delta.md', 'charlie.md']);

    // Marked again, with the cursor on one of them.
    await tester.tap(noteRow('alpha.md'));
    await tester.pumpAndSettle();
    await shiftTap(tester, 'charlie.md');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(calls.deleted.single, {'alpha.md', 'bravo.md', 'charlie.md'});
  });

  testWidgets('a menu that was dismissed leaves the marks standing (#979)', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(noteRow('alpha.md'));
    await tester.pumpAndSettle();
    await shiftTap(tester, 'bravo.md');
    // The menu opens and is dismissed without acting.
    await tester.tap(noteRow('alpha.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.menus, hasLength(1));
    await tester.tap(noteRow('bravo.md'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(calls.menus.last, {'alpha.md', 'bravo.md'});
    expect(calls.rowMenus, isEmpty);
  });

  testWidgets('marks of rows that left the tree are dropped, so Delete does '
      'not go to paths that are gone (#979)', (tester) async {
    await pump(tester);
    await tester.tap(noteRow('alpha.md'));
    await tester.pumpAndSettle();
    await shiftTap(tester, 'charlie.md');
    await session.delete('alpha.md');
    await session.delete('bravo.md');
    await tester.pumpAndSettle();
    expect(noteRow('alpha.md'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(calls.deleted, isEmpty);
    expect(calls.deletedOne, ['charlie.md']);
  });

  testWidgets('Ctrl+Enter opens in a new tab; letters jump by name', (
    tester,
  ) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(calls.newTabs, ['charlie.md']);

    await tester.pump(const Duration(seconds: 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(calls.opened.last, 'bravo.md');
  });

  group('as a file manager selects', () {
    Set<String> marked() => calls.marks.toList().toSet();

    Future<void> click(
      WidgetTester tester,
      Finder target, {
      List<LogicalKeyboardKey> held = const [],
    }) async {
      for (final key in held) {
        await tester.sendKeyDownEvent(key);
      }
      await tester.tap(target, kind: PointerDeviceKind.mouse);
      for (final key in held.reversed) {
        await tester.sendKeyUpEvent(key);
      }
      await tester.pumpAndSettle();
    }

    const shift = LogicalKeyboardKey.shiftLeft;
    const ctrl = LogicalKeyboardKey.controlLeft;
    const cmd = LogicalKeyboardKey.metaLeft;

    Future<void> press(
      WidgetTester tester,
      LogicalKeyboardKey key, {
      List<LogicalKeyboardKey> held = const [],
    }) async {
      for (final key in held) {
        await tester.sendKeyDownEvent(key);
      }
      await tester.sendKeyEvent(key);
      for (final key in held.reversed) {
        await tester.sendKeyUpEvent(key);
      }
      await tester.pumpAndSettle();
    }

    Finder box(String path) => find.byKey(Key('row-box-$path'));

    /// The rows wearing the selection's fill.
    Set<String> filled(WidgetTester tester) => {
      for (final row in tester.widgetList<TreeRowTile>(
        find.byType(TreeRowTile),
      ))
        if (row.selected) row.note.path,
    };

    testWidgets('a range starts from the first row picked, whichever way the '
        'next goes', (tester) async {
      await pump(tester);
      await click(tester, noteRow('bravo.md'));
      await click(tester, noteRow('delta.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md', 'delta.md'});

      // Shorter, from the same row.
      await click(tester, noteRow('charlie.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md'});
      // And over to its other side.
      await click(tester, noteRow('Zulu'), held: [shift]);
      expect(marked(), {'Zulu', 'alpha.md', 'bravo.md'});
      expect(calls.opened, ['Zulu', 'bravo.md'], reason: 'a mark opens none');
    });

    testWidgets('in the selection a range starts from the last row picked', (
      tester,
    ) async {
      await pump(tester);
      calls.marks.start('bravo.md');
      await tester.pumpAndSettle();
      await click(tester, noteRow('delta.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md', 'delta.md'});
      await click(tester, noteRow('charlie.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md'});

      // A row tapped is the next range's start.
      calls.marks.clear();
      calls.marks.start('delta.md');
      await tester.pumpAndSettle();
      await click(tester, noteRow('alpha.md'));
      expect(marked(), {'delta.md', 'alpha.md'});
      await click(tester, noteRow('bravo.md'), held: [shift]);
      expect(marked(), {'alpha.md', 'bravo.md'});
      expect(calls.marks.selecting, isTrue);
    });

    testWidgets('with the boxes shown a range starts from the box ticked, on '
        'a box or on a row', (tester) async {
      calls.marks.boxes = true;
      await pump(tester);
      await click(tester, box('bravo.md'));
      await click(tester, noteRow('delta.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md', 'delta.md'});
      await click(tester, box('charlie.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md'});
      // A click on a row opens it, and leaves the marks.
      await click(tester, noteRow('delta.md'));
      expect(calls.opened.last, 'delta.md');
      expect(marked(), {'bravo.md', 'charlie.md'});
    });

    testWidgets('Ctrl or Cmd picks one row more, or lets it go, and the row '
        'that was selected stays in', (tester) async {
      await pump(tester);
      await click(tester, noteRow('alpha.md'));
      await click(tester, noteRow('charlie.md'), held: [ctrl]);
      expect(marked(), {'alpha.md', 'charlie.md'});
      expect(filled(tester), {'alpha.md', 'charlie.md'});
      await click(tester, noteRow('delta.md'), held: [cmd]);
      expect(marked(), {'alpha.md', 'charlie.md', 'delta.md'});
      // Let go, the open note does not look selected.
      await click(tester, noteRow('alpha.md'), held: [ctrl]);
      expect(marked(), {'charlie.md', 'delta.md'});
      expect(filled(tester), {'charlie.md', 'delta.md'});
      expect(calls.opened, ['Zulu', 'alpha.md']);
      expect(calls.newTabs, isEmpty);
    });

    testWidgets('Ctrl on a row in the selected folder leaves the folder out', (
      tester,
    ) async {
      await pump(tester);
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowRight);
      await click(tester, noteRow('inner.md'), held: [ctrl]);
      expect(marked(), {'Zulu/inner.md'});
    });

    testWidgets('with the boxes shown Ctrl adds nothing that is not ticked', (
      tester,
    ) async {
      calls.marks.boxes = true;
      await pump(tester);
      await click(tester, noteRow('alpha.md'));
      await click(tester, noteRow('charlie.md'), held: [ctrl]);
      expect(marked(), {'charlie.md'});
    });

    testWidgets('Ctrl+Shift adds a range to what is marked', (tester) async {
      await pump(tester);
      await click(tester, noteRow('Zulu'));
      await click(tester, noteRow('bravo.md'), held: [ctrl]);
      await click(tester, noteRow('delta.md'), held: [ctrl, shift]);
      expect(marked(), {'Zulu', 'bravo.md', 'charlie.md', 'delta.md'});
      await click(tester, noteRow('charlie.md'), held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md'});
    });

    testWidgets('a range takes the rows on screen: those of an open folder, '
        'none of a folded one', (tester) async {
      await pump(tester);
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await tester.pumpAndSettle();
      await click(tester, noteRow('Zulu'));
      await click(tester, noteRow('alpha.md'), held: [shift]);
      expect(marked(), {'Zulu', 'alpha.md'});

      await click(tester, noteRow('Zulu'));
      await press(tester, LogicalKeyboardKey.arrowRight);
      await click(tester, noteRow('alpha.md'), held: [shift]);
      expect(marked(), {'Zulu', 'Zulu/inner.md', 'alpha.md'});
    });

    testWidgets('a folder unfolded by its arrow leaves the range where it '
        'began', (tester) async {
      await pump(tester);
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await tester.pumpAndSettle();
      final arrow = find.byIcon(Icons.chevron_right);
      await click(tester, noteRow('bravo.md'));
      await click(tester, arrow);
      await click(tester, noteRow('inner.md'), held: [shift]);
      expect(marked(), {'Zulu/inner.md', 'alpha.md', 'bravo.md'});

      await click(tester, noteRow('alpha.md'), held: [ctrl]);
      await click(tester, find.byIcon(Icons.expand_more));
      await click(tester, noteRow('charlie.md'), held: [shift]);
      expect(marked(), {'alpha.md', 'bravo.md', 'charlie.md'});
    });

    testWidgets('Shift with the arrows, Home and End grows and shrinks the '
        'range from where it began', (tester) async {
      await pump(tester);
      await click(tester, noteRow('Zulu'));
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown, held: [shift]);
      await press(tester, LogicalKeyboardKey.arrowDown, held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md', 'delta.md'});
      await press(tester, LogicalKeyboardKey.arrowUp, held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md'});
      await press(tester, LogicalKeyboardKey.home, held: [shift]);
      expect(marked(), {'Zulu', 'alpha.md', 'bravo.md'});
      await press(tester, LogicalKeyboardKey.end, held: [shift]);
      expect(marked(), {'bravo.md', 'charlie.md', 'delta.md'});
    });

    testWidgets('Ctrl+A takes every row on screen, Esc lets them go', (
      tester,
    ) async {
      await pump(tester);
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      await tester.pumpAndSettle();
      for (final held in [ctrl, cmd]) {
        await press(tester, LogicalKeyboardKey.keyA, held: [held]);
        expect(marked(), {
          'Zulu',
          'alpha.md',
          'bravo.md',
          'charlie.md',
          'delta.md',
        });
        await press(tester, LogicalKeyboardKey.escape);
        expect(marked(), isEmpty);
      }
    });

    testWidgets('a click on the empty space lets the marks go, a tap by touch '
        'does not', (tester) async {
      await pump(tester);
      await click(tester, noteRow('alpha.md'));
      await click(tester, noteRow('bravo.md'), held: [shift]);
      final empty =
          tester.getBottomLeft(find.byType(NoteTree)) + const Offset(40, -20);
      await tester.tapAt(empty);
      await tester.pumpAndSettle();
      expect(marked(), {'alpha.md', 'bravo.md'});
      await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(marked(), isEmpty);

      calls.marks.start('alpha.md');
      await tester.pumpAndSettle();
      await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(calls.marks.selecting, isFalse);
    });

    testWidgets('Delete after a row was let go of is for those still marked', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, noteRow('alpha.md'));
      await click(tester, noteRow('charlie.md'), held: [shift]);
      await click(tester, noteRow('bravo.md'), held: [ctrl]);
      await press(tester, LogicalKeyboardKey.delete);
      expect(calls.deletedOne, isEmpty);
      expect(calls.deleted.single, {'alpha.md', 'charlie.md'});
    });

    testWidgets('a note opened from elsewhere is where the next range starts', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, noteRow('alpha.md'));
      FocusManager.instance.primaryFocus?.unfocus();
      tester.state<_HostState>(find.byType(_Host)).open('charlie.md');
      await tester.pumpAndSettle();
      await click(tester, noteRow('delta.md'), held: [shift]);
      expect(marked(), {'charlie.md', 'delta.md'});
    });

    testWidgets('a pinned copy is not marked: Shift from it starts at the top '
        'of the tree', (tester) async {
      await pump(tester);
      await session.setPinned('charlie.md', pinned: true);
      await tester.pumpAndSettle();
      final copy = find.byKey(const Key('pinned-charlie.md'));
      await click(tester, copy, held: [ctrl]);
      expect(marked(), isEmpty);
      await click(tester, noteRow('alpha.md'), held: [shift]);
      expect(marked(), {'Zulu', 'alpha.md'});
      await press(tester, LogicalKeyboardKey.home, held: [shift]);
      expect(marked(), {'Zulu'}, reason: 'the range stops at the tree');
    });
  });
}

final class _Calls {
  final marks = TreeMarks();
  final opened = <String>[];
  final newTabs = <String>[];
  final rowMenus = <String>[];
  final menus = <Set<String>>[];
  final deleted = <Set<String>>[];
  final deletedOne = <String>[];
}

final class _Host extends StatefulWidget {
  const new({required this.session, required this.calls});

  final FakeLibrarySession session;
  final _Calls calls;

  @override
  State<_Host> createState() => _HostState();
}

final class _HostState extends State<_Host> {
  final Set<String> _expanded = <String>{};
  String? _selected;

  /// Opens the note at [path] without the tree.
  void open(String path) => setState(() => _selected = path);

  @override
  Widget build(BuildContext context) {
    final calls = widget.calls;
    return NoteTree(
      controller: widget.session,
      selectedPath: _selected,
      expanded: _expanded,
      onToggle: (path) => setState(() {
        if (!_expanded.remove(path)) _expanded.add(path);
      }),
      onSelect: (note) {
        setState(() => _selected = note.path);
        calls.opened.add(note.path);
      },
      onOpenInNewTab: (note) => calls.newTabs.add(note.path),
      marks: calls.marks,
      onSecondaryTapDown: (note, _) => calls.rowMenus.add(note.path),
      onMarkedMenu: (paths, _) => calls.menus.add(paths.toSet()),
      onDeleteMarked: (paths) => calls.deleted.add(paths.toSet()),
      onDelete: calls.deletedOne.add,
    );
  }
}
