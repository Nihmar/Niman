// The best passage and the match count under a result, wired into the search
// screen (#1505): what is read, for which words, and what survives a scroll.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';
import '../fakes/shell_harness.dart';

SearchHit _hit(String path) =>
    SearchHit(noteId: 0, path: path, title: path, snippet: '');

PassageSet _set(String word, {int count = 4}) => PassageSet(
  passages: ['one <mark>$word</mark> two', 'again <mark>$word</mark> here'],
  count: count,
  atLeast: false,
);

String _shape(List<PassageNeedle> needles) =>
    needles.map((needle) => '${needle.mode.name}:${needle.text}').join(' ');

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;

  Future<void> type(WidgetTester tester, String text) async {
    await tester.pumpWidget(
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
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await settle(tester);
  }

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource();
  });

  testWidgets('a word hit shows its best passage and how many matches it '
      'holds', (tester) async {
    source.hits = [_hit('a.md')];
    source.passageSets['a.md'] = _set('xylophone', count: 7);
    await type(tester, 'xylophone');

    expect(find.text('7 matches'), findsOne);
    expect(
      find.textContaining('one xylophone two', findRichText: true),
      findsOne,
    );
    // The other passage waits for a tap on the count.
    expect(find.textContaining('again', findRichText: true), findsNothing);
    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(find.textContaining('again', findRichText: true), findsOne);
  });

  testWidgets('the needles are the query’s words and phrases, the last word '
      'a prefix, and nothing it leaves out', (tester) async {
    source.hits = [_hit('a.md')];
    await type(tester, 'alpha "new york" -draft #tag in:docs bet');

    expect(source.passageAsks, hasLength(1));
    expect(
      _shape(source.passageAsks.single.$2),
      'word:alpha word:new york prefix:bet',
    );
  });

  testWidgets('a note is read once, however often its row is built', (
    tester,
  ) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    source.passageSets['a.md'] = _set('xylophone');
    await type(tester, 'xylophone');
    expect(source.passageAsks, hasLength(2));

    // A redraw (the toggle's setState) builds the rows again.
    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(source.passageAsks, hasLength(2));
  });

  testWidgets('other words read the notes again, the same words do not', (
    tester,
  ) async {
    source.hits = [_hit('a.md')];
    await type(tester, 'xylophone');
    expect(source.passageAsks, hasLength(1));

    await tester.enterText(find.byKey(const Key('search-query')), 'violin');
    await settle(tester);
    expect(source.passageAsks, hasLength(2));
    expect(_shape(source.passageAsks.last.$2), 'prefix:violin');

    // The same words with a filter before them: the same passages.
    await tester.enterText(
      find.byKey(const Key('search-query')),
      '#music violin',
    );
    await settle(tester);
    expect(source.passageAsks, hasLength(2));
  });

  testWidgets('a row’s open passages survive scrolling away and back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    source.hits = [
      for (var i = 0; i < 40; i++) _hit('n${i.toString().padLeft(2, '0')}.md'),
    ];
    for (final hit in source.hits) {
      source.passageSets[hit.path] = _set('xylophone');
    }
    await type(tester, 'xylophone');

    await tester.tap(find.byKey(const Key('search-passages-toggle')).first);
    await tester.pump();
    expect(find.textContaining('again', findRichText: true), findsOne);

    await tester.dragUntilVisible(
      find.byKey(const Key('search-hit-n30.md')),
      find.byKey(const Key('search-results')),
      const Offset(0, -300),
    );
    await tester.pump();
    expect(find.byKey(const Key('search-hit-n00.md')), findsNothing);

    await tester.dragUntilVisible(
      find.byKey(const Key('search-hit-n00.md')),
      find.byKey(const Key('search-results')),
      const Offset(0, 300),
    );
    await tester.pump();
    expect(find.textContaining('again', findRichText: true), findsOne);
    // And it was not read again for being built again.
    expect(source.passageAsks.where((ask) => ask.$1 == 'n00.md'), hasLength(1));
  });

  testWidgets('the open rows are closed by another query', (tester) async {
    source.hits = [_hit('a.md')];
    source.passageSets['a.md'] = _set('xylophone');
    await type(tester, 'xylophone');
    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(find.textContaining('again', findRichText: true), findsOne);

    await tester.enterText(find.byKey(const Key('search-query')), 'xylophones');
    await settle(tester);
    expect(find.textContaining('again', findRichText: true), findsNothing);
  });

  testWidgets('the same query after the notes changed shows the new count', (
    tester,
  ) async {
    source.hits = [_hit('a.md')];
    source.passageSets['a.md'] = _set('xylophone', count: 2);
    await type(tester, 'xylophone');
    expect(find.text('2 matches'), findsOne);

    // The note was edited; the index says so; the same words run again.
    source.passageSets['a.md'] = _set('xylophone', count: 9);
    source.changesController.add(null);
    await tester.pump();
    await tester.enterText(find.byKey(const Key('search-query')), 'xylophone ');
    await settle(tester);
    expect(find.text('9 matches'), findsOne);
    expect(find.text('2 matches'), findsNothing);
    expect(source.passageAsks, hasLength(2));
  });
}
