// A book's contents beside its text: marked where the book is read, followed
// as it scrolls, the line read kept as the panel comes and goes, and there
// in full screen too.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_contents_book.dart';
import '../fakes/epub_library.dart';
import '../fakes/epub_pane_closing.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  final engine = ReadAloudEngine.platform;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_contents_');
    ReadAloudEngine.platform = null;
    ReaderContents.forget();
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
    ReadAloudEngine.platform = engine;
  });

  final links = [
    for (var i = 1; i <= 20; i++) '<li><a href="c$i.xhtml">Chapter $i</a></li>',
  ];

  /// Twenty chapters of the same length, a twentieth of the book each.
  String twenty() => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    chapters: [
      for (var i = 1; i <= 20; i++)
        (
          path: 'c$i.xhtml',
          body:
              '<h1>Heading ${'$i'.padLeft(2, '0')}</h1>'
              '${List.filled(30, '<p>A paragraph of the book.</p>').join()}',
        ),
    ],
    nav: '<ol>${links.join()}</ol>',
  ).path;

  Future<EpubPaneState> pump(
    WidgetTester tester, {
    ValueNotifier<BookScreen?>? fullScreen,
    Size size = const Size(1200, 800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final path = twenty();
    late EpubPaneState state;
    // Real time: the book is read on an isolate, which fake time never lets
    // finish.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Scaffold(
            body: EpubPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
              fullScreen: fullScreen,
            ),
          ),
        ),
      );
      state = tester.state<EpubPaneState>(find.byType(EpubPane));
      for (var i = 0; i < 1500 && state.document == null; i++) {
        expect(state.failed, isFalse);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    return state;
  }

  Finder panel() => find.byKey(const Key('reader-contents'));
  Finder row(int index) => find.byKey(Key('reader-contents-$index'));
  Finder button() => find.byKey(const Key('epub-contents-button'));

  MarkdownReadViewState view(WidgetTester tester) =>
      tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView));

  bool marked(WidgetTester tester, int index) =>
      tester
          .widget<Material>(
            find.descendant(of: row(index), matching: find.byType(Material)),
          )
          .color !=
      Colors.transparent;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a pick goes to the chapter, and the panel marks it', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, button());
    expect(tester.widget<IconButton>(button()).isSelected, isTrue);
    expect(marked(tester, 0), isTrue);
    expect(
      find.descendant(of: row(10), matching: find.text('50%')),
      findsOneWidget,
    );

    await tap(tester, row(10));
    expect(find.text('Heading 11'), findsOneWidget);
    expect(panel(), findsOneWidget);
    expect(marked(tester, 10), isTrue);
    expect(marked(tester, 0), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every chapter picked is the one marked', (tester) async {
    await pump(tester, size: const Size(1200, 1000));
    await tap(tester, button());
    for (var i = 19; i >= 0; i--) {
      await tap(tester, row(i));
      expect(marked(tester, i), isTrue, reason: 'chapter ${i + 1}');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the panel follows the book as it scrolls', (tester) async {
    final state = await pump(tester, size: const Size(1200, 620));
    await tap(tester, button());
    expect(row(18), findsNothing);
    for (final at in [18, 3, 12]) {
      view(
        tester,
      ).showAnchor((line: state.document!.contents[at].line + 5, fraction: 0));
      await tester.pumpAndSettle();
      expect(marked(tester, at), isTrue);
      expect(tester.getRect(row(at)).bottom, lessThan(620));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the line read stays as the panel comes and goes', (
    tester,
  ) async {
    // Narrow enough that the panel takes from the text's own width.
    final state = await pump(tester, size: const Size(800, 600));
    view(tester)
        .showAnchor((line: state.document!.contents[7].line + 8, fraction: 0));
    await tester.pumpAndSettle();
    final before = view(tester).topAnchor!.line;
    final width = tester.getSize(find.byType(MarkdownReadView)).width;
    await tap(tester, button());
    expect(
      tester.getSize(find.byType(MarkdownReadView)).width,
      width - ReaderContents.width,
    );
    expect(view(tester).topAnchor!.line, before);
    await tap(tester, button());
    expect(view(tester).topAnchor!.line, before);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Esc in the panel gives the keys back to the book', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, button());
    final offset = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(MarkdownReadView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    expect(offset.pixels, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(offset.pixels, greaterThan(0));
    expect(panel(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("the panel is in the book's colours and the app's face", (
    tester,
  ) async {
    EpubLooks.apply(
      const EpubLook(brightness: AppBrightness.night, font: EpubFont.mono),
    );
    await pump(tester);
    await tap(tester, button());
    final theme = Theme.of(tester.element(row(0)));
    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyMedium?.fontFamily, isNot('monospace'));
    await tester.pumpWidget(const SizedBox());
  });

  group('in full screen', () {
    late ValueNotifier<BookScreen?> fullScreen;
    setUp(() => fullScreen = ValueNotifier(null));
    tearDown(() => fullScreen.dispose());

    testWidgets('it stays open, and Esc in it does not leave', (tester) async {
      await pump(tester, fullScreen: fullScreen);
      await tap(tester, button());
      await tap(tester, find.byKey(const Key('epub-full-screen-button')));
      expect(fullScreen.value, isNotNull);
      expect(panel(), findsOneWidget);

      await tap(tester, find.byKey(const Key('reader-contents-filter')));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(fullScreen.value, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(fullScreen.value, isNull, reason: 'in the book, it does');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a drag of the list does not put the row away', (tester) async {
      // The room the system keeps at the bottom, under the row.
      const inset = FakeViewPadding(bottom: 34);
      tester.view
        ..padding = inset
        ..viewPadding = inset;
      final state = await pump(
        tester,
        fullScreen: fullScreen,
        size: const Size(1200, 620),
      );
      await tap(tester, button());
      await tap(tester, find.byKey(const Key('epub-full-screen-button')));
      state.controls.tap();
      await tester.pumpAndSettle();
      expect(state.controls.shown, isTrue);
      await tester.drag(
        find.byKey(const Key('reader-contents-list')),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      expect(state.controls.shown, isTrue);

      // The last row is scrolled clear of the book's own, over the panel.
      await tester.drag(
        find.byKey(const Key('reader-contents-list')),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(row(19)).bottom,
        lessThanOrEqualTo(tester.getRect(button()).top),
      );
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('its editing (#1539)', () {
    late EpubTestLibrary lib;

    /// Turns both event loops until [done]: isolates and real files.
    Future<void> until(WidgetTester tester, bool Function() done) async {
      while (!done()) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
    }

    /// The book of the library made of [files], in a pane.
    Future<EpubPaneState> read(
      WidgetTester tester,
      BookFiles files, {
      bool saves = true,
      Size size = const Size(1200, 800),
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        lib = await EpubTestLibrary.make();
        writeBook(lib.bookPath, files);
        await lib.indexer.fullScan(lib.root.path);
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(visualDensity: VisualDensity.compact),
            home: Scaffold(
              body: EpubPane(
                path: lib.bookPath,
                cacheDir: () async => p.join(dir.path, 'cache'),
                positions: lib.positions,
                drafts: lib.drafts,
                saveSeams: saves ? () async => lib.seams : null,
              ),
            ),
          ),
        );
      });
      final state = tester.state<EpubPaneState>(find.byType(EpubPane));
      await until(
        tester,
        () =>
            state.document != null &&
            state.edit.command.reason != AppStrings.epubEditChecking,
      );
      return state;
    }

    Future<void> close(WidgetTester tester) async {
      await closeEpubPane(tester);
      await tester.runAsync(lib.dispose);
    }

    Finder key(String name) => find.byKey(Key(name));
    final edit = key('reader-contents-edit');
    const list =
        '<ol><li><a href="one.xhtml">One</a></li>\n'
        '<li><a href="two.xhtml">Two</a></li></ol>';

    testWidgets('goes into the book, read again where it was', (tester) async {
      final state = await read(tester, contentsBook(nav: navFile(list)));
      view(tester)
          .showAnchor((line: state.document!.contents[1].line, fraction: 0));
      await tester.pumpAndSettle();
      final place = state.edit.placeRead;
      await tap(tester, button());
      await tester.tap(edit);
      await until(tester, () => tester.any(key('contents-title-0')));
      await tester.tap(key('contents-title-0'));
      await tester.pump();
      await tester.enterText(key('contents-title-field'), 'Uno');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      final before = state.document;
      await tester.tap(key('contents-save'));
      await until(tester, () => !identical(state.document, before));
      expect(key('edit-contents-dialog'), findsNothing);
      expect(find.text(AppStrings.epubDetailsSavedTrash), findsOneWidget);
      expect(state.document!.contents.map((entry) => entry.title), [
        'Uno',
        'Two',
      ]);
      expect(state.document!.markdown, before!.markdown);
      expect(state.edit.placeRead, place);
      expect(
        find.descendant(of: row(0), matching: find.text('Uno')),
        findsOneWidget,
      );
      await close(tester);
    });

    testWidgets('gives contents to a book with none', (tester) async {
      final state = await read(
        tester,
        contentsBook(version: '2.0'),
        size: const Size(360, 640),
      );
      expect(state.document!.contents, isEmpty);
      // On a phone the sheet offers it, and the editor is a page.
      await tap(tester, button());
      expect(find.text(AppStrings.epubContentsNone), findsOneWidget);
      await tester.tap(key('reader-contents-give'));
      await until(
        tester,
        () =>
            tester.any(key('edit-contents-page')) &&
            tester.any(key('contents-find')),
      );
      await tester.tap(key('contents-find'));
      await until(tester, () => tester.any(key('contents-headings-page')));
      await tap(tester, key('contents-headings-add'));
      final before = state.document;
      await tester.tap(key('contents-save'));
      await until(tester, () => !identical(state.document, before));
      expect(state.document!.contents.map((entry) => entry.title), [
        'One',
        'The inn',
        'The road',
        'Two',
        'Three',
      ]);
      await close(tester);
    });

    testWidgets('is off, with why, where the book cannot be saved', (
      tester,
    ) async {
      await read(tester, contentsBook(nav: navFile(list)), saves: false);
      await tap(tester, button());
      expect(tester.widget<IconButton>(edit).onPressed, isNull);
      expect(
        tester.widget<IconButton>(edit).tooltip,
        AppStrings.epubEditNeedsLibrary,
      );
      await close(tester);
    });

    testWidgets('a signed book with no contents has none to show', (
      tester,
    ) async {
      await read(tester, {
        ...contentsBook(),
        'META-INF/signatures.xml': Uint8List.fromList([1, 2]),
      });
      expect(tester.widget<IconButton>(button()).onPressed, isNull);
      await close(tester);
    });

    testWidgets('waits for the text being edited', (tester) async {
      final state = await read(tester, contentsBook(nav: navFile(list)));
      await tap(tester, button());
      expect(tester.widget<IconButton>(edit).onPressed, isNotNull);
      unawaited(state.edit.begin());
      // Its caret blinks: a frame is always to come.
      while (!state.edit.editing) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump();
      expect(state.edit.rewriteBar, AppStrings.epubRewriteUnsaved);
      // The editor's own list of the contents has no such button.
      expect(edit, findsNothing);
      await close(tester);
    });
  });
}
