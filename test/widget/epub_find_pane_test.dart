// Finding words in a book on screen (#1498): the bar opens from the row (or
// the book's sheet on a phone, or Ctrl+F), searches the whole book, goes to
// the hit and lists them by chapter.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

String status(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('reader-find-status'))).data!;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_epub_find_'));
  tearDown(() {
    dir.deleteSync(recursive: true);
    EpubLooks.reset();
  });

  String book() => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    chapters: [
      (
        path: 'one.xhtml',
        body: '<h1>Chapter one</h1><p>The lighthouse stood alone.</p>',
      ),
      (
        path: 'two.xhtml',
        body:
            '<h1>Chapter two</h1>'
            '${List.filled(60, '<p>A long paragraph of the book.</p>').join()}'
            '<p>The keeper climbed the lighthouse stairs.</p>',
      ),
    ],
    nav:
        '<ol><li><a href="one.xhtml">One</a></li>'
        '<li><a href="two.xhtml">Two</a></li></ol>',
  ).path;

  Future<void> pump(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
            ),
          ),
        ),
      );
      final state = tester.state<EpubPaneState>(find.byType(EpubPane));
      for (var i = 0; i < 250 && state.document == null && !state.failed; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
  }

  /// Types [query] in the open bar and waits for the isolates' answer.
  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byKey(const Key('reader-find-field')), query);
    // The query rests in fake time, then the isolates answer in real time.
    await tester.pump(epubFindDelay * 2);
    for (var i = 0; i < 250; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.byKey(const Key('reader-find-status')).evaluate().isNotEmpty &&
          status(tester) != '...' &&
          status(tester).isNotEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  testWidgets('searches the whole book, not the chapter on screen', (
    tester,
  ) async {
    await pump(tester, book());
    expect(find.byKey(const Key('reader-find-field')), findsNothing);
    await tester.tap(find.byKey(const Key('epub-find-button')));
    await tester.pumpAndSettle();
    await search(tester, 'lighthouse');
    expect(status(tester), '1 / 2');
    expect(find.textContaining('The keeper climbed'), findsNothing);

    await tester.tap(find.byKey(const Key('reader-find-next')));
    await tester.pumpAndSettle();
    expect(status(tester), '2 / 2');
    // The second hit is deep in the second chapter: the view went there.
    expect(find.textContaining('The keeper climbed'), findsOneWidget);
    expect(find.textContaining('Chapter one'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lists the hits by chapter and a tap goes to one', (
    tester,
  ) async {
    await pump(tester, book());
    await tester.tap(find.byKey(const Key('epub-find-button')));
    await tester.pumpAndSettle();
    await search(tester, 'lighthouse');
    await tester.tap(find.byKey(const Key('reader-find-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('epub-find-results')), findsOneWidget);
    // Each chapter's title once, over its hits.
    final list = find.byKey(const Key('epub-find-results'));
    expect(
      find.descendant(of: list, matching: find.text('One')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: list, matching: find.text('Two')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('epub-find-hit-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('epub-find-results')), findsNothing);
    expect(status(tester), '2 / 2');
    expect(find.textContaining('The keeper climbed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('says when nothing is found, and closes with its marks', (
    tester,
  ) async {
    await pump(tester, book());
    await tester.tap(find.byKey(const Key('epub-find-button')));
    await tester.pumpAndSettle();
    await search(tester, 'zeppelin');
    expect(find.text('No matches'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reader-find-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reader-find-field')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens on Ctrl+F once the book is read', (tester) async {
    await pump(tester, book());
    await tester.tap(find.textContaining('lighthouse'));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reader-find-field')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
