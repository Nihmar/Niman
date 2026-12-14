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
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

String status(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('reader-find-status'))).data!;

String fieldText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const Key('reader-find-field')))
    .controller!
    .text;

final class _Search extends ChangeNotifier implements ReaderFindSource {
  final List<String> asked = [];

  @override
  int count = 0;
  @override
  int current = 0;
  @override
  bool truncated = false;
  @override
  bool searching = false;
  @override
  bool hasQuery = false;

  @override
  void find(String text) => asked.add(text);

  @override
  void next() {}

  @override
  void previous() {}
}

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
    String? findText,
  }) async {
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
              find: findText,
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
    // The bar's query rests in fake time, then the isolates answer.
    await tester.pump(epubFindDelay * 2);
    for (var i = 0; i < 250; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find.byKey(const Key('reader-find-status')).evaluate().isEmpty) break;
      if (status(tester) != '...' && status(tester).isNotEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the book opens at the place, the bar on the word, the first '
      'hit from the place the current one', (tester) async {
    await pump(
      tester,
      book(),
      anchor: 'chapter=OEBPS/two.xhtml&line=0',
      findText: 'lighthouse',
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
    await pump(tester, book(), findText: 'lighthouse');
    expect(fieldText(tester), 'lighthouse');
    expect(status(tester), '1 / 3');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a book opened with no word has no bar', (tester) async {
    await pump(tester, book(), anchor: 'chapter=OEBPS/two.xhtml&line=0');
    expect(find.byKey(const Key('reader-find-field')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the bar opened on a word does not raise the keyboard, and one '
      'opened by hand does', (tester) async {
    final search = _Search();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderFindBar(
            source: search,
            onClose: () {},
            initialText: 'spice',
          ),
        ),
      ),
    );
    expect(fieldText(tester), 'spice');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('reader-find-field')))
          .autofocus,
      isFalse,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderFindBar(key: UniqueKey(), source: search, onClose: () {}),
        ),
      ),
    );
    expect(fieldText(tester), isEmpty);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('reader-find-field')))
          .autofocus,
      isTrue,
    );
  });
}
