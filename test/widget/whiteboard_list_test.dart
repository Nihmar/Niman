// The whiteboard as a List (#1611): sections by group, cards in reading
// order, arrows written out, and the commands of each row.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_row_view.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_list_view.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_list_rows.dart';

import '../fakes/fake_link_source.dart';

String _node(
  String id,
  int x,
  int y, {
  String type = 'text',
  String fields = '"text":"x"',
  int w = 100,
  int h = 60,
}) =>
    '{"id":"$id","type":"$type","x":$x,"y":$y,"width":$w,"height":$h'
    '${fields.isEmpty ? '' : ',$fields'}}';

String _group(String id, int x, int y, int w, int h, [String? label]) => _node(
  id,
  x,
  y,
  w: w,
  h: h,
  type: 'group',
  fields: label == null ? '' : '"label":"$label"',
);

WhiteboardDocument _doc(List<String> nodes, [List<String> edges = const []]) =>
    WhiteboardDocument.parse(
      '{"nodes":[${nodes.join(',')}],"edges":[${edges.join(',')}]}',
    );

String _edge(String id, String from, String to, [String more = '']) =>
    '{"id":"$id","fromNode":"$from","toNode":"$to"$more}';

/// A trip: two groups, one in the other, one empty, and cards outside.
final WhiteboardDocument _trip = _doc(
  [
    _node('north', 900, 0, fields: '"text":"Back by the north?"'),
    _node('loop', 40, 40, type: 'file', fields: '"file":"Travel/Loop.md"'),
    _node('boots', 200, 40, fields: '"text":"**Boots**, not trainers"'),
    _node(
      'roads',
      40,
      300,
      type: 'link',
      fields: '"url":"https://www.roads.example/today"',
    ),
    _group('week', 0, 0, 600, 500, 'First week'),
    _group('day', 20, 260, 300, 200, 'Day one'),
    _group('empty', 0, 600, 300, 200),
    _node('gone', 900, 300, type: 'file', fields: '"file":"Bookings.md"'),
  ],
  [
    _edge('1', 'boots', 'loop'),
    _edge('2', 'north', 'week', ',"label":"or else"'),
    _edge('3', 'gone', 'north', ',"fromEnd":"arrow"'),
    _edge('4', 'gone', 'roads', ',"toEnd":"none"'),
    _edge('5', 'gone', 'nowhere'),
  ],
);

void main() {
  final said = <String>[];
  setUp(said.clear);

  ValueChanged<WhiteboardNode> say(String what) =>
      (node) => said.add('$what ${node.id}');

  Future<void> show(
    WidgetTester tester,
    WhiteboardDocument doc, {
    String? connectFrom,
    WhiteboardCardSources? sources,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
    Size size = const Size(800, 1600),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: direction,
            child: MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: WhiteboardListView(
                doc: doc,
                connectFrom: connectFrom,
                sources: sources,
                onOpen: say('open'),
                onEdit: say('edit'),
                onDelete: say('delete'),
                onConnect: say('connect'),
                onMove: say('move'),
                onRenameGroup: say('rename'),
                onDeleteGroup: say('delete group'),
                onAdd: say('add in'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<String> order(WhiteboardDocument doc) => [
    for (final row in whiteboardListRows(doc))
      switch (row) {
        WhiteboardListSection(:final group, :final count) =>
          '[${group?.id ?? '-'} $count]',
        WhiteboardListCard(:final node) => node.id,
      },
  ];

  group('the rows', () {
    test('a card is under its innermost group, once, in reading order', () {
      expect(order(_trip), [
        '[week 2]',
        'loop',
        'boots',
        '[day 1]',
        'roads',
        '[empty 0]',
        '[- 2]',
        'north',
        'gone',
      ]);
    });

    test('with no group there is no heading', () {
      expect(order(_doc([_node('b', 200, 0), _node('a', 0, 0)])), ['a', 'b']);
    });

    test('the arrows of one way and label are one line', () {
      final doc = _doc(
        [
          for (final (i, id) in ['a', 'b', 'c'].indexed) _node(id, i * 200, 0),
        ],
        [_edge('1', 'a', 'b'), _edge('2', 'a', 'c'), _edge('3', 'a', 'a')],
      );
      final row = whiteboardListRows(doc).first;
      expect(row.arrows.single.way, WhiteboardArrowWay.to);
      expect(row.arrows.single.others.map((node) => node.id), ['b', 'c', 'a']);
    });
  });

  group('what is read', () {
    testWidgets('names, kinds, groups and arrows', (tester) async {
      await show(tester, _trip);
      // The card, and the arrow that comes from it.
      expect(find.text('Boots, not trainers'), findsNWidgets(2));
      expect(find.text('roads.example'), findsWidgets);
      expect(find.text('or else: First week'), findsOneWidget);
      expect(find.text('First week  2'), findsOneWidget);
      expect(find.text('First week \u203A Day one  1'), findsOneWidget);
      expect(
        find.text('${AppStrings.whiteboardUnnamedGroup}  0'),
        findsOneWidget,
      );
      final north = find.byKey(const Key('whiteboard-list-card-north'));
      IconData icon(Finder row, String text) => tester
          .widget<Icon>(
            find.descendant(
              of: find.ancestor(
                of: find.descendant(of: row, matching: find.text(text)),
                matching: find.byType(WhiteboardListArrowLine),
              ),
              matching: find.byType(Icon),
            ),
          )
          .icon!;
      // An arrow that comes in does not look like one that goes out.
      expect(icon(north, 'or else: First week'), Icons.arrow_forward);
      expect(icon(north, 'Bookings'), Icons.swap_horiz);
      final loop = find.byKey(const Key('whiteboard-list-card-loop'));
      expect(icon(loop, 'Boots, not trainers'), Icons.arrow_back);
    });

    testWidgets("a note's first line, and a missing one", (tester) async {
      final links = FakeLinkSource(notes: ['Travel/Loop.md'])
        ..previews['Travel/Loop.md'] = '---\na: 1\n---\n\nAn **early** start.';
      final sources = WhiteboardCardSources(
        whiteboard: 'Trip.canvas',
        services: NoteServices(linkSource: links),
      );
      addTearDown(sources.dispose);
      await show(tester, _trip, sources: sources);
      expect(find.text('An early start.'), findsOneWidget);
      expect(find.text(AppStrings.whiteboardNoteMissing), findsOneWidget);
    });

    testWidgets('a screen reader hears each row once, with its actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _trip);
      final wanted = [
        AppStrings.whiteboardKindText,
        'Boots, not trainers',
        AppStrings.whiteboardInGroup('First week'),
        AppStrings.whiteboardArrowTo('Loop'),
      ].join('. ');
      expect(find.bySemanticsLabel(wanted), findsOneWidget);
      final node = tester.getSemantics(find.bySemanticsLabel(wanted));
      final actions = {
        for (final id in node.getSemanticsData().customSemanticsActionIds!)
          CustomSemanticsAction.getAction(id)!.label,
      };
      expect(actions, {
        AppStrings.todoEditAction,
        AppStrings.whiteboardConnectCard,
        AppStrings.whiteboardMoveToGroup,
        AppStrings.actionDelete,
      });
      expect(find.bySemanticsLabel('Boots, not trainers'), findsNothing);
      final from = AppStrings.whiteboardArrowFrom('Back by the north?');
      expect(
        find.bySemanticsLabel('First week, 2. $from, or else'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('the commands', () {
    Future<void> pick(WidgetTester tester, String id, String command) async {
      await tester.tap(find.byKey(Key('whiteboard-list-menu-$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('whiteboard-list-$command-$id')));
      await tester.pumpAndSettle();
    }

    testWidgets('of a card and of a group', (tester) async {
      await show(tester, _trip);
      await tester.tapAt(
        tester.getTopLeft(find.byKey(const Key('whiteboard-list-card-boots'))) +
            const Offset(60, 20),
      );
      await pick(tester, 'boots', 'edit');
      await pick(tester, 'boots', 'move');
      await pick(tester, 'loop', 'open');
      await pick(tester, 'loop', 'connect');
      await pick(tester, 'loop', 'delete');
      await pick(tester, 'empty', 'add');
      await pick(tester, 'week', 'rename');
      await pick(tester, 'week', 'connect');
      await pick(tester, 'week', 'delete');
      expect(said, [
        'open boots',
        'edit boots',
        'move boots',
        'open loop',
        'connect loop',
        'delete loop',
        'add in empty',
        'rename week',
        'connect week',
        'delete group week',
      ]);
    });

    testWidgets('Delete is in the error colour, text and icon', (tester) async {
      await show(tester, _trip);
      for (final id in ['boots', 'week']) {
        await tester.tap(find.byKey(Key('whiteboard-list-menu-$id')));
        await tester.pumpAndSettle();
        final delete = find.byKey(Key('whiteboard-list-delete-$id'));
        final scheme = Theme.of(tester.element(delete)).colorScheme;
        final text = find.descendant(
          of: delete,
          matching: find.text(AppStrings.actionDelete),
        );
        final icon = find.descendant(
          of: delete,
          matching: find.byIcon(Icons.delete_outline),
        );
        expect(tester.widget<Text>(text).style?.color, scheme.error);
        expect(tester.widget<Icon>(icon).color, scheme.error);
        await tester.tap(delete);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('while an arrow is drawn a tap ends it, on a group too', (
      tester,
    ) async {
      await show(tester, _trip, connectFrom: 'boots');
      await tester.tap(find.text('Back by the north?').first);
      await tester.tap(find.text('First week  2'));
      expect(said, ['connect north', 'connect week']);
    });
  });

  testWidgets('1,000 cards and 500 arrows build only what is on screen', (
    tester,
  ) async {
    final doc = _doc(
      [
        _group('g', -10, -10, 5000, 30000, 'All'),
        for (var i = 0; i < 1000; i++)
          _node('n$i', (i % 10) * 200, (i ~/ 10) * 100, fields: '"text":"c$i"'),
      ],
      [for (var i = 0; i < 500; i++) _edge('e$i', 'n$i', 'n${999 - i}')],
    );
    await show(tester, doc, size: const Size(360, 640));
    expect(
      tester.widgetList(find.byType(WhiteboardListCardRow)).length,
      lessThan(40),
    );
    expect(find.text('All  1000'), findsOneWidget);
  });

  testWidgets('long names fit a phone with large text, right to left', (
    tester,
  ) async {
    final long = 'long words ' * 40;
    final doc = _doc(
      [
        _group('g', 0, 0, 900, 900, long),
        _group('h', 10, 10, 500, 500, long),
        _node('a', 20, 20, fields: '"text":"$long"'),
        _node('b', 20, 200, type: 'file', fields: '"file":"$long.pdf"'),
        _node('c', 700, 700, type: 'link', fields: '"url":"${'x' * 300}"'),
      ],
      [_edge('1', 'a', 'b', ',"label":"$long"')],
    );
    for (final direction in TextDirection.values) {
      await show(
        tester,
        doc,
        size: const Size(360, 640),
        textScale: 2.5,
        direction: direction,
      );
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byKey(const Key('whiteboard-list')),
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
