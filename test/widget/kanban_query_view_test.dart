// #1489: a board over a tag query — the notes of the tag in columns by one
// field, a move written into the card's own note, and the board's limits and
// collapsed columns kept in the board note's frontmatter.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/kanban/settings_edits.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_kind.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_store.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart' show SaveUnderFailed;

import '../fakes/kanban_harness.dart';

const String _board =
    '---\n'
    'type: kanban\n'
    'query: #work\n'
    'columns: [To do, Doing, Done]\n'
    '---\n';

final class _FakeStore implements KanbanQueryStore {
  new(this.rows);

  /// What the index holds.
  List<QueryNote> rows;

  /// How many notes carry the tag in all, when more than [rows].
  int? total;

  /// What the board wrote: path, field, value.
  final List<(String, String, String?)> writes = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  bool failing = false;

  /// Thrown by [setField] instead of writing, when set.
  Exception? failure;

  /// The index reading the write: the note takes its new value and time.
  void indexed(String path, String? value) {
    rows = [
      for (final n in rows)
        if (n.path == path)
          QueryNote(
            path: n.path,
            title: n.title,
            modified: n.modified.add(const Duration(seconds: 1)),
            value: value,
          )
        else
          n,
    ];
    _changes.add(null);
  }

  @override
  Future<QueryNotes> notes(KanbanQuery query) async =>
      (notes: rows, total: total ?? rows.length);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> setField(
    String path,
    String field,
    String? value, {
    String? from,
  }) async {
    if (failing) throw StateError('disk full');
    final error = failure;
    if (error != null) throw error;
    writes.add((path, field, value));
  }
}

QueryNote _note(String path, String? value) => QueryNote(
  path: path,
  title: path.replaceAll('.md', ''),
  modified: DateTime.utc(2026, 12),
  value: value,
);

final class _Harness extends StatefulWidget {
  const new(this.host, this.store);

  final KanbanTestHost host;
  final KanbanQueryStore? store;

  @override
  State<_Harness> createState() => _HarnessState();
}

final class _HarnessState extends State<_Harness> {
  @override
  void initState() {
    super.initState();
    widget.host.changed = () => setState(() {});
  }

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [kanbanQueryStoreProvider.overrideWithValue(widget.store)],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => KanbanKindGui().buildBody(context, widget.host),
        ),
      ),
    ),
  );
}

Future<KanbanTestHost> _show(
  WidgetTester tester,
  _FakeStore? store, {
  String text = _board,
  Size size = const Size(1400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final host = KanbanTestHost(text);
  await tester.pumpWidget(_Harness(host, store));
  await tester.pumpAndSettle();
  return host;
}

List<String?> _names(WidgetTester tester) => [
  for (final w in tester.widgetList<Text>(
    find.byKey(const Key('kanban-column-name')),
  ))
    w.data,
];

Future<void> _moveFromMenu(
  WidgetTester tester,
  String path,
  String column,
) async {
  await tester.tap(find.byKey(Key('kanban-query-menu-$path')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('kanban-query-move-$column')));
  await tester.pumpAndSettle();
}

void main() {
  final rows = <QueryNote>[
    _note('a.md', 'To do'),
    _note('b.md', 'Doing'),
    _note('c.md', null),
  ];

  group('on the wide window', () {
    testWidgets('draws a lane per column, the unsorted notes first', (
      tester,
    ) async {
      await _show(tester, _FakeStore(rows));
      expect(_names(tester), ['No column', 'To do', 'Doing', 'Done']);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
    });

    testWidgets('no lane of unsorted notes while there are none', (
      tester,
    ) async {
      await _show(tester, _FakeStore([_note('a.md', 'To do')]));
      expect(_names(tester), ['To do', 'Doing', 'Done']);
    });

    testWidgets('a move from the card menu writes the field of its note', (
      tester,
    ) async {
      final fake = _FakeStore(rows);
      final host = await _show(tester, fake);
      await _moveFromMenu(tester, 'a.md', 'Done');
      expect(fake.writes, [('a.md', 'status', 'Done')]);
      // The board note itself is not edited by a move.
      expect(host.edits, isEmpty);
      // The card is in its new lane at once, before the index has read it.
      final done = find.ancestor(
        of: find.text('a'),
        matching: find.byKey(const Key('kanban-board')),
      );
      expect(done, findsOneWidget);
      expect(
        tester.getTopLeft(find.text('a')).dx,
        greaterThan(tester.getTopLeft(find.text('b')).dx),
      );
    });

    testWidgets('the menu offers the other columns, not the unsorted one', (
      tester,
    ) async {
      await _show(tester, _FakeStore(rows));
      await tester.tap(find.byKey(const Key('kanban-query-menu-c.md')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('kanban-query-move-To do')), findsOneWidget);
      expect(find.byKey(const Key('kanban-query-move-Done')), findsOneWidget);
      expect(find.byKey(const Key('kanban-query-move-')), findsNothing);
      await tester.tap(find.byKey(const Key('kanban-query-move-Doing')));
      await tester.pumpAndSettle();
    });

    testWidgets('a card keeps its place until the index has read the note', (
      tester,
    ) async {
      final fake = _FakeStore(rows);
      await _show(tester, fake);
      await _moveFromMenu(tester, 'a.md', 'Done');
      final moved = tester.getTopLeft(find.text('a')).dx;
      // Something else changed in the library: the index still says To do.
      fake._changes.add(null);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('a')).dx, moved);
      // Now the index has read the note it wrote.
      fake.indexed('a.md', 'Done');
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('a')).dx, moved);
    });

    testWidgets('a write that fails puts the card back', (tester) async {
      final fake = _FakeStore(rows)..failing = true;
      await _show(tester, fake);
      final before = tester.getTopLeft(find.text('a')).dx;
      await _moveFromMenu(tester, 'a.md', 'Done');
      expect(tester.getTopLeft(find.text('a')).dx, before);
    });

    testWidgets('a tap opens the note', (tester) async {
      final host = await _show(
        tester,
        _FakeStore([_note('Work/a.md', 'To do')]),
      );
      await tester.tap(find.byKey(const Key('kanban-query-card-Work/a.md')));
      expect(host.wikiLinks, ['Work/a']);
    });

    testWidgets('a card dragged onto a lane moves there', (tester) async {
      final fake = _FakeStore(rows);
      await _show(tester, fake);
      final from = tester.getCenter(find.text('b'));
      final to = tester.getCenter(find.text('Done'));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(fake.writes, [('b.md', 'status', 'Done')]);
    });

    testWidgets('the limit and the collapse go to the board note', (
      tester,
    ) async {
      final host = await _show(tester, _FakeStore(rows));
      await tester.tap(find.byKey(const Key('kanban-column-menu')).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-limit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('kanban-sheet-field')), '1');
      await tester.pump();
      await tester.tap(find.byKey(const Key('kanban-sheet-save')));
      await tester.pumpAndSettle();
      expect(host.edits, [setColumnLimit(_board, 'To do', 1)]);
      expect(find.text('1/1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('kanban-column-menu')).at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-collapse')));
      await tester.pumpAndSettle();
      expect(
        host.edits.last,
        setColumnCollapsed(host.edits.first, 'Done', collapsed: true),
      );
      expect(find.byKey(const Key('kanban-column-expand')), findsOneWidget);
    });

    testWidgets('a board with no columns list says how to give it some', (
      tester,
    ) async {
      await _show(
        tester,
        _FakeStore(rows),
        text: '---\ntype: kanban\nquery: #work\n---\n',
      );
      expect(find.byKey(const Key('kanban-query-no-columns')), findsOneWidget);
      expect(_names(tester), ['No column']);
    });

    testWidgets('a tag no note carries says so', (tester) async {
      await _show(tester, _FakeStore(const []));
      expect(find.byKey(const Key('kanban-query-empty')), findsOneWidget);
      expect(find.textContaining('#work'), findsOneWidget);
    });

    testWidgets('a list cut short says how many notes the tag has', (
      tester,
    ) async {
      final fake = _FakeStore(rows)..total = 9;
      await _show(tester, fake);
      expect(find.byKey(const Key('kanban-query-capped')), findsOneWidget);
      expect(find.text('Showing the first 3 of 9'), findsOneWidget);
    });

    testWidgets('a list that is whole says nothing of the kind', (
      tester,
    ) async {
      await _show(tester, _FakeStore(rows));
      expect(find.byKey(const Key('kanban-query-capped')), findsNothing);
    });

    testWidgets('an open note that will not save keeps the card where it was, '
        'and says so', (tester) async {
      final fake = _FakeStore(rows)
        ..failure = SaveUnderFailed('/n/Work/a.md', StateError('disk full'));
      await _show(tester, fake);
      final before = tester.getTopLeft(find.text('a')).dx;
      await _moveFromMenu(tester, 'a.md', 'Done');
      expect(tester.getTopLeft(find.text('a')).dx, before);
      expect(find.text(AppStrings.noteSaveFailedSnack), findsOneWidget);
    });

    testWidgets('with no library the board is empty, not broken', (
      tester,
    ) async {
      await _show(tester, null);
      expect(find.byKey(const Key('kanban-query-empty')), findsOneWidget);
    });
  });

  group('on the phone', () {
    testWidgets('one column at a time, a tab each with its count', (
      tester,
    ) async {
      await _show(tester, _FakeStore(rows), size: const Size(400, 800));
      expect(find.byKey(const Key('kanban-tabs')), findsOneWidget);
      expect(find.byKey(const Key('kanban-tab-count-1')), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
      await tester.tap(find.byKey(const Key('kanban-tab-1')));
      await tester.pumpAndSettle();
      expect(find.text('a'), findsOneWidget);
      expect(find.text('c'), findsNothing);
    });

    testWidgets('a card is moved from its menu', (tester) async {
      final fake = _FakeStore(rows);
      await _show(tester, fake, size: const Size(400, 800));
      await tester.tap(find.byKey(const Key('kanban-tab-1')));
      await tester.pumpAndSettle();
      await _moveFromMenu(tester, 'a.md', 'Doing');
      expect(fake.writes, [('a.md', 'status', 'Doing')]);
    });

    testWidgets('the menu sets the limit of the selected column', (
      tester,
    ) async {
      final host = await _show(
        tester,
        _FakeStore(rows),
        size: const Size(400, 800),
      );
      await tester.tap(find.byKey(const Key('kanban-tab-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('kanban-column-limit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('kanban-sheet-field')), '3');
      await tester.pump();
      await tester.tap(find.byKey(const Key('kanban-sheet-save')));
      await tester.pumpAndSettle();
      expect(host.edits, [setColumnLimit(_board, 'To do', 3)]);
    });

    testWidgets('a collapsed column shows a button to open it', (tester) async {
      await _show(
        tester,
        _FakeStore(rows),
        size: const Size(400, 800),
        text: setColumnCollapsed(_board, 'To do', collapsed: true),
      );
      // The unsorted tab is first; the collapsed one is the second.
      await tester.tap(find.byKey(const Key('kanban-tab-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('kanban-column-expand')), findsOneWidget);
      expect(find.text('a'), findsNothing);
    });
  });
}
