// The notes' right column holds one thing at a time. A reader's panel beside
// its text takes the side panel's place, as an island of its own; the dock
// comes back, as it was left, when the panel goes; and asking for the dock
// puts the panel away. Over a PDF pdfium lays out, in the whole shell.
// XHTML is written in pieces, and a space between two would be a word of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/welcome.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/shelf/pdf_book_reader.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/attachment_bar.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../fakes/epub_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/pdf_builder.dart';
import '../fakes/shell_harness.dart';

void main() {
  late Directory dir;
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_reader_column_');
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    ReaderContents.forget();
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // pdfium may still hold the file a moment after its view has gone.
    }
  });

  final dock = find.byKey(const Key('right-dock'));
  final toggle = find.byKey(const Key('dock-toggle'));
  final panel = find.byKey(const Key('reader-contents'));
  final island = find.byKey(const Key('reader-island'));
  final contents = find.byKey(const Key('pdf-contents-button'));
  final pages = find.byKey(const Key('pdf-pages-button'));
  final text = find.byType(PdfViewer);

  /// Lets the isolate that lays the PDF out work, a frame at a time, until
  /// [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final waited = Stopwatch()..start();
    while (!done()) {
      if (waited.elapsed > const Duration(seconds: 60)) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Waits until the PDF on stage has its outline, and so its panel to show.
  Future<void> ready(WidgetTester tester) async {
    await until(
      tester,
      () =>
          contents.evaluate().isNotEmpty &&
          tester.widget<IconButton>(contents).onPressed != null,
    );
    await settle(tester);
  }

  /// The shell at [size] with a library open at `dir/lib`.
  Future<void> startShell(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          // With a folder to keep things in, a first run has its deck.
          welcomeStoreProvider.overrideWith(
            (ref) async => MemoryWelcomeStore()..deckSeen = true,
          ),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker, parent: dir.path, name: 'lib');
    Directory(controller.root!).createSync(recursive: true);
  }

  /// The shell at [size] with a PDF open; false where pdfium does not start.
  Future<bool> open(WidgetTester tester, Size size) async {
    Pdfrx.cacheDirectoryPath = dir.path;
    Object? none;
    await tester.runAsync(() async {
      try {
        await startPdfium();
        await PdfrxEntryFunctions.instance.compute((_) => 1, null);
      } on Object catch (error) {
        none = error;
      }
    });
    if (none != null) {
      markTestSkipped('pdfium does not start here: $none');
      return false;
    }
    await startShell(tester, size);
    final root = controller.root!;
    File(p.join(root, 'a.pdf')).writeAsBytesSync(
      testOutlinedPdf(
        pages: 12,
        outline: const [('Start', 1), ('Middle', 5), ('End', 10)],
      ),
    );
    await controller.seedFile('a.pdf');
    await settle(tester);
    await tester.tap(noteRow('a.pdf'));
    await settle(tester);
    await ready(tester);
    return true;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  /// Whether the dock's button reads as on.
  bool lit(WidgetTester tester) =>
      tester.widget<IconButton>(toggle).isSelected!;

  Rect rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

  Future<void> resize(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    await tester.pump();
  }

  Finder paneIsland() => find.byKey(const Key('panes-island'));

  Future<void> ctrlShiftB(WidgetTester tester) async {
    await sendWithModifiers(tester, LogicalKeyboardKey.keyB, [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.shiftLeft,
    ]);
    await settle(tester);
  }

  group('one right column', () {
    testWidgets("the panel stands in the dock's place, as an island of its "
        'own', (tester) async {
      if (!await open(tester, const Size(1600, 900))) return;
      expect(dock, findsOne);
      final docked = rect(tester, find.byKey(const Key('dock-island')));
      final texted = rect(tester, text);

      await tap(tester, contents);
      expect(dock, findsNothing);
      expect(panel, findsOne);
      expect(island, findsOne);
      final standing = rect(tester, island);
      expect(standing.width, ReaderContents.width);
      expect(standing.top, docked.top, reason: 'as high as the dock was');
      expect(standing.bottom, docked.bottom);
      expect(standing.right, docked.right, reason: "at the window's edge");
      expect(
        standing.left - rect(tester, paneIsland()).right,
        Island.gap,
        reason: 'the gap of the islands',
      );
      expect(
        rect(tester, text).width,
        greaterThan(ReaderContents.minTextWidth),
      );
      expect(
        rect(tester, text).width,
        lessThan(texted.width),
        reason: 'the text gave the room',
      );

      // The island has its corners, and the text island its own beside it.
      for (final key in ['reader-island', 'panes-island']) {
        final clip = tester.widget<ClipRRect>(
          find
              .descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(ClipRRect),
              )
              .first,
        );
        expect(clip.borderRadius, BorderRadius.circular(Island.radius));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the dock is back as it was left when the panel goes', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      final docked = rect(tester, find.byKey(const Key('dock-island')));
      await tap(tester, contents);
      expect(dock, findsNothing);
      expect(controller.workspace.dockOpen, isTrue, reason: 'remembered');

      await tap(tester, contents);
      expect(panel, findsNothing);
      expect(dock, findsOne);
      expect(rect(tester, find.byKey(const Key('dock-island'))), docked);

      await tap(tester, contents);
      await tap(tester, find.byKey(const Key('reader-contents-close')));
      expect(dock, findsOne);
    });

    testWidgets('another kind of file takes the pane, and the dock is back', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, contents);
      expect(dock, findsNothing);
      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      await tap(tester, noteRow('alpha.md'));
      expect(find.byKey(const Key('panes-island')), findsOne);
      expect(dock, findsOne);
      expect(island, findsNothing);

      await tap(tester, noteRow('a.pdf'));
      await ready(tester);
      expect(dock, findsNothing);
      expect(island, findsOne, reason: 'the PDF is on stage again');
    });

    testWidgets("the dock's button reads off while the panel is in its "
        'place, and brings the dock back', (tester) async {
      if (!await open(tester, const Size(1600, 900))) return;
      expect(lit(tester), isTrue);
      await tap(tester, contents);
      expect(lit(tester), isFalse);
      expect(controller.workspace.dockOpen, isTrue);

      await tap(tester, toggle);
      expect(panel, findsNothing);
      expect(dock, findsOne);
      expect(lit(tester), isTrue);
      expect(controller.workspace.dockOpen, isTrue);
    });

    testWidgets("Ctrl+Shift+B does the same, from the panel's filter too", (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, contents);
      await ctrlShiftB(tester);
      expect(panel, findsNothing);
      expect(dock, findsOne);

      await tap(tester, contents);
      expect(dock, findsNothing);
      await ctrlShiftB(tester);
      expect(dock, findsOne);
    });

    testWidgets('a dock that was shut opens when asked for over the panel', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, toggle);
      expect(dock, findsNothing);
      expect(controller.workspace.dockOpen, isFalse);
      await tap(tester, contents);
      expect(panel, findsOne);
      expect(lit(tester), isFalse);

      await tap(tester, toggle);
      expect(panel, findsNothing);
      expect(dock, findsOne);
      expect(controller.workspace.dockOpen, isTrue);
    });

    testWidgets('the panel is asked for last: it wins over an open dock', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, contents);
      await tap(tester, toggle);
      expect(dock, findsOne);
      await tap(tester, contents);
      expect(dock, findsNothing);
      expect(panel, findsOne);
    });

    testWidgets('the pages stand in the column as the contents do', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, pages);
      expect(find.byKey(const Key('reader-pages')), findsOne);
      expect(island, findsOne);
      expect(dock, findsNothing);
      await tap(tester, contents);
      expect(panel, findsOne);
      expect(island, findsOne);
      expect(dock, findsNothing);
    });

    testWidgets('a file moved while its tab is open keeps its panel in the '
        'column', (tester) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, contents);
      expect(island, findsOne);
      final root = controller.root!;
      await controller.createFolder(parentPath: '', name: 'Docs');
      Directory(p.join(root, 'Docs')).createSync();
      File(p.join(root, 'a.pdf')).copySync(p.join(root, 'Docs', 'a.pdf'));
      await settle(tester);

      // Through the tree's own menu, which tells the workspace.
      await tester.longPress(noteRow('a.pdf'));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('menu-move')));
      await tester.tap(find.byKey(const Key('menu-move')));
      await settle(tester);
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Docs')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('folder-picker-choose')));
      await settle(tester);
      expect(controller.workspace.activePath, 'Docs/a.pdf');

      await ready(tester);
      await settle(tester);
      expect(island, findsOne, reason: "the panel is still the column's");
      expect(panel, findsOne);
      expect(dock, findsNothing);
      expect(lit(tester), isFalse);
      expect(tester.widget<IconButton>(contents).isSelected, isTrue);
    });

    testWidgets('with the window split the dock stays and the panel stays in '
        'its pane', (tester) async {
      if (!await open(tester, const Size(2800, 900))) return;
      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      await tap(tester, noteRow('alpha.md'));
      await tap(tester, noteRow('a.pdf'));
      await sendWithModifiers(tester, LogicalKeyboardKey.backslash, [
        LogicalKeyboardKey.controlLeft,
      ]);
      await settle(tester);
      expect(find.byKey(const Key('pane-divider')), findsOne);
      await ready(tester);
      await tap(tester, contents);
      expect(dock, findsOne);
      expect(island, findsNothing);
      expect(panel, findsOne, reason: 'in its pane, with a divider');
    });
  });

  testWidgets("the PDF's row lays out in the least the text keeps", (
    tester,
  ) async {
    if (!await open(tester, const Size(1600, 900))) return;
    await tap(tester, contents);
    // The narrowest window the panel is beside the text in.
    var width = 1160.0;
    for (; width < 1600; width++) {
      await resize(tester, width);
      if (island.evaluate().isNotEmpty) break;
    }
    expect(rect(tester, text).width, ReaderContents.minTextWidth);
    final bar = find.byType(AttachmentBar);
    expect(tester.getSize(bar).width, ReaderContents.minTextWidth);
    expect(tester.takeException(), isNull);
    for (final button
        in find
            .descendant(of: bar, matching: find.byType(IconButton))
            .evaluate()) {
      final at = tester.getRect(find.byWidget(button.widget));
      expect(at.right, lessThanOrEqualTo(rect(tester, bar).right));
    }
  });

  group('a book', () {
    final bookContents = find.byKey(const Key('epub-contents-button'));

    /// Real time, as the book is read on an isolate; the editor's caret
    /// blinks for ever, so a few frames take the place of settling.
    Future<void> untilBook(WidgetTester tester, bool Function() done) async {
      final waited = Stopwatch()..start();
      while (!done()) {
        if (waited.elapsed > const Duration(seconds: 60)) fail('it never came');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// The shell with a small book open, once it is read.
    Future<void> openBook(WidgetTester tester) async {
      // Where the app keeps what it caches: a book is converted into it.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => p.join(dir.path, 'device'),
          );
      Directory(p.join(dir.path, 'device')).createSync(recursive: true);
      await startShell(tester, const Size(1600, 900));
      writeTestEpub(
        p.join(controller.root!, 'book.epub'),
        nav:
            '<ol><li><a href="one.xhtml">Chapter one</a></li>'
            '<li><a href="two.xhtml">Chapter two</a></li></ol>',
        chapters: [
          (
            path: 'one.xhtml',
            body: '<h1>Chapter one</h1><p>It begins here.</p>',
          ),
          (path: 'two.xhtml', body: '<h1>Chapter two</h1><p>Second.</p>'),
        ],
      );
      await controller.seedFile('book.epub');
      await settle(tester);
      await tester.tap(noteRow('book.epub'));
      await settle(tester);
      await untilBook(
        tester,
        () =>
            bookContents.evaluate().isNotEmpty &&
            tester.widget<IconButton>(bookContents).onPressed != null,
      );
    }

    testWidgets('the contents are an island and the dock goes; closed, the '
        'dock is back; the editor over it keeps one column', (tester) async {
      await openBook(tester);
      expect(dock, findsOne);
      await tester.tap(bookContents);
      await settle(tester);
      expect(island, findsOne);
      expect(panel, findsOne);
      expect(dock, findsNothing);

      await tester.tap(bookContents);
      await settle(tester);
      expect(island, findsNothing);
      expect(dock, findsOne);

      // Opened again, and the chapter editor over the book.
      await tester.tap(bookContents);
      await settle(tester);
      expect(dock, findsNothing);
      // The book is checked for editing on an isolate, before its sheet.
      final state = tester.state<EpubPaneState>(find.byType(EpubPane));
      await untilBook(
        tester,
        () => state.edit.command.reason != AppStrings.epubEditChecking,
      );
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-book-edit')));
      await untilBook(
        tester,
        () => find.byType(EpubEditor).evaluate().isNotEmpty,
      );
      expect(island, findsOne, reason: 'one column');
      expect(panel, findsOne);
      expect(dock, findsNothing);
      expect(find.byKey(const Key('right-dock')), findsNothing);

      // Its panel put away, the dock is back and no panel stays behind.
      await tester.tap(find.byKey(const Key('reader-contents-close')));
      await settle(tester);
      expect(island, findsNothing);
      expect(dock, findsOne);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('at any width', () {
    /// What is on screen: nothing here is read from a layout that depends on
    /// the answer.
    ({bool dock, bool island, double text, double panes}) look(
      WidgetTester tester,
    ) => (
      dock: dock.evaluate().isNotEmpty,
      island: island.evaluate().isNotEmpty,
      text: rect(tester, text).width,
      panes: rect(tester, paneIsland()).width,
    );

    /// The look after one frame, which it keeps for the frames that follow.
    Future<({bool dock, bool island, double text, double panes})> steady(
      WidgetTester tester,
    ) async {
      final first = look(tester);
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(look(tester), first, reason: 'frame ${frame + 2}');
      }
      return first;
    }

    /// Whether the window leaves the text its 480 beside the panel, from
    /// the window's width and where the panes start.
    bool fits(double width, double start) =>
        width - start - 2 * Island.gap >=
        ReaderContents.width + ReaderContents.minTextWidth;

    /// Every width from [from] to [to]: coarsely, and every pixel around
    /// each width where the panel starts to fit and around [also], up and
    /// then down. The same width is the same screen, whichever way it was
    /// reached.
    Future<void> sweep(
      WidgetTester tester, {
      required double from,
      required double to,
      Set<double> also = const {},
      bool shut = false,
    }) async {
      final crossings = {...also};
      bool? before;
      for (var width = from; width <= to; width += 20) {
        await resize(tester, width);
        final now = fits(width, rect(tester, paneIsland()).left);
        if (before != null && now != before) crossings.add(width);
        before = now;
      }
      expect(crossings, isNotEmpty, reason: 'the panel fits somewhere');
      final widths = <double>{
        for (final at in crossings)
          for (var w = at - 22; w <= at + 3; w++) w,
        for (var w = from; w <= to; w += 61) w,
      }.where((w) => w >= from && w <= to).toList()..sort();

      final seen =
          <double, ({bool dock, bool island, double text, double panes})>{};
      for (final order in [widths, widths.reversed.toList()]) {
        for (final width in order) {
          await resize(tester, width);
          final now = await steady(tester);
          final start = rect(tester, paneIsland()).left;
          expect(now.island, fits(width, start), reason: 'panel at $width');
          if (now.island) {
            expect(now.dock, isFalse, reason: 'one column at $width');
            expect(now.text, greaterThanOrEqualTo(480), reason: '$width');
          } else {
            expect(
              now.dock,
              !shut && width >= RightDock.minWindowWidth,
              reason: 'dock at $width',
            );
          }
          final earlier = seen[width];
          if (earlier != null) expect(now, earlier, reason: '$width');
          seen[width] = now;
        }
      }
    }

    testWidgets('the panel fits by the window alone: up and down, with the '
        'side panel open or shut, the tree beside the panes', (tester) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, contents);
      // Narrower, the PDF's own row has no room for its buttons, with the
      // tree and the dock at either side.
      await sweep(tester, from: 1160, to: 1700);
      await resize(tester, 1600);
      // The first press puts the panel away and shows the dock, the second
      // shuts it, and the panel is asked for again.
      await tap(tester, toggle);
      await tap(tester, toggle);
      expect(controller.workspace.dockOpen, isFalse);
      await tap(tester, contents);
      await sweep(tester, from: 1160, to: 1700, shut: true);
    });

    testWidgets('and with the tree away, across where the dock has room', (
      tester,
    ) async {
      if (!await open(tester, const Size(1600, 900))) return;
      await tap(tester, find.byKey(const Key('tabs-toggle-sidebar')));
      await tap(tester, contents);
      await sweep(
        tester,
        from: 820,
        to: 1300,
        also: {RightDock.minWindowWidth},
      );
    });
  });
}
