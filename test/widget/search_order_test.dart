// The order of the results, chosen under the search box (#1506).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_order_button.dart';
import 'package:niman/src/ui/search_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';

void main() {
  late FakeSearchSource source;

  setUp(() {
    source = FakeSearchSource(
      hits: [
        for (final name in ['a', 'b'])
          SearchHit(noteId: 1, path: '$name.md', title: name, snippet: 'x'),
      ],
    );
  });

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SearchScreen(
          controller: FakeLibrarySession(),
          onOpenNote: (_) {},
          onOpenTags: () {},
          source: source,
        ),
      ),
    ),
  );

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> choose(WidgetTester tester, SearchOrder order) async {
    await tester.tap(find.byKey(const Key('search-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('search-order-${order.name}')));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester) =>
      tester
          .widget<SearchOrderButton>(find.byType(SearchOrderButton))
          .onChanged !=
      null;

  testWidgets('runs the query again in the order chosen, and keeps it', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'plan');
    expect(source.orders, [SearchOrder.relevance]);
    await choose(tester, SearchOrder.modified);
    expect(source.orders.last, SearchOrder.modified);
    await type(tester, '#work');
    expect(source.orders.last, SearchOrder.modified, reason: 'filters too');
  });

  testWidgets('chosen before anything is typed, it runs nothing', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, SearchOrder.name);
    expect(source.orders, isEmpty);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await type(tester, 'plan');
    expect(source.orders, [SearchOrder.name]);
  });

  testWidgets('is off, in its place, over a scan in path order', (
    tester,
  ) async {
    final inside = source.insideWordsEvents =
        StreamController<ContainsProgress>();
    addTearDown(() => unawaited(inside.close()));
    source.hits = [];
    await open(tester);
    await type(tester, 'plan');
    expect(enabled(tester), isTrue, reason: "the retry is the index's");
    await tester.tap(find.text('Contains'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(enabled(tester), isFalse);
    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pump();
    expect(enabled(tester), isTrue);
  });

  testWidgets('fits a narrow phone beside Replace and Tags', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    await type(tester, 'plan');
    expect(find.byKey(const Key('search-replace')), findsOne);
    expect(find.byKey(const Key('open-tags')), findsOne);
    expect(tester.takeException(), isNull);
  });
}
