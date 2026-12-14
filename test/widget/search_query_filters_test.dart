// #1502: the search box understands filters — they show as chips, a chip's
// delete takes the filter out of the text, the Filters menu writes one
// without the syntax, `?` shows the grammar — and a query of filters is
// listed a page at a time.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_screen.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_replace_source.dart';
import '../fakes/fake_search_source.dart';

SearchHit _hit(String path) =>
    SearchHit(noteId: 0, path: path, title: path, snippet: '');

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;
  late FakeReplaceSource replace;
  final opened = <String>[];

  Widget buildApp() => MaterialApp(
    home: Scaffold(
      body: SearchScreen(
        controller: session,
        onOpenNote: opened.add,
        source: source,
        replaceSource: replace,
      ),
    ),
  );

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource(hits: [_hit('Draft.md'), _hit('Done.md')])
      ..keys = {'status'};
    replace = FakeReplaceSource();
    opened.clear();
  });

  /// Types [text] and waits out the debounce.
  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
  }

  String boxText(WidgetTester tester) => tester
      .widget<TextField>(find.byKey(const Key('search-query')))
      .controller!
      .text;

  testWidgets('a filter is a chip, and the query is a query of filters', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await type(tester, 'status = draft');

    expect(find.byKey(const Key('search-chip-status:draft')), findsOne);
    expect(source.filterQueries.single.filters.single.key, 'status');
    expect(find.byKey(const Key('search-hit-Draft.md')), findsOne);
    expect(find.byKey(const Key('search-hit-Done.md')), findsOne);
  });

  testWidgets('a name and a colon is a filter only for a key of the library', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await type(tester, 'error:404');

    expect(find.byKey(const Key('search-chip-error:404')), findsNothing);
    expect(source.queries, ['"error:404"*']);

    await type(tester, 'status:draft');
    expect(find.byKey(const Key('search-chip-status:draft')), findsOne);
  });

  testWidgets('words and filters go together: the words are the MATCH', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await type(tester, '#Work in:Projects "agenda item" -old meeting');

    expect(find.byKey(const Key('search-chip-#work')), findsOne);
    expect(find.byKey(const Key('search-chip-in:Projects')), findsOne);
    expect(source.queries, ['("agenda item" "meeting"*) NOT ("old")']);
  });

  testWidgets('the prefix icon says the box is filtering', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    expect(find.byIcon(Icons.search), findsOne);

    await type(tester, '#work');

    expect(find.byIcon(Icons.filter_alt_outlined), findsOne);
    expect(find.byIcon(Icons.search), findsNothing);
  });

  testWidgets('deleting a chip takes the filter out of the text', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await type(tester, 'plan #work status:draft');
    expect(find.byKey(const Key('search-chip-#work')), findsOne);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('search-chip-#work')),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();

    expect(boxText(tester), 'plan status:draft');
    expect(find.byKey(const Key('search-chip-#work')), findsNothing);
    expect(find.byKey(const Key('search-chip-status:draft')), findsOne);
  });

  testWidgets('the Filters menu writes a filter into the box', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await type(tester, 'plan');

    await tester.tap(find.byKey(const Key('search-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('search-filter-hasLinks')));
    await tester.pumpAndSettle();

    expect(boxText(tester), 'plan has:link');
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.byKey(const Key('search-chip-has:link')), findsOne);
  });

  testWidgets('the Filters menu offers every filter of the grammar', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await tester.tap(find.byKey(const Key('search-filters')));
    await tester.pumpAndSettle();

    for (final entry in [
      'tag',
      'folder',
      'modifiedSince',
      'modifiedBefore',
      'createdSince',
      'createdBefore',
      'hasLinks',
      'type',
      'linksTo',
    ]) {
      expect(find.byKey(Key('search-filter-$entry')), findsOne, reason: entry);
    }
  });

  testWidgets('a tag from the Filters menu is typed as #tag', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await tester.tap(find.byKey(const Key('search-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('search-filter-tag')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'My Tag');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(boxText(tester), '#my-tag');
  });

  testWidgets('? shows the grammar', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    // A phone's field keeps its room: the help is the Filters menu's last.
    expect(find.byKey(const Key('search-help')), findsNothing);
    await tester.tap(find.byKey(const Key('search-filters')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('search-filter-help')));
    await tester.tap(find.byKey(const Key('search-filter-help')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search-help-dialog')), findsOne);
    for (final syntax in [
      'meeting budget',
      '"agenda item"',
      '-draft',
      'sea OR mountain',
      '#work',
      'status:draft',
      'in:Projects/2026',
      'modified:>2026-11-01',
      'has:link',
      'type:kanban',
      'linksto:[[Note]]',
    ]) {
      expect(find.text(syntax), findsOne, reason: syntax);
    }
    expect(find.textContaining('has:task is not available yet'), findsOne);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-help-dialog')), findsNothing);
  });

  testWidgets('a phone-wide bar holds the toolbar without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await type(tester, '#work #one #two #three #four status:draft plan');

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('search-filters')), findsOne);
    expect(find.byKey(const Key('search-save')), findsOne);
    expect(find.byKey(const Key('search-replace')), findsOne);
    // Half the field at least is the text's.
    final box = tester.getSize(find.byKey(const Key('search-query'))).width;
    expect(
      tester.getSize(find.byType(EditableText)).width,
      greaterThan(box * 0.4),
    );
    expect(find.byKey(const Key('open-tags')), findsNothing);
  });

  testWidgets('words offer a replace over the notes the query names; filters '
      'alone do not', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await type(tester, '#work status:draft');
    expect(find.byKey(const Key('search-replace')), findsNothing);

    await type(tester, '#work plan');
    expect(find.byKey(const Key('search-replace')), findsOne);
    await tester.tap(find.byKey(const Key('search-replace')));
    await tester.pumpAndSettle();

    final request = replace.previews.last;
    expect(request.term, 'plan');
    expect(request.scope!.filters.single.label, '#work');

    await type(tester, 'sea OR mountain');
    expect(find.byKey(const Key('search-replace')), findsNothing);
  });

  testWidgets('Contains looks for the words inside the notes the filters '
      'name', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.tap(find.text('Contains'));
    await tester.pump();

    await type(tester, '#work "agenda item" -old');

    expect(source.queries, ['agenda item']);
  });

  // #1037: a query of filters most notes pass lists a page of its notes,
  // says how many there are, and reads the next page when it is asked for.
  testWidgets('a long list of filters lists a page, says the count, reads on', (
    tester,
  ) async {
    source.hits = [
      for (var i = 0; i < 1200; i++)
        _hit('n${i.toString().padLeft(4, '0')}.md'),
    ];
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await type(tester, 'status =');

    final more = find.byKey(const Key('search-load-more'));
    Future<void> reveal() => tester.scrollUntilVisible(
      more,
      800,
      scrollable: find.descendant(
        of: find.byKey(const Key('search-results')),
        matching: find.byType(Scrollable),
      ),
    );
    Future<void> showMore() async {
      await reveal();
      await tester.ensureVisible(more);
      await tester.pump();
      await tester.tap(more);
      await tester.pump();
      await tester.pump();
    }

    // 500 notes are read, 50 are shown; the rest of the count is known.
    expect(source.pagesRead, 1);
    await showMore();
    await reveal();
    expect(find.text('Showing the first 500 of 1200'), findsOne);
    for (var i = 0; i < 7; i++) {
      await showMore();
    }
    expect(source.pagesRead, 1);
    await showMore();
    await showMore();
    expect(source.pagesRead, 2);
    await reveal();
    expect(find.text('Showing the first 1000 of 1200'), findsOne);
  });

  testWidgets('a query that matches nothing says so', (tester) async {
    source.hits = [];
    await tester.pumpWidget(buildApp());
    await tester.pump();

    await type(tester, 'status = archived');

    expect(find.text('No matches'), findsOne);
  });

  testWidgets('tapping a filtered result opens the note', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pump();
    await type(tester, 'status = draft');

    await tester.tap(find.byKey(const Key('search-hit-Draft.md')));

    expect(opened, ['Draft.md']);
    expect(parseQuery('x').isEmpty, isFalse);
  });
}
