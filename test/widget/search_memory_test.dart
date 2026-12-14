// Recent and saved searches in the search box (#1462): what the empty box
// lists, when a search counts as meant, and the bookmark that saves the
// query, on the phone's shape and the pointer's.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/search/search_lists.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/search_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';

SearchHit _hit(String path) =>
    SearchHit(noteId: 0, path: path, title: path, snippet: '');

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;
  final opened = <String>[];

  Widget app({bool pointer = false}) => MaterialApp(
    theme: pointer ? ThemeData(visualDensity: VisualDensity.compact) : null,
    home: Scaffold(
      body: SearchScreen(
        controller: session,
        onOpenNote: opened.add,
        onOpenTags: () {},
        source: source,
      ),
    ),
  );

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
  }

  Future<void> seed({
    List<String> recent = const [],
    List<String> saved = const [],
  }) async {
    await session.editRecentSearches((_) => recent);
    await session.editSavedSearches(
      (_) => [for (final query in saved) SavedSearch(query.trim())],
    );
  }

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource();
    opened.clear();
  });

  group('the empty box', () {
    testWidgets('lists the saved searches above the recent ones', (
      tester,
    ) async {
      await seed(recent: ['milk', 'eggs'], saved: ['in:Projects ', '#work']);
      await tester.pumpWidget(app());
      await tester.pump();

      expect(find.text('Saved searches'), findsOneWidget);
      expect(find.text('Recent searches'), findsOneWidget);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Saved searches'), lessThan(top('in:Projects')));
      expect(top('#work'), lessThan(top('Recent searches')));
      expect(top('Recent searches'), lessThan(top('milk')));
      expect(top('milk'), lessThan(top('eggs')));
      // The syntax hint gives way to them.
      expect(find.textContaining('Type to search the library'), findsNothing);
    });

    testWidgets('with none, it is the hint', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump();
      expect(find.textContaining('Type to search the library'), findsOne);
      expect(find.text('Recent searches'), findsNothing);
      expect(find.text('Saved searches'), findsNothing);
    });

    testWidgets('a tap on a recent search runs it', (tester) async {
      await seed(recent: ['milk']);
      source.hits = [_hit('shopping.md')];
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-recent-milk')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byKey(const Key('search-query'))),
        isA<TextField>().having(
          (field) => field.controller!.text,
          'text',
          'milk',
        ),
      );
      expect(source.queries, ['"milk"*']);
      expect(find.byKey(const Key('search-hit-shopping.md')), findsOne);
      // The lists are gone for the results.
      expect(find.text('Recent searches'), findsNothing);
    });

    testWidgets('a tap on a saved search runs it, filters and all', (
      tester,
    ) async {
      await seed(saved: ['in:"My notes" ']);
      source.hits = [_hit('My notes/a.md')];
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-saved-in:"My notes"')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      expect(source.filterQueries.single.filters.single.value, 'My notes');
      expect(find.byKey(const Key('search-hit-My notes/a.md')), findsOne);
    });

    testWidgets('clearing the box brings the lists back', (tester) async {
      await seed(recent: ['milk']);
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'budget');
      expect(find.text('Recent searches'), findsNothing);

      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pump();
      expect(find.text('Recent searches'), findsOneWidget);
    });
  });

  group('recent searches', () {
    testWidgets('typing alone remembers nothing', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'budget');
      await search(tester, 'budget plan');
      expect(await session.recentSearches, isEmpty);
    });

    testWidgets('Enter remembers the query, even with no hit', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'nothing');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(await session.recentSearches, ['nothing']);
    });

    testWidgets('a query too short to search is not remembered', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'a');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(await session.recentSearches, isEmpty);
    });

    testWidgets('opening a hit remembers the query, trimmed', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, '  budget ');
      await tester.tap(find.byKey(const Key('search-hit-a.md')));
      await tester.pump();
      expect(opened, ['a.md']);
      expect(await session.recentSearches, ['budget']);
    });

    testWidgets('the newest is first and a repeat is not twice', (
      tester,
    ) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app());
      await tester.pump();
      for (final text in ['one', 'two', 'one']) {
        await search(tester, text);
        await tester.tap(find.byKey(const Key('search-hit-a.md')));
        await tester.pump();
      }
      expect(await session.recentSearches, ['one', 'two']);
    });

    testWidgets('one is removed, then all are cleared', (tester) async {
      await seed(recent: ['milk', 'eggs', 'tea']);
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-recent-remove-eggs')));
      await tester.pump();
      expect(find.byKey(const Key('search-recent-eggs')), findsNothing);
      expect(await session.recentSearches, ['milk', 'tea']);

      await tester.tap(find.byKey(const Key('search-recent-clear')));
      await tester.pump();
      expect(await session.recentSearches, isEmpty);
      expect(find.text('Recent searches'), findsNothing);
      expect(find.textContaining('Type to search the library'), findsOne);
    });

    testWidgets('only what is kept stays: the list is bounded', (tester) async {
      source.hits = [_hit('a.md')];
      await seed(recent: [for (var i = 0; i < recentSearchLimit; i++) 'old$i']);
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'fresh');
      await tester.tap(find.byKey(const Key('search-hit-a.md')));
      await tester.pump();
      final recent = await session.recentSearches;
      expect(recent, hasLength(recentSearchLimit));
      expect(recent.first, 'fresh');
      expect(recent, isNot(contains('old${recentSearchLimit - 1}')));
    });
  });

  group('saved searches', () {
    IconButton bookmark(WidgetTester tester) =>
        tester.widget<IconButton>(find.byKey(const Key('search-save')));

    testWidgets('the bookmark is there, off, while the box is empty', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pump();
      expect(find.byKey(const Key('search-save')), findsOneWidget);
      expect(bookmark(tester).onPressed, isNull);
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    });

    testWidgets('it saves the query and takes it out again', (tester) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, '#work  budget ');
      expect(bookmark(tester).isSelected, isFalse);

      await tester.tap(find.byKey(const Key('search-save')));
      await tester.pump();
      expect(bookmark(tester).isSelected, isTrue);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(
        [for (final saved in await session.savedSearches) saved.query],
        ['#work  budget'],
      );

      await tester.tap(find.byKey(const Key('search-save')));
      await tester.pump();
      expect(bookmark(tester).isSelected, isFalse);
      expect(await session.savedSearches, isEmpty);
    });

    testWidgets('it is right for a query the screen opens with', (
      tester,
    ) async {
      await seed(saved: ['budget']);
      final requests = ValueNotifier<SearchRequest?>(
        SearchRequest.forText('budget'),
      );
      addTearDown(requests.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchScreen(
              controller: session,
              onOpenNote: opened.add,
              source: source,
              requests: requests,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(bookmark(tester).isSelected, isTrue);
      await tester.pump(const Duration(milliseconds: 200));
    });

    testWidgets('a tap that saves never takes out what a sync brought', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'budget');
      await session.editSavedSearches(
        (_) => const [SavedSearch('tax', name: 'T'), SavedSearch('budget')],
      );
      expect(bookmark(tester).isSelected, isFalse, reason: 'not read yet');
      await tester.tap(find.byKey(const Key('search-save')));
      await tester.pump();
      await tester.pump();
      expect(bookmark(tester).isSelected, isTrue);
      expect((await session.savedSearches).map((s) => s.query), [
        'tax',
        'budget',
      ]);
      // And the end of the write read the rest of the list.
      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pump();
      expect(find.byKey(const Key('search-saved-tax')), findsOne);
    });

    testWidgets('it follows the text: a saved one reads as saved', (
      tester,
    ) async {
      await seed(saved: ['budget']);
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'budget');
      expect(bookmark(tester).isSelected, isTrue);
      await search(tester, 'budgets');
      expect(bookmark(tester).isSelected, isFalse);
    });

    testWidgets('it keeps its place whether the box is empty or not', (
      tester,
    ) async {
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app(pointer: true));
      await tester.pump();
      final empty = tester.getRect(find.byKey(const Key('search-save')));
      await search(tester, 'budget');
      // Replace comes with the hits, at the side the row grows from.
      expect(find.byKey(const Key('search-replace')), findsOneWidget);
      expect(tester.getRect(find.byKey(const Key('search-save'))), empty);
    });

    testWidgets('on a phone it is in the field and nothing overflows', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      source.hits = [_hit('a.md')];
      await tester.pumpWidget(app());
      await tester.pump();
      await search(tester, 'budget');

      final field = tester.getRect(find.byKey(const Key('search-query')));
      final save = tester.getRect(find.byKey(const Key('search-save')));
      expect(field.contains(save.center), isTrue);
      // It keeps its place when Clear comes and goes at its left.
      await tester.tap(find.byKey(const Key('search-clear')));
      await tester.pump();
      expect(tester.getRect(find.byKey(const Key('search-save'))), save);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a saved one is renamed, and shows its name', (tester) async {
      await seed(saved: ['#work budget']);
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-saved-menu-#work budget')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-saved-rename')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Work money');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('Work money'), findsOneWidget);
      // The query stays under the name.
      expect(find.text('#work budget'), findsOneWidget);
      final saved = (await session.savedSearches).single;
      expect(saved.name, 'Work money');
      expect(saved.query, '#work budget');
    });

    testWidgets('a saved one is pinned to the top', (tester) async {
      await seed(saved: ['aaa', 'bbb', 'ccc']);
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-saved-menu-ccc')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-saved-top')));
      await tester.pumpAndSettle();

      expect(
        [for (final saved in await session.savedSearches) saved.query],
        ['ccc', 'aaa', 'bbb'],
      );
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('ccc'), lessThan(top('aaa')));
    });

    testWidgets('the first one cannot be moved up', (tester) async {
      await seed(saved: ['aaa', 'bbb']);
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.tap(find.byKey(const Key('search-saved-menu-aaa')));
      await tester.pumpAndSettle();
      final item = tester.widget<PopupMenuItem<Object?>>(
        find.byKey(const Key('search-saved-top')),
      );
      expect(item.enabled, isFalse);
    });

    testWidgets('a saved one is removed from its menu', (tester) async {
      await seed(saved: ['aaa', 'bbb']);
      await tester.pumpWidget(app());
      await tester.pump();

      await tester.tap(find.byKey(const Key('search-saved-menu-aaa')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-saved-remove')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search-saved-aaa')), findsNothing);
      expect(
        [for (final saved in await session.savedSearches) saved.query],
        ['bbb'],
      );
    });

    testWidgets('on a pointer the rows are compact and nothing overflows', (
      tester,
    ) async {
      await seed(recent: ['milk'], saved: ['in:"A long folder name" #tag']);
      await tester.pumpWidget(app(pointer: true));
      await tester.pump();
      expect(find.byKey(const Key('search-memory')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
