// A hit of the library search opens the book at its place with the reader's
// find bar open on the word found there (#1510): the first hit at or after
// the place is the current one, and a book opened another way has no bar.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

final Finder _pane = find.byType(EpubPane);
final Finder _status = find.byKey(const Key('reader-find-status'));

String status(WidgetTester tester) => tester.widget<Text>(_status).data!;

String fieldText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const Key('reader-find-field')))
    .controller!
    .text;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_open_book_'));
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
            '<p>The keeper climbed the lighthouse stairs.</p>'
            '${List.filled(40, '<p>A long paragraph of the book.</p>').join()}'
            '<p>At the top the lighthouse lamp burned.</p>',
      ),
    ],
    nav:
        '<ol><li><a href="one.xhtml">One</a></li>'
        '<li><a href="two.xhtml">Two</a></li></ol>',
  ).path;

  Future<void> pump(
    WidgetTester tester,
    String path, {
    String? anchor,
    List<String>? find,
  }) async {
    // Waits for the events; the ceiling is only for one that never comes.
    const most = Duration(minutes: 1);
    final waited = Stopwatch()..start();
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: path,
              anchor: anchor,
              find: find,
              cacheDir: () async => p.join(dir.path, 'cache'),
            ),
          ),
        ),
      );
      final state = tester.state<EpubPaneState>(_pane);
      while (state.document == null && !state.failed && waited.elapsed < most) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    // The bar's query rests in fake time, then the isolates answer.
    await tester.pump(epubFindDelay * 2);
    while (waited.elapsed < most) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (_status.evaluate().isEmpty) break;
      if (!status(tester).endsWith('...') && status(tester).isNotEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the book opens at the place, the bar on the word, the first '
      'hit from the place the current one', (tester) async {
    await pump(
      tester,
      book(),
      anchor: 'chapter=OEBPS/two.xhtml&line=0',
      find: ['lighthouse'],
    );
    expect(fieldText(tester), 'lighthouse');
    // Three hits, one in chapter one, two in chapter two: the view is at
    // chapter two, so the first of its hits is the current one, the second.
    expect(status(tester), '2 / 3');
    expect(find.textContaining('The keeper climbed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the same book from its start has the first hit current', (
    tester,
  ) async {
    await pump(tester, book(), find: ['lighthouse']);
    expect(fieldText(tester), 'lighthouse');
    expect(status(tester), '1 / 3');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book opened with no word has no bar', (tester) async {
    await pump(tester, book(), anchor: 'chapter=OEBPS/two.xhtml&line=0');
    expect(find.byKey(const Key('reader-find-field')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('another hit in the book open moves it, and the bar says its '
      'word; the same hit again moves it back', (tester) async {
    final path = book();
    const place = 'chapter=OEBPS/two.xhtml&line=0';
    final first = ['lighthouse'];
    await pump(tester, path, anchor: place, find: first);
    expect(status(tester), '2 / 3');

    // The bar closed by hand stays closed, the same hit handed again.
    await tester.tap(find.byKey(const Key('reader-find-close')));
    await pump(tester, path, anchor: place, find: first);
    expect(find.byKey(const Key('reader-find-field')), findsNothing);

    // Asked for again, it opens; then another word, at the same place.
    await pump(tester, path, anchor: place, find: ['lighthouse']);
    expect(fieldText(tester), 'lighthouse');
    expect(status(tester), '2 / 3');
    await tester.tap(find.byKey(const Key('reader-find-next')));
    await tester.pumpAndSettle();
    expect(status(tester), '3 / 3');
    await pump(tester, path, anchor: place, find: ['lighthouse']);
    expect(status(tester), '2 / 3', reason: 'back at the place of the hit');
    await pump(tester, path, anchor: place, find: ['keeper']);
    expect(fieldText(tester), 'keeper');
    expect(status(tester), '1 / 1');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book renamed while it is read does not open its bar again', (
    tester,
  ) async {
    final path = book();
    const place = 'chapter=OEBPS/two.xhtml&line=0';
    final words = ['lighthouse'];
    await pump(tester, path, anchor: place, find: words);
    await tester.tap(find.byKey(const Key('reader-find-close')));
    await tester.pumpAndSettle();
    final moved = p.join(dir.path, 'renamed.epub');
    File(path).renameSync(moved);
    await pump(tester, moved, anchor: place, find: words);
    expect(find.byKey(const Key('reader-find-field')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
