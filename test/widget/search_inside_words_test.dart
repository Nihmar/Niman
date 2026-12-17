// A word search that finds no whole word is run again inside words by
// itself, from the index alone, and says so (#1504, an owner decision): with
// a Stop while it looks, an offer to read the notes when the index cannot
// answer, and any keystroke ends it.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';

SearchHit _hit(String path) => SearchHit(
  noteId: 0,
  path: path,
  title: path,
  snippet: 'a <mark>ell</mark> in it',
);

const ContainsProgress _looking = ContainsProgress(
  hits: [],
  scanned: 0,
  total: 0,
  looking: true,
);

const ContainsProgress _unanswered = ContainsProgress(
  hits: [],
  scanned: 0,
  total: 0,
  done: true,
  needsScan: true,
);

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;
  late StreamController<ContainsProgress> inside;

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SearchScreen(
          controller: session,
          onOpenNote: (_) {},
          source: source,
        ),
      ),
    ),
  );

  Future<void> step(WidgetTester tester, ContainsProgress progress) async {
    inside.add(progress);
    await tester.pump();
    await tester.pump();
  }

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource();
    inside = source.insideWordsEvents = StreamController<ContainsProgress>();
    addTearDown(() => unawaited(inside.close()));
  });

  testWidgets('no whole word: the words are looked for inside words, and the '
      'line says so', (tester) async {
    await open(tester);
    await type(tester, 'ell');
    // The word search came back empty; the retry asked for the same words.
    expect(source.queries.last, 'ell');
    expect(find.text('No matches'), findsNothing);
    expect(find.byKey(const Key('search-inside-words')), findsOne);
    expect(find.text(AppStrings.searchInsideWords), findsOne);
    expect(find.text(AppStrings.searchLookingInIndex), findsOne);
    expect(find.byKey(const Key('search-stop')), findsOne);

    await step(
      tester,
      ContainsProgress(hits: [_hit('a.md')], scanned: 1, total: 1, done: true),
    );
    expect(find.byKey(const Key('search-hit-a.md')), findsOne);
    expect(find.byKey(const Key('search-inside-words')), findsOne);
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(source.containsStreams, 0, reason: 'no note was read');
  });

  testWidgets('nothing inside words either: no line, only the verdict', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'ell');
    await step(
      tester,
      const ContainsProgress(hits: [], scanned: 0, total: 0, done: true),
    );
    expect(find.text('No matches'), findsOne);
    expect(find.byKey(const Key('search-inside-words')), findsNothing);
  });

  testWidgets('when the index cannot answer no note is read: the notes are '
      'offered, and a tap reads them', (tester) async {
    await open(tester);
    await type(tester, 'ell');
    await step(tester, _unanswered);
    expect(source.containsStreams, 0, reason: 'nothing read by itself');
    expect(find.text(AppStrings.searchNoWholeWords), findsOne);
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(find.byKey(const Key('search-stop')), findsNothing);

    await tester.tap(find.byKey(const Key('search-inside-words-scan')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    // Contains is on, and its search ran as a typed one does.
    expect(source.containsStreams, 1);
    expect(find.byKey(const Key('search-inside-words')), findsNothing);
    expect(source.queries.last, 'ell');
  });

  testWidgets('the offer goes when the box is emptied', (tester) async {
    await open(tester);
    for (final emptied in [
      () => tester.tap(find.byKey(const Key('search-clear'))),
      () => tester.enterText(find.byKey(const Key('search-query')), 'e'),
    ]) {
      inside = source.insideWordsEvents = StreamController<ContainsProgress>();
      addTearDown(inside.close);
      await type(tester, 'ell');
      await step(tester, _unanswered);
      expect(find.byKey(const Key('search-inside-words')), findsOne);
      await emptied();
      await tester.pump();
      expect(find.byKey(const Key('search-inside-words')), findsNothing);
    }
  });

  testWidgets('a hit opens at the words, each on its own', (tester) async {
    final opened = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: (_) {},
            onOpenHit: (_, terms, [_]) => opened.add(terms),
            source: source,
          ),
        ),
      ),
    );
    await type(tester, 'ell oo');
    await step(
      tester,
      ContainsProgress(hits: [_hit('a.md')], scanned: 1, total: 1, done: true),
    );
    await tester.tap(find.text('a.md').first);
    expect(opened, [
      ['ell', 'oo'],
    ]);
  });

  testWidgets('Stop ends it and the line goes with it', (tester) async {
    await open(tester);
    await type(tester, 'ell');
    await step(tester, _looking);
    final id = source.begin() - 1;
    await tester.tap(find.byKey(const Key('search-stop')));
    await tester.pump();
    expect(source.isCurrent(id), isFalse, reason: 'told to end');
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(find.byKey(const Key('search-inside-words')), findsNothing);
  });

  testWidgets('a retry that ends with nothing leaves no line', (tester) async {
    await open(tester);
    await type(tester, 'ell');
    // The stream ends without having said anything.
    unawaited(inside.close());
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('search-inside-words')), findsNothing);
    expect(find.byKey(const Key('search-scan')), findsNothing);
  });

  testWidgets('a keystroke ends it at once: what it finds later is dropped', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'ell');
    await step(tester, _looking);
    expect(source.isCurrent(1), isTrue);
    await tester.enterText(find.byKey(const Key('search-query')), 'ello');
    await tester.pump();
    expect(source.isCurrent(1), isFalse, reason: 'ended by the keystroke');
    await step(
      tester,
      ContainsProgress(
        hits: [_hit('late.md')],
        scanned: 1,
        total: 1,
        done: true,
      ),
    );
    expect(find.byKey(const Key('search-hit-late.md')), findsNothing);
  });

  testWidgets('a word search with results, alternatives, or Contains by hand '
      'is not retried', (tester) async {
    source.hits = [
      const SearchHit(noteId: 0, path: 'w.md', title: 'w', snippet: ''),
    ];
    await open(tester);
    await type(tester, 'ell');
    expect(source.queries, hasLength(1), reason: 'only the word search');
    expect(find.byKey(const Key('search-inside-words')), findsNothing);

    source.hits = [];
    await type(tester, 'ell OR elm');
    expect(find.byKey(const Key('search-scan')), findsNothing);
    expect(find.text('No matches'), findsOne);
  });

  testWidgets('a Contains search by hand shows the lookup while it is on', (
    tester,
  ) async {
    final events = source.containsEvents = StreamController<ContainsProgress>();
    addTearDown(events.close);
    await open(tester);
    await tester.tap(find.text('Contains'));
    await tester.pump();
    await type(tester, 'ell');
    events.add(_looking);
    await tester.pump();
    await tester.pump();
    expect(find.text(AppStrings.searchLookingInIndex), findsOne);
    expect(find.byKey(const Key('search-inside-words')), findsNothing);
  });
}
