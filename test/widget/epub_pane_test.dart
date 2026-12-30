// An EPUB picked in the tree is read in the note pane (#280): drawn by the
// note's read view in the books' own look.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/ui/attachment_view.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_look_target.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/file_marks.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/selection_bar/selection_bar.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/kept_bookmarks.dart';
import '../fakes/text_tops.dart';

void main() {
  late Directory dir;
  final engine = ReadAloudEngine.platform;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_pane_');
    // These tests are of the reading, not of a platform's voice.
    ReadAloudEngine.platform = null;
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
    ReadAloudEngine.platform = engine;
  });

  Widget pane(
    String path, {
    EpubLookRequest? onEditLook,
    ReadingPositions? positions,
    OutsidePlace? outside,
    String? anchor,
    int reloadToken = 0,
    void Function(Annotation annotation)? onAnnotate,
    AnnotationMarkSource? marks,
    ValueNotifier<BookScreen?>? fullScreen,
    VoidCallback? onConvert,
  }) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('chrome')),
      body: EpubPane(
        path: path,
        cacheDir: () async => p.join(dir.path, 'cache'),
        onEditLook: onEditLook,
        positions: positions,
        outside: outside,
        anchor: anchor,
        reloadToken: reloadToken,
        onAnnotate: onAnnotate,
        onConvert: onConvert,
        marks: marks,
        fullScreen: fullScreen,
      ),
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    String path, {
    EpubLookRequest? onEditLook,
    ReadingPositions? positions,
    OutsidePlace? outside,
    String? anchor,
    void Function(Annotation annotation)? onAnnotate,
    AnnotationMarkSource? marks,
    ValueNotifier<BookScreen?>? fullScreen,
    VoidCallback? onConvert,
  }) async {
    // Real time: the book is read on an isolate, which fake time never
    // lets finish.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        pane(
          path,
          onEditLook: onEditLook,
          positions: positions,
          outside: outside,
          anchor: anchor,
          onAnnotate: onAnnotate,
          marks: marks,
          fullScreen: fullScreen,
          onConvert: onConvert,
        ),
      );
    });
    final state = tester.state<EpubPaneState>(find.byType(EpubPane));
    // Read, and checked whether it can be edited: a selection's menu says so
    // (#1535). The frames go on too, for a pane first built in fake time.
    while (!state.failed &&
        (state.document == null ||
            state.edit.command.reason == AppStrings.epubEditChecking)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// The file the reading positions are kept in.
  File kept() => File(p.join(dir.path, ReadingPositions.filePath));

  /// Lets a reading-position write the pane started reach the disk: it runs
  /// on an isolate once the widget is gone, and the folder must not be
  /// removed before it lands, or the removal fails on the file it just put
  /// there (#998).
  Future<void> writesLanded(WidgetTester tester) async {
    for (var i = 0; i < 50 && !kept().existsSync(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  String twoChapters() => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    chapters: [
      (path: 'one.xhtml', body: '<h1>Chapter one</h1><p>It begins.</p>'),
      (
        path: 'two.xhtml',
        body:
            '<h1>Chapter two</h1>'
            '${List.filled(80, '<p>A long paragraph of the book.</p>').join()}'
            '<p id="end">The end.</p>',
      ),
    ],
    nav:
        '<ol><li><a href="one.xhtml">One</a></li>'
        '<li><a href="two.xhtml#end">The end</a></li></ol>',
  ).path;

  testWidgets('the attachment view hands a book to the pane', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AttachmentView(path: p.join(dir.path, 'missing.epub')),
        ),
      ),
    );
    expect(find.byType(EpubPane), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book is read like a note, its title on the row below', (
    tester,
  ) async {
    await pump(tester, twoChapters());
    expect(find.byType(MarkdownReadView), findsOneWidget);
    expect(find.text('Chapter one'), findsOneWidget);
    expect(find.text('It begins.'), findsOneWidget);
    expect(find.text('A Test Book'), findsOneWidget);
    expect(find.text('novel.epub'), findsNothing, reason: 'not its file');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opening a book logs nothing of its path or its text (#1316)', (
    tester,
  ) async {
    AppLog.clear();
    final path = writeTestEpub(
      p.join(dir.path, 'secret-diary.epub'),
      chapters: [
        (path: 'a.xhtml', body: r'<p>Price $5 and $7, the formula x.</p>'),
      ],
    ).path;
    await pump(tester, path);
    expect(find.byType(MarkdownReadView), findsOneWidget);
    expect(AppLog.dump(), isNot(contains('secret-diary')));
    expect(AppLog.dump(), isNot(contains('formula')));
    await tester.pumpWidget(const SizedBox());
  });

  group('full screen (#621)', () {
    late ValueNotifier<BookScreen?> fullScreen;
    setUp(() => fullScreen = ValueNotifier<BookScreen?>(null));
    tearDown(() => fullScreen.dispose());

    Rect book(WidgetTester tester) =>
        tester.getRect(find.byType(MarkdownReadView));

    testWidgets('the book covers the window, the same book, and Esc leaves', (
      tester,
    ) async {
      await pump(tester, twoChapters(), fullScreen: fullScreen);
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(book(tester).top, greaterThan(0), reason: 'under the app bar');
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      final state = tester.state<EpubPaneState>(find.byType(EpubPane));
      expect(fullScreen.value?.owner, same(state), reason: 'the shell is told');
      expect(fullScreen.value?.immersive, isTrue);
      expect(state.fullScreen, isTrue);
      expect(book(tester).top, 0, reason: 'over the app bar');
      expect(
        tester.state<MarkdownReadViewState>(find.byType(MarkdownReadView)),
        same(view),
        reason: 'moved, not read again: it keeps its place',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(fullScreen.value, isNull);
      expect(book(tester).top, greaterThan(0));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('its sheets open over the book, not under it', (tester) async {
      await pump(tester, twoChapters(), fullScreen: fullScreen);
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      // The controls start hidden in full screen; the hairline brings them.
      await tester.tap(find.byKey(const Key('epub-progress')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('epub-contents-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('The end'));
      await tester.pumpAndSettle();
      expect(find.text('The end.'), findsOneWidget);
      expect(fullScreen.value, isNotNull, reason: 'still in full screen');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets("the shell's Back leaves, and a book closed takes it along", (
      tester,
    ) async {
      await pump(tester, twoChapters(), fullScreen: fullScreen);
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      fullScreen.value = null;
      await tester.pumpAndSettle();
      expect(book(tester).top, greaterThan(0));
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      expect(fullScreen.value, isNull);
    });

    testWidgets('without the shell, the button is there, disabled', (
      tester,
    ) async {
      await pump(tester, twoChapters());
      final button = tester.widget<IconButton>(
        find.byKey(const Key('epub-full-screen-button')),
      );
      expect(button.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the clock rides over the book in full screen when asked '
        '(#1414)', (tester) async {
      EpubLooks.apply(const EpubLook(showClock: true));
      await pump(tester, twoChapters(), fullScreen: fullScreen);
      expect(
        find.byKey(const Key('epub-status-line')),
        findsNothing,
        reason: 'the system status bar is still there',
      );
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('epub-status-line')), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byKey(const Key('epub-status-line'))).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(MarkdownReadView)).dy),
        reason: 'where the status bar was, over the book, not at its foot',
      );
      expect(find.byKey(const Key('epub-status-clock')), findsOneWidget);
      expect(
        find.byKey(const Key('epub-status-battery')),
        findsNothing,
        reason: 'the battery was not asked for',
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('neither is drawn when the look says no (#1414)', (
      tester,
    ) async {
      await pump(tester, twoChapters(), fullScreen: fullScreen);
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('epub-status-line')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('the convert entry waits for the book, then converts it', (
    tester,
  ) async {
    final path = twoChapters();
    var converted = 0;
    // Before the book is read, the entry is there and does nothing.
    await tester.pumpWidget(pane(path, onConvert: () => converted++));
    await tester.tap(find.byKey(const Key('epub-more-button')));
    // The book's spinner never settles: the sheet's own time is pumped.
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester
          .widget<ListTile>(find.byKey(const Key('epub-book-convert')))
          .enabled,
      isFalse,
    );
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(seconds: 1));
    await pump(tester, path, onConvert: () => converted++);
    await tester.tap(find.byKey(const Key('epub-more-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('epub-book-convert')));
    await tester.pumpAndSettle();
    expect(converted, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book with no contents keeps the button, disabled', (
    tester,
  ) async {
    final path = writeTestEpub(
      p.join(dir.path, 'plain.epub'),
      chapters: [(path: 'a.xhtml', body: '<p>Only words.</p>')],
    ).path;
    await pump(tester, path);
    expect(find.text('Only words.'), findsOneWidget);
    final button = tester.widget<IconButton>(
      find.byKey(const Key('epub-contents-button')),
    );
    expect(button.onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("the book wears the books' look, and follows it", (tester) async {
    EpubLooks.apply(
      const EpubLook(
        brightness: AppBrightness.night,
        font: EpubFont.mono,
        textScale: 1.5,
      ),
    );
    await pump(tester, twoChapters());
    BuildContext book() => tester.element(find.byType(MarkdownReadView));
    expect(Theme.of(book()).brightness, Brightness.dark);
    expect(Theme.of(book()).textTheme.bodyMedium?.fontFamily, 'monospace');
    expect(MediaQuery.textScalerOf(book()).scale(10), closeTo(15, 0.001));

    EpubLooks.apply(const EpubLook(brightness: AppBrightness.day));
    await tester.pump();
    expect(Theme.of(book()).brightness, Brightness.light);
    expect(Theme.of(book()).textTheme.bodyMedium?.fontFamily, 'Literata');
    expect(MediaQuery.textScalerOf(book()).scale(10), closeTo(10, 0.001));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('its Aa button opens the look', (tester) async {
    final opened = <Rect?>[];
    await pump(
      tester,
      twoChapters(),
      onEditLook: (anchor, book) => opened.add(anchor),
    );
    final button = find.byKey(const Key('epub-look-button'));
    await tester.tap(button);
    // Handed the button's place, for a pointer's menu to grow from (#780).
    expect(opened, [tester.getRect(button)]);
    await tester.pumpWidget(const SizedBox());
  });

  group('where the book was left (#281)', () {
    late ReadingPositions positions;
    setUp(() => positions = ReadingPositions(dir.path));

    /// Lets a write the pane started reach the disk, then reads it back.
    Future<BookLocation?> settled(WidgetTester tester) async {
      await writesLanded(tester);
      return await tester.runAsync<BookLocation?>(
        () => positions.read('novel.epub'),
      );
    }

    testWidgets('a book opens where it was left', (tester) async {
      final path = twoChapters();
      final two = readEpub(path, p.join(dir.path, 'probe')).chapters[1];
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          EpubLocation(chapter: two.file, line: 60),
        ),
      );
      await pump(tester, path, positions: positions);
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(view.topAnchor?.line, two.line + 60);
      expect(find.text('Chapter one'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    /// A novel of long paragraphs on a phone, open in its middle: nothing
    /// above the page has ever been laid out.
    Future<ScrollPosition> novel(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String paragraph(int chapter, int at) =>
          '<p>C${chapter}P$at. '
          '${List.filled(8 + at * 7 % 60, 'and so it went on').join(' ')}</p>';
      final path = writeTestEpub(
        p.join(dir.path, 'novel.epub'),
        chapters: [
          for (var chapter = 0; chapter < 6; chapter++)
            (
              path: 'c$chapter.xhtml',
              body:
                  '<h1>Chapter $chapter</h1>'
                  '${List.generate(40, (at) => paragraph(chapter, at)).join()}',
            ),
        ],
      ).path;
      final middle = readEpub(path, p.join(dir.path, 'probe')).chapters[3];
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          EpubLocation(chapter: middle.file, line: 20),
        ),
      );
      await pump(tester, path, positions: positions);
      return tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(MarkdownReadView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
    }

    /// Lets the reader rest in the novel, and closes it once the place it was
    /// left at is on disk: the write runs on an isolate, and must land
    /// before the folder goes.
    Future<void> leave(WidgetTester tester) async {
      final written = ReadingProgress.written.value;
      await tester.pump(const Duration(seconds: 2));
      while (ReadingProgress.written.value == written) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpWidget(const SizedBox());
    }

    final paragraphs = RegExp(r'C\dP\d+');

    testWidgets('dragged back from there, the text follows the finger', (
      tester,
    ) async {
      await novel(tester);
      for (var drag = 0; drag < 12; drag++) {
        final finger = await tester.startGesture(const Offset(200, 150));
        // Past the slop, where the page starts to follow.
        await finger.moveBy(const Offset(0, 20));
        await tester.pump();
        for (var move = 0; move < 12; move++) {
          final before = textTops(tester, paragraphs);
          await finger.moveBy(const Offset(0, 40));
          await tester.pump();
          final after = textTops(tester, paragraphs);
          expectMovedBy(before, after, 40, reason: 'drag $drag, move $move');
        }
        final left = textTops(tester, paragraphs);
        await finger.up();
        await tester.pumpAndSettle();
        expectMovedBy(left, textTops(tester, paragraphs), 0, reason: 'let go');
      }
      await leave(tester);
    });

    testWidgets('flung back from there, the text glides without a jump', (
      tester,
    ) async {
      final position = await novel(tester);
      for (var fling = 0; fling < 4; fling++) {
        await tester.flingFrom(
          const Offset(200, 150),
          const Offset(0, 200),
          2500,
        );
        // The frame that still owes the finger's last move.
        await tester.pump(const Duration(milliseconds: 16));
        // Each frame moves the text no further than the one before: a page
        // slowing down, with no step of its own.
        var last = double.infinity;
        while (position.isScrollingNotifier.value) {
          final before = textTops(tester, paragraphs);
          await tester.pump(const Duration(milliseconds: 16));
          final after = textTops(tester, paragraphs);
          final name = before.keys.firstWhere(after.containsKey);
          final by = after[name]! - before[name]!;
          expectMovedBy(before, after, by, reason: 'fling $fling');
          expect(by, greaterThanOrEqualTo(0));
          expect(by, lessThanOrEqualTo(last + 0.5));
          last = by;
        }
      }
      await leave(tester);
    });

    testWidgets('paged back from there, the place kept is the one on screen', (
      tester,
    ) async {
      await novel(tester);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .focus();
      await tester.pump();
      for (var page = 0; page < 5; page++) {
        // Further than the blocks laid out around the page: the ones it
        // lands among are measured by the frame that shows them.
        await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
        await tester.pumpAndSettle();
      }
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      final pane = tester.state<EpubPaneState>(find.byType(EpubPane));
      final top = view.topAnchor!;
      final shown = pane.document!.locationAt(top.line, top.fraction)!;
      await leave(tester);
      final written = await tester.runAsync<BookLocation?>(
        () => positions.read('novel.epub'),
      );
      expect(shown.isNear(written), isTrue, reason: '$written, not $shown');
      // With the chapter, as the progress line counts them.
      final at = pane.document!.progress().at(top.line, top.fraction);
      final entry = (await tester.runAsync(positions.entries))!.single;
      expect(entry.chapter, (at: at.chapter, of: at.chapters));
      expect(at.chapters, greaterThan(1));
    });

    testWidgets('a place in a chapter the book lost opens it at its start', (
      tester,
    ) async {
      final path = twoChapters();
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          const EpubLocation(chapter: 'OEBPS/gone.xhtml', line: 40),
        ),
      );
      await pump(tester, path, positions: positions);
      expect(find.text('Chapter one'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the place is written down once the reader rests', (
      tester,
    ) async {
      final path = twoChapters();
      await pump(tester, path, positions: positions);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump();
      expect(kept().existsSync(), isFalse);
      await tester.pump(const Duration(seconds: 2));
      final left = await settled(tester);
      final document = readEpub(path, p.join(dir.path, 'probe'));
      // The view lands on the paragraph's top, give or take a rounding
      // that reads as the very end of the blank line above it.
      expect(
        left is EpubLocation ? document.lineOfLocation(left) : left,
        inInclusiveRange(99, 100),
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a book opened and not moved writes nothing', (tester) async {
      final path = twoChapters();
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          const EpubLocation(chapter: 'OEBPS/two.xhtml', line: 30),
          at: DateTime.utc(2026),
        ),
      );
      await pump(tester, path, positions: positions);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      await settled(tester);
      expect(kept().readAsStringSync(), contains('2026-01-01T00:00:00.000Z'));
    });

    testWidgets('a pane closed before the rest writes the place anyway', (
      tester,
    ) async {
      await pump(tester, twoChapters(), positions: positions);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(await settled(tester), isA<EpubLocation>());
    });
  });

  group('a book read again from its start (#1524)', () {
    late ReadingPositions positions;
    setUp(() => positions = ReadingPositions(dir.path));

    Future<EpubLocation> leftInTwo(WidgetTester tester, String path) async {
      final two = readEpub(path, p.join(dir.path, 'probe')).chapters[1];
      final place = EpubLocation(chapter: two.file, line: 60);
      await tester.runAsync(
        () => positions.write('novel.epub', place, progress: 0.6),
      );
      return place;
    }

    testWidgets('goes to its start, and the place moved to is not written', (
      tester,
    ) async {
      final path = twoChapters();
      await leftInTwo(tester, path);
      await pump(tester, path, positions: positions);
      // Moved, and not at rest yet when the book is started over.
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump();
      await tester.runAsync(() => positions.startOver('novel.epub'));
      await tester.pumpAndSettle();
      expect(find.text('Chapter one'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      expect(await tester.runAsync(() => positions.read('novel.epub')), isNull);
    });

    testWidgets('out of sight, it is at its start when it is seen again', (
      tester,
    ) async {
      final path = twoChapters();
      await leftInTwo(tester, path);
      final hidden = ValueNotifier(false);
      addTearDown(hidden.dispose);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ValueListenableBuilder(
            valueListenable: hidden,
            child: pane(path, positions: positions),
            builder: (context, hide, child) => Offstage(
              offstage: hide,
              child: TickerMode(enabled: !hide, child: child!),
            ),
          ),
        );
        final state = tester.state<EpubPaneState>(find.byType(EpubPane));
        final until = DateTime.now().add(const Duration(seconds: 30));
        while (state.document == null) {
          if (DateTime.now().isAfter(until)) fail('the book never opened');
          await Future<void>.delayed(Duration.zero);
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('Chapter one'), findsNothing);
      hidden.value = true;
      await tester.pumpAndSettle();
      await tester.runAsync(() => positions.startOver('novel.epub'));
      await tester.pumpAndSettle();
      hidden.value = false;
      await tester.pumpAndSettle();
      expect(find.text('Chapter one'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets("another book's start moves nothing", (tester) async {
      final path = twoChapters();
      await leftInTwo(tester, path);
      await pump(tester, path, positions: positions);
      await tester.runAsync(() => positions.startOver('other.epub'));
      await tester.pumpAndSettle();
      expect(find.text('Chapter one'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('a book read in incognito', () {
    late ReadingPositions positions;
    late ReadingId id;
    setUp(() {
      positions = ReadingPositions(dir.path);
      id = (root: dir.path, key: 'novel.epub');
    });
    tearDown(() => IncognitoReading.shared.end(id));

    final strip = find.byKey(const Key('incognito-strip'));
    Finder key(String key) => find.byKey(Key(key));

    Future<void> tap(WidgetTester tester, String what) async {
      await tester.tap(key(what));
      await tester.pumpAndSettle();
    }

    MarkdownReadViewState view(WidgetTester tester) =>
        tester.state(find.byType(MarkdownReadView));

    /// Waits for what comes off the UI's isolate; the ceiling is only for one
    /// that never does.
    Future<void> until(WidgetTester tester, bool Function() done) async {
      final waited = Stopwatch()..start();
      while (!done()) {
        if (waited.elapsed > const Duration(minutes: 1)) fail('it never came');
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    /// Asks to turn it off, which asks where to go on from.
    Future<void> stop(WidgetTester tester) async {
      await tester.tap(key('incognito-stop'));
      await until(tester, () => key('incognito-ask').evaluate().isNotEmpty);
    }

    /// Opens it where it was left, turns the mode on and goes elsewhere.
    Future<int> stray(
      WidgetTester tester, {
      AnnotationMarkSource? marks,
      ValueNotifier<BookScreen?>? fullScreen,
    }) async {
      final path = twoChapters();
      final two = readEpub(path, p.join(dir.path, 'probe')).chapters[1];
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          EpubLocation(chapter: two.file, line: 60),
          at: DateTime.utc(2026),
          progress: 0.6,
        ),
      );
      await pump(
        tester,
        path,
        positions: positions,
        onAnnotate: (_) {},
        marks: marks,
        fullScreen: fullScreen,
      );
      expect(strip, findsNothing);
      await tap(tester, 'epub-more-button');
      await tap(tester, 'epub-book-incognito');
      expect(strip, findsOneWidget);
      expect(view(tester).topAnchor?.line, two.line + 60);
      view(tester).jumpToLine(0);
      await tester.pumpAndSettle();
      // Past the rest a place is written after.
      await tester.pump(const Duration(seconds: 2));
      return two.line + 60;
    }

    /// The file of the places, once every write asked for has landed.
    Future<String> written(WidgetTester tester) async {
      var landed = false;
      unawaited(
        positions.setLanguage('other.pdf', 'en').then((_) => landed = true),
      );
      await until(tester, () => landed);
      return kept().readAsStringSync();
    }

    testWidgets('keeps its place, and its bookmarks and highlights are saved', (
      tester,
    ) async {
      final marks = _FakeMarks();
      addTearDown(marks.dispose);
      await stray(tester, marks: marks);
      expect(find.text('Chapter one'), findsOneWidget);
      await tap(tester, 'bookmark-button');
      expect(marks.marks.single.isBookmark, isTrue);
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      await tap(tester, 'selection-colour-blue');
      expect(marks.highlighted.single.quote, 'It');
      await tester.pumpWidget(const SizedBox());
      final file = await written(tester);
      expect(file, contains('2026-01-01T00:00:00.000Z'));
      expect((await tester.runAsync(positions.entries))!.single.progress, 0.6);
    });

    testWidgets('turned off, it asks, and goes back where it was left', (
      tester,
    ) async {
      final left = await stray(tester);
      await stop(tester);
      await tap(tester, 'incognito-cancel');
      expect(strip, findsOneWidget);
      await stop(tester);
      await tester.tap(key('incognito-back'));
      await until(tester, () => view(tester).topAnchor?.line == left);
      expect(strip, findsNothing);
      expect(view(tester).topAnchor?.line, left);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      expect(await written(tester), contains('2026-01-01T00:00:00.000Z'));
    });

    testWidgets('turned off to go on from there, that is its place', (
      tester,
    ) async {
      await stray(tester);
      await stop(tester);
      await tap(tester, 'incognito-stay');
      expect(strip, findsNothing);
      expect(find.text('Chapter one'), findsOneWidget);
      expect(await written(tester), isNot(contains('2026-01-01')));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('in full screen the sign is in the corner', (tester) async {
      final screen = ValueNotifier<BookScreen?>(null);
      addTearDown(screen.dispose);
      await stray(tester, fullScreen: screen);
      expect(key('incognito-badge'), findsNothing);
      await tap(tester, 'epub-full-screen-button');
      expect(strip, findsNothing);
      expect(key('incognito-badge'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('a book opened from outside a library', () {
    late OutsideBooks books;
    late OutsidePlace place;
    setUp(() {
      books = OutsideBooks(() async => dir.path);
      place = OutsidePlace(books, 'id:novel');
    });

    File outsideFile() => File(p.join(dir.path, OutsideBooks.fileName));

    Future<BookLocation?> settled(WidgetTester tester) async {
      for (var i = 0; i < 50 && !outsideFile().existsSync(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      return await tester.runAsync<BookLocation?>(() => books.read('id:novel'));
    }

    testWidgets('opens where the device left it', (tester) async {
      final path = twoChapters();
      final two = readEpub(path, p.join(dir.path, 'probe')).chapters[1];
      await tester.runAsync(
        () =>
            books.write('id:novel', EpubLocation(chapter: two.file, line: 60)),
      );
      await pump(tester, path, outside: place);
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      expect(view.topAnchor?.line, two.line + 60);
      expect(find.text('Chapter one'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('writes where the reader rested to the device', (tester) async {
      final path = twoChapters();
      await pump(tester, path, outside: place);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump();
      expect(outsideFile().existsSync(), isFalse);
      await tester.pump(const Duration(seconds: 2));
      final left = await settled(tester);
      final document = readEpub(path, p.join(dir.path, 'probe'));
      expect(
        left is EpubLocation ? document.lineOfLocation(left) : left,
        inInclusiveRange(99, 100),
      );
      expect(
        kept().existsSync(),
        isFalse,
        reason: 'no library file is written',
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('in incognito writes nothing, and is over with its pane', (
      tester,
    ) async {
      await pump(tester, twoChapters(), outside: place);
      const ReadingId id = (root: null, key: 'id:novel');
      IncognitoReading.shared.start(id);
      await tester.pump();
      expect(find.byKey(const Key('incognito-strip')), findsOneWidget);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      expect(IncognitoReading.shared.isOn(id), isFalse);
      await tester.runAsync(
        () => books.write('id:other', const PdfLocation(page: 1)),
      );
      expect(await tester.runAsync(() => books.read('id:novel')), isNull);
    });

    testWidgets('writes the place of a pane closed before the rest', (
      tester,
    ) async {
      await pump(tester, twoChapters(), outside: place);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(await settled(tester), isA<EpubLocation>());
    });

    testWidgets('has no place to link to, annotate or mark', (tester) async {
      final annotated = <Annotation>[];
      await pump(
        tester,
        twoChapters(),
        outside: place,
        onAnnotate: annotated.add,
      );
      for (final key in const [
        Key('place-link-button'),
        Key('annotate-button'),
      ]) {
        expect(
          tester.widget<IconButton>(find.byKey(key)).onPressed,
          isNull,
          reason: '$key',
        );
      }
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the place a link names (#282)', () {
    late String path;
    late EpubChapter two;
    setUp(() {
      path = twoChapters();
      two = readEpub(path, p.join(dir.path, 'probe')).chapters[1];
    });

    String at(int line) =>
        EpubLocation(chapter: two.file, line: line).toFragment();

    int? top(WidgetTester tester) => tester
        .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
        .topAnchor
        ?.line;

    testWidgets('opens the book there, over where it was left', (tester) async {
      final positions = ReadingPositions(dir.path);
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          EpubLocation(chapter: two.file, line: 60),
        ),
      );
      await pump(tester, path, positions: positions, anchor: at(20));
      expect(top(tester), two.line + 20);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a chapter the book lacks opens it where it was left', (
      tester,
    ) async {
      final positions = ReadingPositions(dir.path);
      await tester.runAsync(
        () => positions.write(
          'novel.epub',
          EpubLocation(chapter: two.file, line: 60),
        ),
      );
      await pump(
        tester,
        path,
        positions: positions,
        anchor: 'chapter=gone.xhtml&line=3',
      );
      expect(top(tester), two.line + 60);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('its row copies a link to the place being read', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        anchor: at(20),
      );
      await tester.tap(find.byKey(const Key('place-link-button')));
      await tester.pump();
      // Labelled with the contents entry being read: this book's has
      // none for its second chapter.
      expect(copied, '[[novel.epub#${at(20)}|novel, One]]');
      expect(find.text(AppStrings.placeLinkCopied), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a book outside a library has no place to link to', (
      tester,
    ) async {
      await pump(tester, path);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('place-link-button')),
      );
      expect(button.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a new link moves the open book; the same one, handed '
        'again, does not', (tester) async {
      await pump(tester, path, anchor: at(20));
      expect(top(tester), two.line + 20);
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pumpAndSettle();
      final read = top(tester);
      // A tab coming back hands the same link again.
      await tester.pumpWidget(pane(path, anchor: at(20)));
      await tester.pumpAndSettle();
      expect(top(tester), read);
      // The same link followed again.
      await tester.pumpWidget(pane(path, anchor: at(20), reloadToken: 1));
      await tester.pumpAndSettle();
      expect(top(tester), two.line + 20);
      await tester.pumpWidget(pane(path, anchor: at(40), reloadToken: 1));
      await tester.pumpAndSettle();
      expect(top(tester), two.line + 40);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('annotating a paragraph (#284)', () {
    late String path;
    setUp(() => path = twoChapters());

    testWidgets('a word selected offers its annotation and link (#283)', (
      tester,
    ) async {
      final annotated = <Annotation>[];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: annotated.add,
      );
      // A long press selects the word under it: "It", at the text's start.
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      // The link to it, behind the bar's More: closed on nothing, the word
      // is selected still.
      await tester.tap(find.byKey(const Key('selection-bar-more')));
      await tester.pumpAndSettle();
      expect(find.text('“It”'), findsOneWidget);
      expect(find.text(AppStrings.copyPlaceLink), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.annotateAction));
      await tester.pumpAndSettle();
      final annotation = annotated.single;
      expect(annotation.path, 'novel.epub');
      expect(annotation.quote, 'It');
      expect(annotation.label, 'novel, One');
      final place = annotation.place as EpubLocation;
      expect(place.chapter, endsWith('one.xhtml'));
      expect(place.line, 2);
      expect(place.chars, (start: 0, end: 2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a right click on a heading selected with the line under it, '
        'dragged upwards, keeps both for Copy and Annotate', (tester) async {
      final annotated = <Annotation>[];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: annotated.add,
      );
      final line = tester.getTopLeft(find.text('It begins.'));
      final heading = tester.getTopLeft(find.text('Chapter one'));
      final mouse = await tester.startGesture(
        line + const Offset(40, 8),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(heading + const Offset(1, 8));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      final view = tester.state<MarkdownReadViewState>(
        find.byType(MarkdownReadView),
      );
      final selected = view.selection!.text;
      expect(selected, startsWith('Chapter one\nIt'));

      await tester.tapAt(
        heading + const Offset(20, 8),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(view.selection?.text, selected);
      expect(find.text('Copy'), findsOneWidget);
      await tester.tap(find.text(AppStrings.annotateAction));
      await tester.pumpAndSettle();
      expect(annotated.single.quote, selected);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Select all, from More, selects the text and brings the bar '
        'back', (tester) async {
      await pump(tester, path, positions: ReadingPositions(dir.path));
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('selection-bar-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('selection-more-selectAll')));
      await tester.pumpAndSettle();
      final bar = find.byKey(const Key('selection-bar'));
      expect(bar.hitTestable(), findsOneWidget);
      expect(
        (Offset.zero & tester.getSize(find.byType(MaterialApp)))
            .expandToInclude(tester.getRect(bar)),
        Offset.zero & tester.getSize(find.byType(MaterialApp)),
      );
      await tester.tap(find.byKey(const Key('selection-bar-more')));
      await tester.pumpAndSettle();
      final quote = tester.widget<Text>(
        find.byKey(const Key('selection-more-quote')),
      );
      expect(quote.data, allOf(contains('Chapter one'), contains('It begins')));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Select all takes the chapter, to its end: the bar, Copy and '
        'Annotate have the same words', (tester) async {
      final chapter = [
        'Chapter two',
        for (var i = 0; i < 80; i++) 'A long paragraph of the book.',
        'The end.',
      ].join('\n');
      final annotated = <Annotation>[];
      final copied = <String?>[];
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String?);
          }
          return null;
        });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: annotated.add,
      );
      Future<void> selectAll() async {
        await tester.longPressAt(
          tester.getTopLeft(find.text('Chapter two')) + const Offset(4, 8),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('selection-bar-more')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('selection-more-selectAll')));
        await tester.pumpAndSettle();
      }

      final bar = find.byKey(const Key('selection-bar'));
      await selectAll();
      await tester.tap(
        find.descendant(of: bar, matching: find.byIcon(Icons.copy_outlined)),
      );
      await tester.pumpAndSettle();
      expect(copied, [chapter]);

      await selectAll();
      await tester.tap(find.text(AppStrings.annotateAction));
      await tester.pumpAndSettle();
      expect(annotated.single.quote, chapter);
      final place = annotated.single.place as EpubLocation;
      expect(place.chapter, endsWith('two.xhtml'));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      "the end of More is the system's: sharing on both, looking up "
      'and the web on iOS',
      (tester) async {
        final asked = <(String, Object?)>[];
        const share = MethodChannel('niman/text_share');
        final messenger = tester.binding.defaultBinaryMessenger
          ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method.endsWith('.invoke')) {
              asked.add((call.method, call.arguments));
            }
            return null;
          })
          ..setMockMethodCallHandler(share, (call) async {
            final arguments = call.arguments as Map<Object?, Object?>;
            asked.add((call.method, arguments['text']));
            return null;
          });
        addTearDown(
          () => messenger
            ..setMockMethodCallHandler(SystemChannels.platform, null)
            ..setMockMethodCallHandler(share, null),
        );
        await pump(tester, path);
        final ios = defaultTargetPlatform == TargetPlatform.iOS;

        Future<void> choose(String command) async {
          await tester.longPressAt(
            tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('selection-bar-more')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(Key('selection-more-$command')));
          await tester.pumpAndSettle();
          expect(find.byType(SelectionBar), findsNothing);
        }

        await choose('share');
        expect(asked.single, (ios ? 'share' : 'Share.invoke', 'It'));
        if (ios) {
          asked.clear();
          await choose('systemLookUp');
          await choose('searchWeb');
          expect(asked, [('LookUp.invoke', 'It'), ('SearchWeb.invoke', 'It')]);
        }
        await tester.pumpWidget(const SizedBox());
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets("the row's button annotates the paragraph being read", (
      tester,
    ) async {
      final annotated = <Annotation>[];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: annotated.add,
      );
      tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .jumpToLine(100);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('annotate-button')));
      expect(annotated.single.quote, 'A long paragraph of the book.');
      await tester.pumpWidget(const SizedBox());
      // The place the pane wrote on its way out lands before the folder
      // goes (#998).
      await writesLanded(tester);
    });

    testWidgets("the row's button annotates the passage selected", (
      tester,
    ) async {
      final annotated = <Annotation>[];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: annotated.add,
      );
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('annotate-button')));
      await tester.pumpAndSettle();
      expect(annotated.single.quote, 'It');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a book outside a library offers neither', (tester) async {
      final annotated = <Annotation>[];
      await pump(tester, path, onAnnotate: annotated.add);
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      // Its text is still selectable, to copy.
      expect(find.text(AppStrings.annotateAction), findsNothing);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('annotate-button')),
      );
      expect(button.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('where the book was annotated (#285)', () {
    late String path;
    late EpubChapter one;
    late _FakeMarks marks;
    setUp(() {
      path = twoChapters();
      one = readEpub(path, p.join(dir.path, 'probe')).chapters.first;
      marks = _FakeMarks();
    });
    tearDown(() => marks.dispose());

    AnnotationMark on(int line, [String note = 'Novel - Annotation.md']) =>
        AnnotationMark(
          note: note,
          offset: 40,
          place: EpubLocation(chapter: one.file, line: line),
          title: 'novel, One',
        );

    // "It begins." is line 2 of the first chapter.
    Finder marked(int line) =>
        find.byKey(ValueKey('marked-block-${one.line + line}'));

    testWidgets('an annotated paragraph is marked, and opens its note', (
      tester,
    ) async {
      marks.marks = [on(2)];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      expect(marked(2), findsOneWidget);
      expect(marked(0), findsNothing);
      await tester.tap(find.text('It begins.'));
      await tester.pumpAndSettle();
      expect(marks.opened, [on(2)]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an annotated passage is marked, not its paragraph (#283)', (
      tester,
    ) async {
      marks.marks = [
        AnnotationMark(
          note: 'Novel - Annotation.md',
          offset: 40,
          place: EpubLocation(
            chapter: one.file,
            line: 2,
            chars: (start: 3, end: 9),
          ),
        ),
      ];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      final block = marked(2);
      expect(block, findsOneWidget);
      final highlight = tester.widget<RangeHighlight>(
        find.descendant(of: block, matching: find.byType(RangeHighlight)),
      );
      expect(highlight.ranges, [(start: 3, end: 9)]);
      expect(
        find.descendant(of: block, matching: find.byType(DecoratedBox)),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('two annotations of a paragraph ask which', (tester) async {
      marks.marks = [on(2), on(2, 'Other.md')];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      await tester.tap(find.text('It begins.'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('annotation-marks')), findsOneWidget);
      await tester.tap(find.byKey(const Key('annotation-mark-1')));
      await tester.pumpAndSettle();
      expect(marks.opened.single.note, 'Other.md');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a note changing marks the book again', (tester) async {
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      expect(marked(2), findsNothing);
      marks
        ..marks = [on(2)]
        ..changed();
      // The pane follows the marks from where it opened the book: in real
      // time.
      await tester.runAsync(
        () => Future<void>.delayed(
          FileMarks.settleDelay + const Duration(milliseconds: 100),
        ),
      );
      await tester.pump();
      expect(marked(2), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('highlights (#626)', () {
    late String path;
    late EpubChapter one;
    late _FakeMarks marks;
    setUp(() {
      path = twoChapters();
      one = readEpub(path, p.join(dir.path, 'probe')).chapters.first;
      marks = _FakeMarks();
    });
    tearDown(() => marks.dispose());

    AnnotationMark green() => AnnotationMark(
      note: 'Novel - Annotation.md',
      offset: 40,
      end: 90,
      place: EpubLocation(
        chapter: one.file,
        line: 2,
        chars: (start: 0, end: 2),
      ),
      highlight: HighlightColour.green,
      quote: 'It',
      label: 'novel, One',
    );

    Finder marked(int line) =>
        find.byKey(ValueKey('marked-block-${one.line + line}'));

    Future<void> tapHighlight(WidgetTester tester) async {
      await tester.tap(find.text('It begins.'));
      await tester.pumpAndSettle();
    }

    testWidgets('a word selected is highlighted in the colour tapped in the '
        'bar, which is the last chosen then', (tester) async {
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        onAnnotate: (_) {},
        marks: marks,
      );
      await tester.longPressAt(
        tester.getTopLeft(find.text('It begins.')) + const Offset(4, 8),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.lookUpAction), findsOneWidget);
      await tester.tap(find.byKey(const Key('selection-colour-blue')));
      await tester.pumpAndSettle();
      expect(marks.last, HighlightColour.blue);
      expect(find.byType(SelectionBar), findsNothing);
      final passage = marks.highlighted.single;
      expect(passage.quote, 'It');
      expect((passage.place as EpubLocation).chars, (start: 0, end: 2));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a highlight is drawn in its colour, with no underline', (
      tester,
    ) async {
      marks.marks = [green()];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      final tint = tester.widget<RangeHighlight>(
        find.descendant(of: marked(2), matching: find.byType(RangeHighlight)),
      );
      expect(tint.ranges, [(start: 0, end: 2)]);
      expect(tint.color.toARGB32() & 0xFFFFFF, HighlightColour.green.rgb);
      expect(tint.underline, isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a tap opens its menu: a colour, Remove', (tester) async {
      marks.marks = [green()];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      await tapHighlight(tester);
      expect(find.byKey(const Key('highlight-menu')), findsOneWidget);
      // The current colour is the one on.
      final current = tester.widget<IconButton>(
        find.byKey(const Key('highlight-colour-green')),
      );
      expect(current.isSelected, isTrue);
      await tester.tap(find.byKey(const Key('highlight-colour-pink')));
      await tester.pumpAndSettle();
      expect(marks.recoloured.single.$2, HighlightColour.pink);
      expect(marks.opened, isEmpty);

      await tapHighlight(tester);
      await tester.tap(find.byKey(const Key('highlight-remove')));
      await tester.pumpAndSettle();
      expect(marks.removed, [green()]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a highlight recoloured wears its colour at once', (
      tester,
    ) async {
      marks
        ..marks = [green()]
        ..writes = true;
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      await tapHighlight(tester);
      await tester.tap(find.byKey(const Key('highlight-colour-pink')));
      // No change reported, no settle waited for: the pane asks again
      // because it made the change.
      await tester.pumpAndSettle();
      final tint = tester.widget<RangeHighlight>(
        find.descendant(of: marked(2), matching: find.byType(RangeHighlight)),
      );
      expect(tint.color.toARGB32() & 0xFFFFFF, HighlightColour.pink.rgb);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Annotate asks for the comment and annotates it', (
      tester,
    ) async {
      marks.marks = [green()];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      await tapHighlight(tester);
      await tester.tap(find.byKey(const Key('highlight-annotate')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('annotation-comment')),
        'A strong start.',
      );
      await tester.tap(find.byKey(const Key('annotation-save')));
      await tester.pumpAndSettle();
      expect(marks.annotated.single, (green(), 'A strong start.'));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a highlight and an annotation of a paragraph ask which', (
      tester,
    ) async {
      final annotation = AnnotationMark(
        note: 'Novel - Annotation.md',
        offset: 10,
        place: EpubLocation(chapter: one.file, line: 2),
        title: 'novel, One',
      );
      marks.marks = [green(), annotation];
      await pump(
        tester,
        path,
        positions: ReadingPositions(dir.path),
        marks: marks,
      );
      await tapHighlight(tester);
      expect(find.byKey(const Key('annotation-marks')), findsOneWidget);
      expect(find.text(AppStrings.highlightMark), findsOneWidget);
      await tester.tap(find.byKey(const Key('annotation-mark-0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('highlight-menu')), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tapHighlight(tester);
      await tester.tap(find.byKey(const Key('annotation-mark-1')));
      await tester.pumpAndSettle();
      expect(marks.opened, [annotation]);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('bookmarks (#1573)', () {
    late String path;
    late EpubChapter one;
    late EpubChapter two;
    late _FakeMarks marks;
    setUp(() {
      path = twoChapters();
      final chapters = readEpub(path, p.join(dir.path, 'probe')).chapters;
      one = chapters.first;
      two = chapters.last;
      marks = _FakeMarks();
    });
    tearDown(() => marks.dispose());

    Finder button() => find.byKey(const Key('bookmark-button'));
    Finder ribbon() => find.byKey(const Key('bookmark-ribbon'));
    Finder removed() => find.byKey(const Key('bookmark-removed'));
    bool filled(WidgetTester tester) =>
        tester.widget<IconButton>(button()).isSelected!;

    AnnotationMark at(EpubChapter chapter, int line, [String? name]) =>
        AnnotationMark(
          note: 'Annotations/note.md',
          offset: line,
          end: line + 1,
          place: EpubLocation(
            chapter: chapter.file,
            line: line,
            chars: (start: 0, end: 4),
          ),
          bookmark: true,
          label: name,
          quote: 'some words of it',
        );

    Future<void> open(
      WidgetTester tester, {
      ValueNotifier<BookScreen?>? fullScreen,
    }) => pump(
      tester,
      path,
      positions: ReadingPositions(dir.path),
      marks: marks,
      fullScreen: fullScreen,
    );

    testWidgets('the button keeps the paragraph read, takes it away, and Undo '
        'puts it back', (tester) async {
      await open(tester);
      expect(filled(tester), isFalse);
      expect(ribbon(), findsNothing);

      await tester.tap(button());
      await tester.pumpAndSettle();
      final put = marks.marks.single;
      expect(put.isBookmark, isTrue);
      expect(put.label, 'One');
      expect(put.quote, 'Chapter one');
      expect(
        put.place,
        EpubLocation(chapter: one.file, line: 0, chars: (start: 0, end: 11)),
      );
      expect(filled(tester), isTrue);
      expect(
        tester.widget<IconButton>(button()).tooltip,
        AppStrings.bookmarkRemove,
      );
      expect(ribbon(), findsOneWidget);
      final beside = tester.getRect(ribbon());
      final words = tester.getRect(find.text('Chapter one'));
      expect(beside.overlaps(words), isFalse, reason: 'beside the text');
      expect(beside.top, inInclusiveRange(words.top - 4, words.bottom));

      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(marks.marks, isEmpty);
      expect(filled(tester), isFalse);
      expect(ribbon(), findsNothing);
      expect(removed(), findsOneWidget);

      await tester.tap(find.text(AppStrings.actionUndo));
      await tester.pumpAndSettle();
      expect(marks.marks, [put]);
      expect(filled(tester), isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('what says one was taken away goes by itself', (tester) async {
      marks.marks = [at(one, 0)];
      await open(tester);
      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(removed(), findsOneWidget);
      await tester.pump(tester.widget<SnackBar>(removed()).duration);
      await tester.pumpAndSettle();
      expect(removed(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the button is filled while a bookmark is on screen', (
      tester,
    ) async {
      marks.marks = [at(two, 160)];
      await open(tester);
      expect(filled(tester), isFalse);
      await tester.fling(
        find.byType(MarkdownReadView),
        const Offset(0, -20000),
        20000,
      );
      await tester.pumpAndSettle();
      expect(find.text('The end.'), findsOneWidget);
      expect(filled(tester), isTrue);
      await tester.fling(
        find.byType(MarkdownReadView),
        const Offset(0, 20000),
        20000,
      );
      await tester.pumpAndSettle();
      expect(filled(tester), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Ctrl+Shift+D is the button', (tester) async {
      await open(tester);
      Future<void> press() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      await tester.tapAt(tester.getCenter(find.byType(MarkdownReadView)));
      await tester.pumpAndSettle();
      await press();
      expect(marks.marks.single.isBookmark, isTrue);
      await press();
      expect(marks.marks, isEmpty);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('the key does nothing while the text is edited', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('epub-book-edit')));
      // Real time: the chapter is read on an isolate.
      while (!tester.any(find.byType(EpubEditor)) ||
          tester.state<EpubEditorState>(find.byType(EpubEditor)).editing ==
              null) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(marks.marks, isEmpty);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('Annotations switched on and off is followed', (tester) async {
      marks.marks = [at(one, 0)];
      final positions = ReadingPositions(dir.path);
      await pump(tester, path, positions: positions);
      expect(button(), findsNothing);
      await tester.pumpWidget(pane(path, positions: positions, marks: marks));
      await tester.pumpAndSettle();
      expect(filled(tester), isTrue);
      expect(ribbon(), findsOneWidget);
      await tester.pumpWidget(pane(path, positions: positions));
      await tester.pumpAndSettle();
      expect(button(), findsNothing);
      expect(ribbon(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets("a phone's row has the button", (tester) async {
      tester.view
        ..physicalSize = const Size(380, 780)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester);
      expect(button(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(filled(tester), isTrue);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('has a tick on the wide track, and a tap near one goes there '
        '(#1575)', (tester) async {
      EpubLooks.apply(const EpubLook(progress: EpubProgressView.book));
      addTearDown(EpubLooks.reset);
      marks.marks = [at(two, 160, 'Far'), at(one, 0, 'Near')];
      await open(tester);
      final track = tester.getRect(
        find.byKey(const Key('epub-progress-scrubber')),
      );
      Rect tick(int index) =>
          tester.getRect(find.byKey(Key('bookmark-tick-$index')));
      expect(tick(0).left, closeTo(track.left, 1), reason: "the book's order");
      expect(tick(1).center.dx, greaterThan(track.center.dx));

      int top() => tester
          .state<MarkdownReadViewState>(find.byType(MarkdownReadView))
          .topAnchor!
          .line;
      expect(top(), 0);
      await tester.tapAt(tick(1).center - const Offset(7, 0));
      await tester.pumpAndSettle();
      final there = top();
      expect(there, greaterThan(100));

      // Away from the ticks a tap is the line's own, and goes to no place.
      await tester.tapAt(track.center - Offset(track.width / 4, 0));
      await tester.pumpAndSettle();
      expect(top(), there);
      // The chapter's track has the ticks of the chapter.
      EpubLooks.apply(const EpubLook());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bookmark-tick-1')), findsOneWidget);
      expect(find.byKey(const Key('bookmark-tick-0')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a bookmarked paragraph is not a mark to open', (tester) async {
      marks.marks = [at(one, 2)];
      await open(tester);
      expect(
        find.byKey(ValueKey('marked-block-${one.line + 2}')),
        findsNothing,
      );
      await tester.tap(find.text('It begins.'));
      await tester.pumpAndSettle();
      expect(marks.opened, isEmpty);
      expect(find.byKey(const Key('highlight-menu')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a book from outside a library says why it has none', (
      tester,
    ) async {
      await pump(tester, path);
      final off = tester.widget<IconButton>(button());
      expect(off.onPressed, isNull);
      expect(off.tooltip, AppStrings.bookmarkNeedsLibrary);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a library that does not annotate has no button', (
      tester,
    ) async {
      await pump(tester, path, positions: ReadingPositions(dir.path));
      expect(button(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a note that cannot be written says so', (tester) async {
      marks.refuses = true;
      await open(tester);
      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.bookmarkFailed), findsOneWidget);
      expect(filled(tester), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('in full screen Undo is over the book', (tester) async {
      final fullScreen = ValueNotifier<BookScreen?>(null);
      addTearDown(fullScreen.dispose);
      marks.marks = [at(one, 0)];
      await open(tester, fullScreen: fullScreen);
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('epub-progress')));
      await tester.pumpAndSettle();
      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(marks.marks, isEmpty);
      // Hit where it is drawn: not behind the book.
      await tester.tap(find.text(AppStrings.actionUndo).hitTestable());
      await tester.pumpAndSettle();
      expect(marks.marks, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });

    group('in the panel', () {
      setUp(ReaderContents.forget);
      tearDown(ReaderContents.forget);

      Finder row(int index) => find.byKey(Key('reader-bookmark-$index'));
      Finder menu(String act) => find.byKey(Key('reader-bookmark-$act'));

      Future<void> list(WidgetTester tester) async {
        await tester.tap(find.byKey(const Key('epub-contents-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('reader-panel-bookmarks')));
        await tester.pumpAndSettle();
      }

      Future<void> act(WidgetTester tester, int index, String act) async {
        await tester.tap(find.byKey(Key('reader-bookmark-more-$index')));
        await tester.pumpAndSettle();
        await tester.tap(menu(act));
        await tester.pumpAndSettle();
      }

      testWidgets('they are listed, and a pick goes there', (tester) async {
        marks.marks = [at(two, 160, 'The last word'), at(one, 0)];
        await open(tester);
        await list(tester);
        expect(
          find.descendant(of: row(0), matching: find.text('One')),
          findsOneWidget,
          reason: 'without a name, its chapter',
        );
        expect(
          find.descendant(of: row(1), matching: find.text('The last word')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row(1),
            matching: find.text('“some words of it…”'),
          ),
          findsOneWidget,
        );
        await tester.tap(row(1));
        await tester.pumpAndSettle();
        expect(find.text('The end.'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('the menu renames one and takes one away', (tester) async {
        marks.marks = [at(one, 0, 'Start'), at(one, 2, 'Then')];
        await open(tester);
        await list(tester);
        await act(tester, 1, 'rename');
        await tester.enterText(find.byType(TextField).last, 'Another');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(marks.marks.last.label, 'Another');
        expect(
          find.descendant(of: row(1), matching: find.text('Another')),
          findsOneWidget,
        );

        await act(tester, 0, 'remove');
        expect(marks.marks.single.label, 'Another');
        expect(row(1), findsNothing);
        await tester.tap(find.text(AppStrings.actionUndo));
        await tester.pumpAndSettle();
        expect(row(1), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('the menu copies a link to the place', (tester) async {
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        marks.marks = [at(one, 2, 'Start')];
        await open(tester);
        await list(tester);
        await act(tester, 0, 'copyLink');
        expect(copied, contains('novel.epub#'));
        expect(copied, contains('novel, Start'));
        expect(copied, isNot(contains('bookmark')), reason: 'a plain link');
        await tester.pumpWidget(const SizedBox());
      });
    });
  });

  testWidgets('a file that is not a book says so', (tester) async {
    final file = File(p.join(dir.path, 'broken.epub'))
      ..writeAsStringSync('not a zip');
    await pump(tester, file.path);
    expect(find.byKey(const Key('attachment-unreadable')), findsOneWidget);
    expect(find.byType(MarkdownReadView), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book that yields no chapter text says so (#377)', (
    tester,
  ) async {
    // The spine names files the archive does not hold: nothing is left
    // to read, so the pane reports the book unreadable rather than
    // drawing a blank page.
    final path = writeTestEpub(
      p.join(dir.path, 'hollow.epub'),
      chapters: [(path: 'a.xhtml', body: '<p>a</p>')],
      omit: {'a.xhtml'},
    ).path;
    await pump(tester, path);
    expect(find.byKey(const Key('attachment-unreadable')), findsOneWidget);
    expect(find.byType(MarkdownReadView), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}

/// Marks set by the test, a change fired by it, the marks opened recorded.
final class _FakeMarks with KeptBookmarks implements AnnotationMarkSource {
  @override
  List<AnnotationMark> marks = const [];
  final List<AnnotationMark> opened = [];
  final StreamController<Object?> _changes = StreamController.broadcast();

  void changed() => _changes.add(null);

  void dispose() => unawaited(_changes.close());

  @override
  Future<List<AnnotationMark>> marksOf(String path) async => marks;

  @override
  Stream<Object?> get changes => _changes.stream;

  @override
  void open(AnnotationMark mark) => opened.add(mark);

  final List<Annotation> highlighted = [];
  final List<(AnnotationMark, HighlightColour)> recoloured = [];
  final List<AnnotationMark> removed = [];
  final List<(AnnotationMark, String)> annotated = [];

  @override
  Future<HighlightColour> get colour async => last;

  @override
  Future<void> highlight(
    Annotation annotation, {
    HighlightColour? colour,
  }) async {
    highlighted.add(annotation);
    if (colour != null) last = colour;
  }

  /// The colour last chosen.
  HighlightColour last = HighlightColour.green;

  /// Whether a recolour also changes [marks], as the notes on disk would.
  bool writes = false;

  @override
  Future<void> recolour(AnnotationMark mark, HighlightColour colour) async {
    recoloured.add((mark, colour));
    if (!writes) return;
    marks = [
      for (final m in marks)
        if (m == mark)
          AnnotationMark(
            note: m.note,
            offset: m.offset,
            end: m.end,
            place: m.place,
            highlight: colour,
            quote: m.quote,
            label: m.label,
          )
        else
          m,
    ];
  }

  @override
  Future<void> removeHighlight(AnnotationMark mark) async => removed.add(mark);

  @override
  Future<void> annotateHighlight(AnnotationMark mark, String comment) async =>
      annotated.add((mark, comment));

  final List<(String, String)> kept = [];

  @override
  Future<String> keepGathered(String path, String section) async {
    kept.add((path, section));
    return 'Annotations/note.md';
  }
}
