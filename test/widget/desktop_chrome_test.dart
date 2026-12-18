// T-PP-22: the desktop chrome — no window app bar, the tree's controls
// at the base of its column, and the open note's controls in the detail
// pane header; the phone keeps its app bar and FAB.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/search_box.dart';
import 'package:niman/src/ui/shell_detail_pane.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/trash.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late FakeWindowController window;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    // The desktop window: frameless with the app's own title bar.
    window = FakeWindowController(customTitleBar: true);
  });

  Widget buildApp() {
    return ProviderScope(
      overrides: [
        librarySessionProvider.overrideWithValue(controller),
        todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        windowControllerProvider.overrideWithValue(window),
      ],
      child: const NimanApp(),
    );
  }

  // By key: a short window drops the names under the icons.
  Finder railDest(String name) => find.byKey(Key('rail-$name'));

  Future<void> pumpShell(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await openLibrary(tester, filePicker);
  }

  testWidgets('wide: no window app bar, no note FAB, the rail has New and the '
      'trash, the column its header', (tester) async {
    await pumpShell(tester, const Size(1200, 900));

    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const Key('tree-header')), findsOne);
    expect(find.byKey(const Key('tree-footer')), findsNothing);
    expect(find.byKey(const Key('rail-new')), findsOne);
    expect(find.byKey(const Key('rail-trash')), findsOne);
    expect(find.byKey(const Key('toggle-sort')), findsOne);
    expect(find.byKey(const Key('new-note-fab')), findsNothing);
    // No note is open, so there is no row of note chrome.
    expect(find.byKey(const Key('note-top-bar')), findsNothing);
  });

  testWidgets(
    'wide: the trash opens as a floating window on a pointer (#712)',
    (tester) async {
      // A desktop's theme is pointer-dense; the platform is overridden so the
      // app builds one (tests default to Android). Reset before the test body
      // ends: the binding checks the debug variables then, not in a tear-down.
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      try {
        await pumpShell(tester, const Size(1200, 900));

        await tester.tap(find.byKey(const Key('rail-trash')));
        await settle(tester);

        expect(find.byKey(const Key('trash-window')), findsOne);
        expect(find.byType(TrashScreen), findsOne);
        // The window carries the title and close: no page app bar, no back.
        expect(find.byType(AppBar), findsNothing);
        expect(find.byKey(const Key('empty-trash-action')), findsOne);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets('wide: the create menu offers and runs all six actions', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));

    await tester.tap(find.byKey(const Key('rail-new')));
    await settle(tester);
    expect(find.byKey(const Key('journal-today-action')), findsOne);
    expect(find.byKey(const Key('new-note-action')), findsOne);
    expect(find.byKey(const Key('new-list-note-action')), findsOne);
    expect(find.byKey(const Key('new-from-template-action')), findsOne);
    expect(find.byKey(const Key('capture-web-page-action')), findsOne);
    expect(find.byKey(const Key('new-folder-action')), findsOne);

    await tester.tap(find.byKey(const Key('new-note-action')));
    await settle(tester);
    await tester.enterText(dialogField(), 'from the footer');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('from the footer.md'), isNotNull);
  });

  // The rail's New is the Files view's: it starts at the library root,
  // not beside the note open in a folder (which the palette and the
  // shortcuts still follow, by the library's rule).
  testWidgets("wide: the rail's New note goes in the root, whatever is "
      'open', (tester) async {
    await pumpShell(tester, const Size(1200, 900));
    await controller.createFolder(parentPath: '', name: 'Docs');
    await controller.createNote(parentPath: 'Docs', name: 'Plan');
    await settle(tester);
    await tester.tap(noteRow('Docs'));
    await settle(tester);
    await tester.tap(noteRow('Plan.md'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('rail-new')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('new-note-action')));
    await settle(tester);
    await tester.enterText(dialogField(), 'At root');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await controller.ops!.find('At root.md'), isNotNull);
    expect(await controller.ops!.find('Docs/At root.md'), isNull);
  });

  // #747: the rail's create menu and the header's sort chevron are the
  // tree's own — a pointer's 32 px rows on a pointer-dense theme (#296), not
  // Material's 48.
  testWidgets("wide: the create and sort menus run the tree's dense rows", (
    tester,
  ) async {
    // A desktop's theme is pointer-dense; the platform is overridden so the
    // app builds one (tests default to Android). Reset before the test body
    // ends: the binding checks the debug variables then, not in a tear-down.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await pumpShell(tester, const Size(1200, 900));

      await tester.tap(find.byKey(const Key('rail-new')));
      await settle(tester);
      expect(
        tester.getSize(find.byKey(const Key('new-note-action'))).height,
        pointerDenseItemHeight,
      );

      // Away from the menu closes it; the sort chevron opens its own.
      await tester.tapAt(const Offset(1100, 700));
      await settle(tester);
      await tester.tap(find.byKey(const Key('toggle-sort')));
      await settle(tester);
      expect(
        tester.getSize(find.byKey(const Key('sort-name'))).height,
        pointerDenseItemHeight,
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  // #173: one row of chrome above the note — the formatting on the
  // left, the note's ⋮ at the right end — and no header above it.
  testWidgets('wide: one row carries the toolbar and the note menu', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));
    await controller.createNote(parentPath: '', name: 'beta');
    await settle(tester);
    await tester.tap(noteRow('beta.md'));
    await settle(tester);

    expect(find.byKey(const Key('editor-header')), findsNothing);
    final bar = find.byKey(const Key('note-top-bar'));
    expect(bar, findsOne);
    // The formatting half of the row is covered where a note has text to
    // format (note_column_test); this harness's notes are not on disk.
    final menu = find.descendant(
      of: bar,
      matching: find.byKey(const Key('note-menu')),
    );
    expect(menu, findsOne);
  });

  testWidgets('the notes leave the outline and spelling to the panel', (
    tester,
  ) async {
    // Wherever the wide layout can show the panel — docked beside the
    // note, or over it on a window without room for both — the note's
    // outline and its spelling review live there, not in the status row
    // (#1002).
    Future<(bool, bool)> inPanel(Size size) async {
      await pumpShell(tester, size);
      await controller.createNote(parentPath: '', name: 'beta');
      await settle(tester);
      await tester.tap(noteRow('beta.md'));
      await settle(tester);
      final pane = tester.widget<ShellDetailPane>(
        find.byType(ShellDetailPane).first,
      );
      return (pane.outlineInDock, pane.spellCheckInDock);
    }

    expect(await inPanel(const Size(1200, 900)), (true, true));
    controller = FakeLibrarySession();
    expect(await inPanel(const Size(900, 900)), (
      true,
      true,
    ), reason: 'wide: the panel opens over the note');
  });

  testWidgets(
    'wide: the todo toolbar holds filter, sort, add and help; no FAB',
    (tester) async {
      await pumpShell(tester, const Size(1200, 900));
      await tester.tap(railDest('todo'));
      await settle(tester);

      // Filter and Sort lead the toolbar (one row), with Add task and the
      // format help trailing it; the phone's add FAB is gone on desktop, and
      // so are the Open/Done switch and the count.
      expect(find.byKey(const Key('todo-filter-button')), findsOne);
      expect(find.byKey(const Key('todo-sort-button')), findsOne);
      expect(find.byKey(const Key('todo-add-button')), findsOne);
      expect(find.byKey(const Key('todo-help')), findsOne);
      expect(find.byKey(const Key('todo-add')), findsNothing);
      expect(find.byKey(const Key('todo-view-switch')), findsNothing);
      expect(find.byKey(const Key('todo-count')), findsNothing);
      expect(
        tester.getCenter(find.byKey(const Key('todo-sort-button'))).dy,
        moreOrLessEquals(
          tester.getCenter(find.byKey(const Key('todo-filter-button'))).dy,
          epsilon: 1,
        ),
      );
      // A pane this wide holds the labelled pills.
      expect(find.text('Filter'), findsWidgets);
      expect(find.text('Due date'), findsWidgets);

      await tester.tap(find.byKey(const Key('todo-add-button')));
      await settle(tester);
      expect(find.byKey(const Key('todo-dialog-field')), findsOne);
      await tester.tap(find.text(AppStrings.todoCancel));
      await settle(tester);

      // The help opens over the tab: the rail stays on screen.
      await tester.tap(find.byKey(const Key('todo-help')));
      await settle(tester);
      expect(find.byKey(const Key('todo-help-dialog')), findsOne);
      expect(find.byKey(const Key('shell-rail')), findsOne);
      await tester.tap(find.byKey(const Key('todo-help-close')));
      await settle(tester);
      expect(find.byKey(const Key('todo-help-dialog')), findsNothing);
    },
    // A desktop's pane: a tablet's is narrower beside its labelled rail.
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('wide: the title bar toggles the tree, the rail stays', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));

    expect(find.byKey(const Key('title-bar')), findsOne);
    expect(find.byKey(const Key('tree-header')), findsOne);

    await tester.tap(find.byKey(const Key('toggle-sidebar')));
    await settle(tester);
    expect(find.byKey(const Key('tree-header')), findsNothing);
    expect(find.byKey(const Key('shell-rail')), findsOne);

    await tester.tap(find.byKey(const Key('toggle-sidebar')));
    await settle(tester);
    expect(find.byKey(const Key('tree-header')), findsOne);
    expect(find.byKey(const Key('shell-rail')), findsOne);
  });

  testWidgets('narrow: the app bar and the FAB stay, no tree footer', (
    tester,
  ) async {
    await pumpShell(tester, const Size(390, 844));

    expect(find.byType(AppBar), findsOne);
    expect(find.byKey(const Key('new-note-fab')), findsOne);
    expect(find.byKey(const Key('tree-footer')), findsNothing);
    expect(find.byKey(const Key('new-item-menu')), findsNothing);
    // No window title bar on the phone: the system chrome owns that.
    expect(find.byKey(const Key('title-bar')), findsNothing);
  });

  // #490: the caption buttons' hit areas outlived the bar. Narrowing past
  // the breakpoint disposes the title bar; the runner kept answering from
  // the last rectangles, so a click at the old right edge closed the
  // window from under the app bar.
  testWidgets('narrow: the caption buttons are withdrawn with the bar', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1200, 900));
    final wide = window.captionButtons.last;
    expect(wide.close.width, greaterThan(0));

    setSurfaceSize(tester, const Size(390, 844));
    await settle(tester);

    expect(find.byKey(const Key('title-bar')), findsNothing);
    final narrow = window.captionButtons.last;
    expect(narrow.minimize, Rect.zero);
    expect(narrow.maximize, Rect.zero);
    expect(narrow.close, Rect.zero);
  });

  // The box that stands for the palette, in the title bar before the menu: in
  // the row of the last pane's tabs, taking what that row can spare.
  group('the search box', () {
    final bar = find.byKey(const Key('title-bar'));
    final box = find.byKey(const Key('search-box'));

    Future<void> splitRight(WidgetTester tester) async {
      await controller.createNote(parentPath: '', name: 'alpha');
      await controller.createNote(parentPath: '', name: 'beta');
      await settle(tester);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      await tester.tapAt(
        tester.getCenter(noteRow('beta.md')),
        buttons: kSecondaryButton,
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-open-beside')));
      await settle(tester);
    }

    testWidgets('is in the bar, whole where the tabs keep their room', (
      tester,
    ) async {
      await pumpShell(tester, const Size(1600, 900));
      expect(find.descendant(of: bar, matching: box), findsOne);
      expect(tester.getSize(box).width, SearchBox.fullWidth - 8);
      expect(find.text(AppStrings.searchBoxLabel), findsOne);
      expect(find.text('Ctrl+O'), findsOne);
      // Before the window's buttons and the menu.
      final close = tester.getRect(find.byKey(const Key('window-close')));
      expect(tester.getRect(box).right, lessThan(close.left));
    }, variant: desktopDensity);

    testWidgets('shrinks to the magnifier before the tabs give room', (
      tester,
    ) async {
      await pumpShell(tester, const Size(1100, 900));
      expect(tester.getSize(box).width, SearchBox.compactWidth - 8);
      expect(find.text(AppStrings.searchBoxLabel), findsNothing);
      final tabs = tester.getRect(find.byKey(const Key('note-tab-bar')));
      expect(tabs.width, greaterThan(tester.getSize(box).width));
    }, variant: desktopDensity);

    for (final width in [1000.0, 1200.0, 1500.0, 1700.0, 2000.0]) {
      testWidgets('the tabs keep the larger part of a ${width.round()} px '
          'window', (tester) async {
        await pumpShell(tester, Size(width, 900));
        final tabs = tester.getRect(find.byKey(const Key('note-tab-bar')));
        expect(tabs.width, greaterThan(tester.getSize(box).width));
        expect(tester.takeException(), isNull);
      }, variant: desktopDensity);
    }

    testWidgets('splits with the right pane: the box is in its row and takes '
        'none the tabs there need', (tester) async {
      await pumpShell(tester, const Size(1600, 900));
      await splitRight(tester);
      expect(box, findsOne);
      expect(tester.takeException(), isNull);
      final right = tester.getRect(find.byKey(const Key('note-tab-bar')).last);
      expect(tester.getRect(box).left, greaterThanOrEqualTo(right.right));
    }, variant: desktopDensity);

    testWidgets('a narrow split gives it up rather than squeeze the tabs', (
      tester,
    ) async {
      await pumpShell(tester, const Size(960, 900));
      await splitRight(tester);
      expect(tester.takeException(), isNull);
    }, variant: desktopDensity);

    testWidgets('opens the palette, and Zen has none', (tester) async {
      await pumpShell(tester, const Size(1600, 900));
      await tester.tap(box);
      await settle(tester);
      expect(find.byKey(const Key('command-palette')), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);

      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await settle(tester);
      expect(find.byKey(const Key('zen-title-bar')), findsOne);
      expect(box, findsNothing);
    }, variant: desktopDensity);
  });
}
