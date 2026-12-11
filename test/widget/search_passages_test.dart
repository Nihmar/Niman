// The best passage and the match count under a word hit (#1505).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_hit_row.dart';

const SearchHit _hit = SearchHit(
  noteId: 1,
  path: 'a.md',
  title: 'A',
  snippet: '',
);

const PassageSet _three = PassageSet(
  passages: [
    'one <mark>best</mark> two',
    'a <mark>second</mark> here',
    'a <mark>third</mark> here',
  ],
  count: 7,
  atLeast: false,
);

Widget _row(
  Future<PassageSet?> passages, {
  bool? expanded,
  VoidCallback? onToggle,
}) => MaterialApp(
  home: Scaffold(
    body: SearchHitRow(
      hit: _hit,
      current: false,
      excerpt: null,
      passages: passages,
      passagesExpanded: expanded,
      onTogglePassages: onToggle,
      onTap: () {},
      onLongPress: () {},
      onMenu: (_) {},
      onNewTab: () {},
    ),
  ),
);

Size _size(WidgetTester tester) =>
    tester.getSize(find.byKey(const Key('search-hit-a.md')));

void main() {
  testWidgets('the count is there, the others open and close on a tap', (
    tester,
  ) async {
    await tester.pumpWidget(_row(Future.value(_three)));
    await tester.pump();
    expect(find.text('7 matches'), findsOne);
    expect(find.textContaining('best', findRichText: true), findsOne);
    expect(find.textContaining('second', findRichText: true), findsNothing);

    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(find.textContaining('second', findRichText: true), findsOne);
    expect(find.textContaining('third', findRichText: true), findsOne);

    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(find.textContaining('second', findRichText: true), findsNothing);
  });

  testWidgets('the count takes no room: the row keeps its height', (
    tester,
  ) async {
    final gate = Completer<PassageSet?>();
    await tester.pumpWidget(_row(gate.future));
    expect(find.byKey(const Key('search-excerpt-skeleton')), findsOne);
    final waiting = _size(tester);
    gate.complete(_three);
    await tester.pump();
    expect(find.byKey(const Key('search-excerpt-skeleton')), findsNothing);
    expect(find.text('7 matches'), findsOne);
    expect(_size(tester), waiting);
    // The count is on the path's line.
    expect(
      tester.getCenter(find.text('7 matches')).dy,
      tester.getCenter(find.text('a.md')).dy,
    );
  });

  testWidgets('a row with no count is as tall as one with', (tester) async {
    await tester.pumpWidget(_row(Future.value()));
    await tester.pump();
    final without = _size(tester);
    expect(find.textContaining('match'), findsNothing);
    await tester.pumpWidget(_row(Future.value(_three)));
    await tester.pump();
    expect(_size(tester), without);
  });

  testWidgets('a count the cap cut says so, one passage has no toggle', (
    tester,
  ) async {
    await tester.pumpWidget(
      _row(
        Future.value(
          const PassageSet(
            passages: ['<mark>x</mark>'],
            count: 1,
            atLeast: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1+ matches'), findsOne);
    expect(find.byKey(const Key('search-passages-toggle')), findsNothing);
  });

  testWidgets('with no number to give it says the matches are further on', (
    tester,
  ) async {
    await tester.pumpWidget(
      _row(
        Future.value(
          const PassageSet(
            passages: ['<mark>x</mark>'],
            count: null,
            atLeast: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Matches further on'), findsOne);
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('the list keeps what is open: the row only asks', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      _row(Future.value(_three), expanded: true, onToggle: () => asked++),
    );
    await tester.pump();
    expect(find.textContaining('second', findRichText: true), findsOne);
    await tester.tap(find.byKey(const Key('search-passages-toggle')));
    await tester.pump();
    expect(asked, 1);
    // Still open: it is the list's to close.
    expect(find.textContaining('second', findRichText: true), findsOne);

    await tester.pumpWidget(
      _row(Future.value(_three), expanded: false, onToggle: () => asked++),
    );
    await tester.pump();
    expect(find.textContaining('second', findRichText: true), findsNothing);
  });

  testWidgets('a note with no passage keeps its room and shows no count', (
    tester,
  ) async {
    await tester.pumpWidget(_row(Future.value()));
    final before = _size(tester);
    await tester.pump();
    expect(find.textContaining('match'), findsNothing);
    expect(_size(tester), before);
  });
}
