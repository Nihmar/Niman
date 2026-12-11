// #1489: the card limit and the collapsed column of a board, on the wide
// board and on the phone's tabs — each one edit of the board's frontmatter.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/kanban/settings_edits.dart';

import '../fakes/kanban_harness.dart';
import '../fakes/kanban_samples.dart';

const Size _phone = Size(400, 800);

List<String?> _counts(WidgetTester tester, Key key) => [
  for (final w in tester.widgetList<Text>(find.byKey(key))) w.data,
];

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('kanban-sheet-field')), text);
  await tester.pump();
  await tester.tap(find.byKey(const Key('kanban-sheet-save')));
  await tester.pumpAndSettle();
}

void main() {
  final limited = setColumnLimit(
    setColumnLimit(issueBoard, 'To do', 1),
    'Doing',
    3,
  );

  group('on the wide board', () {
    testWidgets('a column shows its count against its limit', (tester) async {
      await showKanbanBoard(tester, limited);
      expect(_counts(tester, const Key('kanban-column-count')), [
        '2/1',
        '1/3',
        '1',
      ]);
    });

    testWidgets('a column over its limit warns, and takes cards all the same', (
      tester,
    ) async {
      await showKanbanBoard(tester, limited);
      final texts = tester
          .widgetList<Text>(find.byKey(const Key('kanban-column-count')))
          .toList();
      final error = Theme.of(
        tester.element(find.byKey(const Key('kanban-board'))),
      ).colorScheme.error;
      expect(texts[0].style?.color, error);
      expect(texts[1].style?.color, isNot(error));
    });

    testWidgets('the menu sets the limit of the column', (tester) async {
      final host = await showKanbanBoard(tester, issueBoard);
      await tester.tap(find.byKey(const Key('kanban-column-menu')).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-limit')));
      await tester.pumpAndSettle();
      await _type(tester, '4');
      expect(host.edits, [setColumnLimit(issueBoard, 'Doing', 4)]);
      expect(_counts(tester, const Key('kanban-column-count')), [
        '2',
        '1/4',
        '1',
      ]);
    });

    testWidgets('a number that is not one changes nothing', (tester) async {
      final host = await showKanbanBoard(tester, issueBoard);
      await tester.tap(find.byKey(const Key('kanban-column-menu')).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-limit')));
      await tester.pumpAndSettle();
      await _type(tester, 'lots');
      expect(host.edits, isEmpty);
    });

    testWidgets('a limit is cleared from the menu', (tester) async {
      final host = await showKanbanBoard(tester, limited);
      await tester.tap(find.byKey(const Key('kanban-column-menu')).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-clear-limit')));
      await tester.pumpAndSettle();
      expect(host.edits, [setColumnLimit(limited, 'To do', null)]);
    });

    testWidgets('a column collapses to a lane and opens again', (tester) async {
      final host = await showKanbanBoard(tester, issueBoard);
      await tester.tap(find.byKey(const Key('kanban-column-menu')).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-collapse')));
      await tester.pumpAndSettle();
      final collapsed = setColumnCollapsed(issueBoard, 'Done', collapsed: true);
      expect(host.edits, [collapsed]);
      // Its cards are gone from the board; its name and count stay.
      expect(find.text('Pick the date'), findsNothing);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byKey(const Key('kanban-column-expand')), findsOneWidget);

      await tester.tap(find.byKey(const Key('kanban-column-expand')));
      await tester.pumpAndSettle();
      expect(host.edits.last, issueBoard);
      expect(find.text('Pick the date'), findsOneWidget);
    });

    testWidgets('a board written with a collapsed column opens that way', (
      tester,
    ) async {
      await showKanbanBoard(
        tester,
        setColumnCollapsed(issueBoard, 'To do', collapsed: true),
      );
      expect(find.text('Write the brief', findRichText: true), findsNothing);
      expect(find.text('Draft the slides', findRichText: true), findsOneWidget);
    });
  });

  group('on the phone', () {
    testWidgets('a tab shows its count against its limit', (tester) async {
      await showKanbanBoard(tester, limited, size: _phone);
      expect(_counts(tester, const Key('kanban-tab-count-0')), ['2/1']);
      expect(_counts(tester, const Key('kanban-tab-count-1')), ['1/3']);
      expect(_counts(tester, const Key('kanban-tab-count-2')), ['1']);
    });

    testWidgets('the menu sets the limit of the selected column', (
      tester,
    ) async {
      final host = await showKanbanBoard(tester, issueBoard, size: _phone);
      await tester.tap(find.byKey(const Key('kanban-column-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-limit')));
      await tester.pumpAndSettle();
      await _type(tester, '2');
      expect(host.edits, [setColumnLimit(issueBoard, 'To do', 2)]);
    });

    testWidgets('a collapsed column hides its cards behind a button', (
      tester,
    ) async {
      final host = await showKanbanBoard(tester, issueBoard, size: _phone);
      await tester.tap(find.byKey(const Key('kanban-column-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-collapse')));
      await tester.pumpAndSettle();
      expect(host.edits, [
        setColumnCollapsed(issueBoard, 'To do', collapsed: true),
      ]);
      expect(find.text('Write the brief', findRichText: true), findsNothing);
      await tester.tap(find.byKey(const Key('kanban-column-expand')));
      await tester.pumpAndSettle();
      expect(host.edits.last, issueBoard);
      expect(find.text('Write the brief', findRichText: true), findsOneWidget);
    });
  });
}
