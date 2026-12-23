// The folder grid (#727): the folder's children as tiles, the breadcrumb
// above them, and the ways a tile is opened, entered and renamed.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/folder_crumbs.dart';
import 'package:niman/src/ui/folder_grid.dart';
import 'package:niman/src/ui/folder_grid_tile.dart';
import 'package:niman/src/ui/tree.dart' show TreeRename;
import 'package:niman/src/ui/tree_marks.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() {
    session = FakeLibrarySession();
  });
  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  /// A bare [FolderGrid] over [session], with the callbacks recorded.
  ///
  /// [width] draws it in a pane that narrow — the sidebar's own minimum,
  /// near enough — so the breadcrumb's fold can be asked for.
  Widget gridFor({
    String folder = '',
    TreeSort sort = TreeSort.nameAsc,
    String? selectedPath,
    double? width,
    bool active = true,
    void Function(Note)? onOpen,
    ValueChanged<String>? onGoTo,
    VoidCallback? onUp,
    void Function(Note, Rect?)? onLongPress,
    void Function(Note, TapDownDetails)? onSecondaryTapDown,
    Future<void> Function(String, TapUpDetails)? onBackgroundSecondaryTapUp,
    void Function(Note)? onOpenInNewTab,
    ValueChanged<String>? onFolderResolved,
    ValueChanged<String>? onRename,
    ValueChanged<String>? onDelete,
    TreeRename? renaming,
    TreeMarks? marks,
    ValueChanged<List<String>>? onDeleteMarked,
  }) {
    final grid = FolderGrid(
      controller: session,
      folder: folder,
      sort: sort,
      selectedPath: selectedPath,
      active: active,
      onOpen: onOpen ?? (_) {},
      onGoTo: onGoTo ?? (_) {},
      onUp: onUp ?? () {},
      onLongPress: onLongPress,
      onSecondaryTapDown: onSecondaryTapDown,
      onBackgroundSecondaryTapUp: onBackgroundSecondaryTapUp,
      onOpenInNewTab: onOpenInNewTab,
      onFolderResolved: onFolderResolved,
      onRename: onRename,
      onDelete: onDelete,
      renaming: renaming,
      marks: marks,
      onDeleteMarked: onDeleteMarked,
    );
    return MaterialApp(
      home: Scaffold(
        body: width == null
            ? grid
            : Align(
                child: SizedBox(width: width, child: grid),
              ),
      ),
    );
  }

  testWidgets("the grid draws the folder's children, folders first", (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Meetings');
    await session.createNote(parentPath: '', name: 'Ideas');
    await session.createNote(parentPath: '', name: 'alpha');

    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('grid-tile-Meetings')), findsOneWidget);
    expect(find.byKey(const Key('grid-tile-Ideas.md')), findsOneWidget);
    expect(find.byKey(const Key('grid-tile-alpha.md')), findsOneWidget);
    expect(find.text('Ideas.md'), findsOneWidget);
    expect(find.text('alpha.md'), findsOneWidget);
    // A folder tile leads a note tile.
    expect(
      tester.getTopLeft(find.byKey(const Key('grid-tile-Meetings'))).dx,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('grid-tile-Ideas.md'))).dx,
      ),
    );
  });

  testWidgets('a tap opens a note and enters a folder', (tester) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Meetings');
    await session.createNote(parentPath: '', name: 'Ideas');
    Note? opened;
    await tester.pumpWidget(gridFor(onOpen: (note) => opened = note));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('grid-tile-Ideas.md')));
    expect(opened?.name, 'Ideas.md');
    await tester.tap(find.byKey(const Key('grid-tile-Meetings')));
    expect(opened?.name, 'Meetings');
    expect(opened?.isDir, isTrue);
  });

  testWidgets('the breadcrumb walks up and straight to a folder', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createFolder(parentPath: 'Projects', name: 'Niman');
    await session.createNote(parentPath: 'Projects/Niman', name: 'Roadmap');

    final opened = <String>[];
    var ups = 0;
    await tester.pumpWidget(
      gridFor(folder: 'Projects/Niman', onGoTo: opened.add, onUp: () => ups++),
    );
    await tester.pumpAndSettle();

    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Niman'), findsOneWidget);
    await tester.tap(find.byKey(const Key('folder-up')));
    expect(ups, 1);
    await tester.tap(find.text('Projects'));
    expect(opened, ['Projects']);
    expect(
      find.byKey(const Key('grid-tile-Projects/Niman/Roadmap.md')),
      findsOneWidget,
    );
  });

  testWidgets('Up is disabled at the root, not hidden', (tester) async {
    await session.open('/lib', create: false);
    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();

    final button = tester.widget<IconButton>(
      find.byKey(const Key('folder-up')),
    );
    expect(button.onPressed, isNull);
    expect(find.byKey(const Key('folder-up')), findsOneWidget);
  });

  testWidgets('an empty folder invites a note', (tester) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Meetings');
    await tester.pumpWidget(gridFor(folder: 'Meetings'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing in Meetings yet'), findsOneWidget);
    expect(find.text('Tap + to make a note or a folder here.'), findsOneWidget);
  });

  testWidgets('a note is marked selected, its tile only', (tester) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'Ideas');
    await session.createNote(parentPath: '', name: 'alpha');
    await tester.pumpWidget(gridFor(selectedPath: 'Ideas.md'));
    await tester.pumpAndSettle();

    final selected =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byKey(const Key('grid-tile-Ideas.md')),
                    matching: find.byType(Container),
                  ),
                )
                .decoration
            as BoxDecoration?;
    expect(selected?.color, isNotNull);
  });

  testWidgets('the date is the field the folder is sorted by', (tester) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'Ideas');
    session.setNoteMetrics(
      'Ideas.md',
      modified: DateTime(2026, 1, 2),
      created: DateTime(2026, 3, 4),
    );

    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();
    expect(find.text('2026-01-02'), findsOneWidget);

    await tester.pumpWidget(gridFor(sort: TreeSort.createdAsc));
    await tester.pumpAndSettle();
    expect(find.text('2026-03-04'), findsOneWidget);
  });

  testWidgets('a pinned note wears a filled pin', (tester) async {
    await session.open('/lib', create: false);
    await session.createNote(
      parentPath: '',
      name: 'Roadmap',
      content: '---\npinned: true\n---\nbody',
    );
    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('grid-tile-Roadmap.md')),
        matching: find.byIcon(Icons.push_pin),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an OCR sidecar follows its file, dimmed', (tester) async {
    await session.open('/lib', create: false);
    await session.seedFile('scan.pdf');
    await session.seedFile('scan.pdf.ocr.md');
    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('grid-tile-scan.pdf')), findsOneWidget);
    expect(find.byKey(const Key('grid-tile-scan.pdf.ocr.md')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('grid-tile-scan.pdf.ocr.md')),
        matching: find.byIcon(Icons.document_scanner_outlined),
      ),
      findsOneWidget,
    );
    // The sidecar sits right after its file.
    expect(
      tester.getTopLeft(find.byKey(const Key('grid-tile-scan.pdf'))).dx,
      lessThan(
        tester
            .getTopLeft(find.byKey(const Key('grid-tile-scan.pdf.ocr.md')))
            .dx,
      ),
    );
  });

  testWidgets('a folder takes the keys, and the arrows walk the tiles', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    // Folders lead the tiles: Zulu takes the keys above the notes.
    await session.createFolder(parentPath: '', name: 'Zulu');
    await session.createNote(parentPath: '', name: 'alpha');
    await session.createNote(parentPath: '', name: 'bravo');
    final opened = <String>[];
    await tester.pumpWidget(gridFor(onOpen: (note) => opened.add(note.name)));
    await tester.pumpAndSettle();

    // A folder's click takes the keys for the walk (#727).
    await tester.tap(find.byKey(const Key('grid-tile-Zulu')));
    await tester.pumpAndSettle();
    expect(opened, ['Zulu']);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, ['Zulu', 'alpha.md']);

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened.last, 'Zulu');
  });

  testWidgets('an empty folder keeps the keys and its way up', (tester) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createFolder(parentPath: 'Projects', name: 'Empty');
    var ups = 0;
    await tester.pumpWidget(gridFor(folder: 'Projects'));
    await tester.pumpAndSettle();

    // The folder's click takes the keys, and the shell enters it.
    await tester.tap(find.byKey(const Key('grid-tile-Projects/Empty')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      gridFor(folder: 'Projects/Empty', onUp: () => ups++),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('grid-tile-Projects/Empty')), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(ups, 1, reason: 'Backspace leaves an empty folder');
    await sendWithModifiers(tester, LogicalKeyboardKey.arrowUp, [
      LogicalKeyboardKey.altLeft,
    ]);
    expect(ups, 2, reason: 'and so does Alt+Up');
  });

  testWidgets('a click on a note tile leaves the keyboard where it is', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'alpha');
    await session.createNote(parentPath: '', name: 'bravo');
    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();

    // A note opens for writing: the grid must not hold the keys it takes
    // for the walk, or the note could not be typed into (#727).
    await tester.tap(find.byKey(const Key('grid-tile-alpha.md')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'nothing took the arrow, and nothing renamed',
    );
  });

  testWidgets('F2 and Delete act on the cursor', (tester) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Zulu');
    await session.createNote(parentPath: '', name: 'alpha');
    final renamed = <String>[];
    final deleted = <String>[];
    await tester.pumpWidget(
      gridFor(onRename: renamed.add, onDelete: deleted.add),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('grid-tile-Zulu')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f2);
    await tester.pumpAndSettle();
    expect(renamed, ['alpha.md']);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(deleted, ['alpha.md']);
  });

  testWidgets("a long press offers the tile's own menu", (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await session.open('/lib', create: false);
      await session.createNote(parentPath: '', name: 'alpha');
      Note? pressed;
      await tester.pumpWidget(
        gridFor(onLongPress: (note, _) => pressed = note),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.byKey(const Key('grid-tile-alpha.md')));
      await tester.pumpAndSettle();
      expect(pressed?.name, 'alpha.md');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('rename in place lays the tree field over the tile', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'alpha');
    String? submitted;
    var cancelled = 0;
    await tester.pumpWidget(
      gridFor(
        renaming: (
          path: 'alpha.md',
          submit: (name) async {
            submitted = name;
            return null;
          },
          cancel: () => cancelled++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = find.byKey(const Key('tree-rename-field'));
    expect(field, findsOneWidget);
    // Wider than a tile, so a name can be read as it is typed.
    expect(tester.getSize(field).width, greaterThanOrEqualTo(200));
    await tester.enterText(field, 'Roadmap');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(submitted, 'Roadmap');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(cancelled, 0);
  });

  testWidgets('a narrow pane folds the middle crumbs into a menu', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createFolder(parentPath: 'Projects', name: 'Niman');
    await session.createFolder(parentPath: 'Projects/Niman', name: 'Docs');
    final opened = <String>[];
    await tester.pumpWidget(
      gridFor(folder: 'Projects/Niman/Docs', width: 220, onGoTo: opened.add),
    );
    await tester.pumpAndSettle();

    // The root and the folder shown stay; the middle folds away.
    expect(find.byKey(const Key('crumbs-more')), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Docs'), findsOneWidget);
    expect(find.text('Projects'), findsNothing);

    await tester.tap(find.byKey(const Key('crumbs-more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('crumb-Projects/Niman')), findsOneWidget);
    await tester.tap(find.byKey(const Key('crumb-Projects/Niman')));
    await tester.pumpAndSettle();
    expect(opened, ['Projects/Niman']);
  });

  testWidgets('the crumbs fold at the size the system draws them', (
    tester,
  ) async {
    Widget crumbsAt(double scale) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Align(
            child: SizedBox(
              width: 380,
              child: FolderCrumbs(
                folder: 'Projects/Niman',
                onOpen: (_) {},
                onUp: () {},
                onMove: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    );

    // Unscaled, the three crumbs fit the pane.
    await tester.pumpWidget(crumbsAt(1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('crumbs-more')), findsNothing);
    expect(find.text('Projects'), findsOneWidget);

    // A system text scale draws them wider: they fold rather than spill
    // out of the row.
    await tester.pumpWidget(crumbsAt(1.5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('crumbs-more')), findsOneWidget);
    expect(find.text('Projects'), findsNothing);
  });

  testWidgets('a folder that is gone falls back to the nearest that is not', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createNote(parentPath: 'Projects', name: 'Roadmap');
    String? resolved;
    await tester.pumpWidget(
      gridFor(
        folder: 'Projects/Gone',
        onFolderResolved: (path) => resolved = path,
      ),
    );
    await tester.pumpAndSettle();

    expect(resolved, 'Projects');
    expect(
      find.byKey(const Key('grid-tile-Projects/Roadmap.md')),
      findsOneWidget,
    );
  });

  testWidgets('a read the grid has moved on from does not pull it back', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createFolder(parentPath: 'Projects', name: 'Niman');
    await session.createNote(parentPath: 'Projects', name: 'Roadmap');
    final resolved = <String>[];
    final gate = session.childrenGate = Completer<void>();
    await tester.pumpWidget(
      gridFor(folder: 'Projects/Niman', onFolderResolved: resolved.add),
    );
    await tester.pump();
    // Up before the first read is back: two reads are out, the first for
    // a folder that still exists but is no longer the one shown.
    await tester.pumpWidget(
      gridFor(folder: 'Projects', onFolderResolved: resolved.add),
    );
    await tester.pump();
    gate.complete();
    session.childrenGate = null;
    await tester.pumpAndSettle();

    expect(resolved, isEmpty);
    expect(
      find.byKey(const Key('grid-tile-Projects/Roadmap.md')),
      findsOneWidget,
    );
  });

  testWidgets('the empty space answers for the folder shown, a tile itself', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createNote(parentPath: 'Projects', name: 'Roadmap');
    final background = <String>[];
    final tileMenu = <String>[];
    await tester.pumpWidget(
      gridFor(
        folder: 'Projects',
        onSecondaryTapDown: (note, _) => tileMenu.add(note.path),
        onBackgroundSecondaryTapUp: (folder, _) async => background.add(folder),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('grid-tile-Projects/Roadmap.md'))),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(tileMenu, ['Projects/Roadmap.md']);
    expect(background, isEmpty, reason: 'a tile keeps its own menu');

    // Below the tiles, inside the viewport: the folder shown is "here".
    final grid = tester.getRect(find.byKey(const Key('folder-grid-scroll')));
    await tester.tapAt(
      Offset(grid.center.dx, grid.bottom - 20),
      buttons: kSecondaryMouseButton,
    );
    await tester.pumpAndSettle();
    expect(background, ['Projects']);
  });

  testWidgets('a modified key is left to the app accelerators', (tester) async {
    await session.open('/lib', create: false);
    // The grid shows Projects, with a folder of its own to take the keys
    // from, and a parent to go up to.
    await session.createFolder(parentPath: '', name: 'Projects');
    await session.createFolder(parentPath: 'Projects', name: 'Zulu');
    await session.createNote(parentPath: 'Projects', name: 'alpha');
    await session.createNote(parentPath: 'Projects', name: 'bravo');
    final opened = <String>[];
    var ups = 0;
    await tester.pumpWidget(
      gridFor(
        folder: 'Projects',
        onOpen: (note) => opened.add(note.path),
        onUp: () => ups++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('grid-tile-Projects/Zulu')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    opened.clear();

    // Ctrl+Shift+PageDown is the journal's, Alt+Right the notes'
    // history: the walk must not shadow either (#23).
    await sendWithModifiers(tester, LogicalKeyboardKey.pageDown, [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.shiftLeft,
    ]);
    await sendWithModifiers(tester, LogicalKeyboardKey.arrowRight, [
      LogicalKeyboardKey.altLeft,
    ]);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, ['Projects/bravo.md'], reason: 'the cursor did not move');

    // Alt+Up is the pane's own way up, and keeps its key.
    await sendWithModifiers(tester, LogicalKeyboardKey.arrowUp, [
      LogicalKeyboardKey.altLeft,
    ]);
    expect(ups, 1);
  });

  testWidgets('a middle click opens a note in a tab of its own', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'alpha');
    final tabs = <String>[];
    await tester.pumpWidget(gridFor(onOpenInNewTab: (n) => tabs.add(n.path)));
    await tester.pumpAndSettle();

    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('grid-tile-alpha.md'))),
      buttons: kMiddleMouseButton,
    );
    await tester.pumpAndSettle();
    expect(tabs, ['alpha.md']);
  });

  testWidgets('a hidden grid does not re-read its folder on a revision', (
    tester,
  ) async {
    await session.open('/lib', create: false);
    await session.createNote(parentPath: '', name: 'alpha');
    await tester.pumpWidget(gridFor(active: false));
    await tester.pumpAndSettle();
    final reads = session.childrenCalls;

    // A revision that adds a row: the pane on screen would read again.
    await session.createNote(parentPath: '', name: 'bravo');
    await tester.pumpAndSettle();
    expect(session.childrenCalls, reads, reason: 'hidden, nothing asks again');

    await tester.pumpWidget(gridFor());
    await tester.pumpAndSettle();
    expect(session.childrenCalls, greaterThan(reads));
  });

  // The tree's own rules (test/widget/tree_marks_test.dart), over the tiles.
  group('several tiles, as a file manager selects', () {
    const shift = LogicalKeyboardKey.shiftLeft;
    const ctrl = LogicalKeyboardKey.controlLeft;
    late TreeMarks marks;
    late List<String> opened;
    late List<Set<String>> deleted;
    late List<String> deletedOne;

    setUp(() {
      marks = TreeMarks();
      opened = [];
      deleted = [];
      deletedOne = [];
    });
    tearDown(() => marks.dispose());

    Set<String> marked() => marks.toList().toSet();
    Finder tile(String path) => find.byKey(Key('grid-tile-$path'));
    Finder box(String path) => find.byKey(Key('tile-box-$path'));

    Widget grid({String folder = '', String? selected}) => gridFor(
      folder: folder,
      selectedPath: selected,
      // Three tiles to a line.
      width: 300,
      marks: marks,
      onOpen: (note) => opened.add(note.path),
      onDelete: deletedOne.add,
      onDeleteMarked: (paths) => deleted.add(paths.toSet()),
    );

    /// Zulu and the notes a to g, `a` open: Zulu a b / c d e / f g.
    Future<void> pump(WidgetTester tester) async {
      await session.open('/lib', create: false);
      await session.createFolder(parentPath: '', name: 'Zulu');
      await session.createNote(parentPath: 'Zulu', name: 'inner');
      for (final name in ['a', 'b', 'c', 'd', 'e', 'f', 'g']) {
        await session.createNote(parentPath: '', name: name);
      }
      await tester.pumpWidget(grid(selected: 'a.md'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(tile('c.md')).dx,
        tester.getTopLeft(tile('Zulu')).dx,
      );
    }

    Future<void> hold(
      WidgetTester tester,
      List<LogicalKeyboardKey> held,
      Future<void> Function() act,
    ) async {
      for (final key in held) {
        await tester.sendKeyDownEvent(key);
      }
      await act();
      for (final key in held.reversed) {
        await tester.sendKeyUpEvent(key);
      }
      await tester.pumpAndSettle();
    }

    Future<void> click(
      WidgetTester tester,
      Finder target, [
      List<LogicalKeyboardKey> held = const [],
    ]) => hold(
      tester,
      held,
      () => tester.tap(target, kind: PointerDeviceKind.mouse),
    );

    Future<void> press(
      WidgetTester tester,
      LogicalKeyboardKey key, [
      List<LogicalKeyboardKey> held = const [],
    ]) => hold(tester, held, () => tester.sendKeyEvent(key));

    Set<String> filled(WidgetTester tester) => {
      for (final tile in tester.widgetList<FolderGridTile>(
        find.byType(FolderGridTile),
      ))
        if (tile.selected) tile.note.path,
    };

    testWidgets('a range starts from the tile picked first and shrinks back', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, tile('b.md'));
      expect(opened, ['b.md']);
      await click(tester, tile('e.md'), [shift]);
      expect(marked(), {'b.md', 'c.md', 'd.md', 'e.md'});
      expect(filled(tester), marked());
      await click(tester, tile('c.md'), [shift]);
      expect(marked(), {'b.md', 'c.md'});
      await click(tester, tile('Zulu'), [shift]);
      expect(marked(), {'Zulu', 'a.md', 'b.md'});
      expect(opened, ['b.md'], reason: 'a mark opens none');
    });

    testWidgets('in the selection and from a box ticked too', (tester) async {
      await pump(tester);
      marks.start('c.md');
      await tester.pumpAndSettle();
      await click(tester, tile('e.md'), [shift]);
      expect(marked(), {'c.md', 'd.md', 'e.md'});
      await click(tester, tile('g.md'));
      await click(tester, tile('f.md'), [shift]);
      expect(marked(), {'f.md', 'g.md'});

      marks
        ..clear()
        ..boxes = true;
      await tester.pumpWidget(grid(selected: 'a.md'));
      await tester.pumpAndSettle();
      await click(tester, box('d.md'));
      await click(tester, tile('f.md'), [shift]);
      expect(marked(), {'d.md', 'e.md', 'f.md'});
      await click(tester, box('e.md'), [shift]);
      expect(marked(), {'d.md', 'e.md'});
      expect(opened, isEmpty);
    });

    testWidgets('Ctrl picks one tile more beside the open one, Ctrl+Shift a '
        'range more', (tester) async {
      await pump(tester);
      await click(tester, tile('c.md'), [ctrl]);
      expect(marked(), {'a.md', 'c.md'});
      await click(tester, tile('f.md'), [ctrl]);
      await click(tester, tile('g.md'), [ctrl, shift]);
      expect(marked(), {'a.md', 'c.md', 'f.md', 'g.md'});
      await click(tester, tile('a.md'), [ctrl]);
      expect(marked(), {'c.md', 'f.md', 'g.md'});
      expect(filled(tester), marked());
      expect(opened, isEmpty);

      // The cursor is on the tile let go of; the marked ones are deleted.
      await press(tester, LogicalKeyboardKey.delete);
      expect(deleted.single, {'c.md', 'f.md', 'g.md'});
      expect(deletedOne, isEmpty);
    });

    testWidgets('Shift with the keys that walk takes the tiles on the way', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, tile('b.md'), [ctrl]);
      await press(tester, LogicalKeyboardKey.arrowDown, [shift]);
      expect(marked(), {'b.md', 'c.md', 'd.md', 'e.md'});
      await press(tester, LogicalKeyboardKey.arrowLeft, [shift]);
      expect(marked(), {'b.md', 'c.md', 'd.md'});
      await press(tester, LogicalKeyboardKey.home, [shift]);
      expect(marked(), {'Zulu', 'a.md', 'b.md'});
      // A plain arrow marks nothing, and the next range starts after it.
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight, [shift]);
      expect(marked(), {'a.md', 'b.md'});
      await press(tester, LogicalKeyboardKey.space);
      expect(marked(), {'a.md'});
    });

    testWidgets('a range begun with the keys starts from the open note', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, tile('Zulu'));
      await tester.pumpWidget(grid(folder: 'Zulu'));
      await tester.pumpWidget(grid(selected: 'c.md'));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowRight, [shift]);
      expect(marked(), {'c.md', 'd.md'});
    });

    testWidgets('Ctrl+A takes every tile, Esc and a click on the empty space '
        'let them go', (tester) async {
      await pump(tester);
      await click(tester, tile('b.md'), [ctrl]);
      await press(tester, LogicalKeyboardKey.keyA, [ctrl]);
      expect(marks.length, 8);
      await press(tester, LogicalKeyboardKey.escape);
      expect(marked(), isEmpty);

      await press(tester, LogicalKeyboardKey.keyA, [ctrl]);
      final empty =
          tester.getBottomRight(find.byKey(const Key('folder-grid-scroll'))) -
          const Offset(20, 20);
      await tester.tapAt(empty);
      await tester.pumpAndSettle();
      expect(marks.length, 8, reason: 'a finger does not');
      await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(marked(), isEmpty);
    });

    testWidgets('another folder shown lets go of what is out of sight', (
      tester,
    ) async {
      await pump(tester);
      await click(tester, tile('b.md'), [ctrl]);
      await tester.pumpWidget(grid(folder: 'Zulu'));
      await tester.pumpAndSettle();
      expect(marked(), isEmpty);

      // The selection counts them, and keeps them.
      marks.start('b.md');
      await tester.pumpWidget(grid());
      await tester.pumpWidget(grid(folder: 'Zulu'));
      await tester.pumpAndSettle();
      expect(marked(), {'b.md'});
    });
  });
}
