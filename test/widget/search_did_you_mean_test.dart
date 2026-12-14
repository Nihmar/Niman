// "Did you mean…" under a word search that found little (#1503): asked once
// the query has settled, for each word but not the phrases and the filters,
// and a tap runs the corrected query.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/search_suggestions.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';

SearchHit _hit(String path) =>
    SearchHit(noteId: 0, path: path, title: path, snippet: 'a <mark>x</mark>');

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource source;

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

  Future<void> settled(WidgetTester tester) async {
    await tester.pump(suggestSettle + const Duration(milliseconds: 50));
    await tester.pump();
  }

  setUp(() {
    session = FakeLibrarySession();
    source = FakeSearchSource();
    source.suggestions['recieve'] = [const Suggestion('receive', 5, 1)];
  });

  testWidgets('a word that found nothing is offered its nearest term', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'recieve');
    // Not yet: the query has to settle first.
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
    expect(source.suggestAsks, isEmpty);

    await settled(tester);
    expect(find.text('Did you mean receive?', findRichText: true), findsOne);
    // The word being typed is asked about as a prefix.
    expect(source.suggestAsks, ['recieve*']);
  });

  // #1509: the index holds a CJK word as bigrams, none of them a word to
  // correct.
  testWidgets('a CJK word is offered no correction', (tester) async {
    source.suggestions['天気予報'] = [const Suggestion('天気', 5, 1)];
    await open(tester);
    await type(tester, '天気予報');
    await settled(tester);
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
    expect(source.suggestAsks, isEmpty);
    // A word of Latin letters beside it is asked about, the CJK one is not.
    await type(tester, '天気予報 recieve');
    await settled(tester);
    expect(source.suggestAsks, ['recieve*']);
  });

  testWidgets('a tap puts the corrected query in the box and runs it', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'recieve');
    await settled(tester);
    source.hits = [_hit('r.md')];

    await tester.tap(find.byKey(const Key('search-did-you-mean')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-query')),
    );
    expect(field.controller!.text, 'receive');
    expect(find.byKey(const Key('search-hit-r.md')), findsOne);
    expect(source.queries.last, '"receive"*');
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
  });

  testWidgets('every word but the phrases and the filters is asked, and the '
      'whole query corrected', (tester) async {
    source.suggestions['letre'] = [const Suggestion('letter', 3, 1)];
    await open(tester);
    await type(tester, '  recieve "new yrok" #tag -draft letre ');
    await settled(tester);
    expect(source.suggestAsks, ['recieve', 'letre*']);
    expect(
      find.text(
        'Did you mean receive "new yrok" #tag -draft letter?',
        findRichText: true,
      ),
      findsOne,
    );
    // The words that were replaced are the ones in bold.
    final line = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(const Key('search-did-you-mean')),
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Did you'),
        ),
      ),
    );
    final bold = <String>[];
    line.text.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) {
        bold.add(span.text!);
      }
      return true;
    });
    expect(bold, ['receive', 'letter']);
  });

  testWidgets('a word the notes hold, or with nothing near, is left alone', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'zzzzzz');
    await settled(tester);
    expect(source.suggestAsks, ['zzzzzz*']);
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
  });

  testWidgets('a few results are still offered it, a page of them is not', (
    tester,
  ) async {
    source.hits = [_hit('a.md'), _hit('b.md')];
    await open(tester);
    await type(tester, 'recieve');
    await settled(tester);
    expect(find.byKey(const Key('search-did-you-mean')), findsOne);

    source.hits = [_hit('a.md'), _hit('b.md'), _hit('c.md')];
    await type(tester, 'recieved');
    await settled(tester);
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
    expect(source.suggestAsks, ['recieve*']);
  });

  testWidgets('a keystroke before it settles asks nothing, and one after '
      'takes it away', (tester) async {
    await open(tester);
    await type(tester, 'recieve');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const Key('search-query')), 'recieves');
    await tester.pump(const Duration(milliseconds: 300));
    expect(source.suggestAsks, isEmpty);

    await tester.pump(const Duration(milliseconds: 200));
    await settled(tester);
    expect(source.suggestAsks, ['recieves*']);

    await tester.enterText(find.byKey(const Key('search-query')), 'recieve');
    await tester.pump();
    expect(find.byKey(const Key('search-did-you-mean')), findsNothing);
  });

  testWidgets('a query of filters, or Contains by hand, is not corrected', (
    tester,
  ) async {
    await open(tester);
    await type(tester, '#recieve');
    await settled(tester);
    await tester.tap(find.text('Contains'));
    await tester.pump();
    await type(tester, 'recieve');
    await settled(tester);
    expect(source.suggestAsks, isEmpty);
  });
}
