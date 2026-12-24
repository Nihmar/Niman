// The history of a whiteboard (#1608): a version is drawn with its cards and
// its arrows, what changed is said card by card in words, and a version goes
// back whole, never by regions of its JSON.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/ui/history/note_version_screen.dart';
import 'package:niman/src/ui/history/versions_compare_screen.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_read_only_view.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

import '../fakes/fake_library_session.dart';

Map<String, Object?> _text(
  String id,
  String text, {
  int x = 0,
  int y = 0,
  String? color,
}) => {
  'id': id,
  'type': 'text',
  'text': text,
  'x': x,
  'y': y,
  'width': 200,
  'height': 80,
  'color': ?color,
};

String _board(
  List<Map<String, Object?>> nodes, [
  List<Map<String, Object?>> edges = const [],
]) => jsonEncode({'nodes': nodes, 'edges': edges});

void main() {
  late FakeLibrarySession session;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: false);
  });

  tearDown(() async {
    await session.close();
    await session.dispose();
  });

  final savedAt = DateTime(2026, 12, 20, 9);
  HistoryVersion version(int number) => HistoryVersion(
    number: number,
    savedAt: savedAt,
    size: 1,
    sha256: '$number',
    reason: HistoryReason.session,
  );

  Future<void> pumpVersion(
    WidgetTester tester, {
    required String was,
    required String now,
  }) async {
    await session.seedFile('Plan.canvas', content: now);
    session.seedVersion('Plan.canvas', number: 1, savedAt: savedAt, text: was);
    await tester.pumpWidget(
      MaterialApp(
        home: NoteVersionScreen(
          ops: session,
          path: 'Plan.canvas',
          version: version(1),
          now: () => savedAt,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final was = _board(
    [
      _text('a', 'The lamp'),
      _text('b', 'Who put it out?', x: 300),
      _text('c', 'Fog', x: 600),
      {
        'id': 'g',
        'type': 'group',
        'label': 'Cast',
        'x': 0,
        'y': 200,
        'width': 300,
        'height': 200,
      },
    ],
    [
      {'id': 'e', 'fromNode': 'a', 'toNode': 'b', 'label': 'so'},
    ],
  );
  final now = _board(
    [
      _text('a', 'The lamp', x: 40, color: '2'),
      _text('b', 'Who lit it?', x: 300),
      _text('d', 'Rain', x: 600),
      {
        'id': 'g',
        'type': 'group',
        'label': 'People',
        'x': 0,
        'y': 200,
        'width': 400,
        'height': 200,
      },
    ],
    [
      {'id': 'e', 'fromNode': 'b', 'toNode': 'a', 'label': 'then'},
    ],
  );

  testWidgets('what changed is said in words, card by card', (tester) async {
    await pumpVersion(tester, was: was, now: now);
    Finder inRow(String id, String text) => find.descendant(
      of: find.byKey(Key('whiteboard-compare-$id')),
      matching: find.textContaining(text, findRichText: true),
    );
    expect(inRow('card-a', 'Moved · Color changed'), findsOne);
    expect(inRow('card-b', 'Text changed'), findsOne);
    expect(inRow('card-b', 'Before: Who put it out?'), findsOne);
    expect(inRow('card-b', 'After: Who lit it?'), findsOne);
    expect(inRow('card-c', 'Removed'), findsOne);
    expect(inRow('card-d', 'Added'), findsOne);
    expect(inRow('card-g', 'Resized · Renamed'), findsOne);
    expect(inRow('card-g', 'Before: Cast'), findsOne);
    await tester.scrollUntilVisible(
      find.byKey(const Key('whiteboard-compare-edge-e')),
      80,
    );
    expect(inRow('edge-e', 'Who lit it? → The lamp'), findsOne);
    expect(inRow('edge-e', 'Between other cards · Label changed'), findsOne);
    expect(find.textContaining('fromNode'), findsNothing);
    // No region of the file to take.
    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets('the version is drawn, and goes back whole', (tester) async {
    await pumpVersion(tester, was: was, now: now);
    await tester.tap(find.text('Version'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-version-whiteboard')), findsOne);
    expect(find.byKey(const Key('whiteboard-card-c')), findsOne);
    expect(find.byKey(const Key('whiteboard-card-d')), findsNothing);
    expect(find.text('Cast'), findsOne);
    await tester.tap(find.byKey(const Key('history-restore')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-restore-confirm')));
    await tester.pumpAndSettle();
    expect(session.restores, [('Plan.canvas', 1)]);
    expect(session.contentOf('Plan.canvas'), was);
  });

  testWidgets('a version that is no JSON Canvas is shown as its text', (
    tester,
  ) async {
    await pumpVersion(tester, was: '{"nodes": [', now: now);
    expect(find.byKey(const Key('history-whiteboard-compare')), findsNothing);
    expect(find.byType(FilterChip), findsNothing);
    await tester.tap(find.text('Version'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-version-text')), findsOne);
    expect(find.text('{"nodes": ['), findsOne);
  });

  testWidgets('a good version of a file that broke is still drawn', (
    tester,
  ) async {
    await pumpVersion(tester, was: was, now: '{"nodes": [');
    expect(find.byType(FilterChip), findsNothing);
    await tester.tap(find.text('Version'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-version-whiteboard')), findsOne);
  });

  testWidgets('two versions are compared by their cards', (tester) async {
    session
      ..seedVersion('Plan.canvas', number: 1, savedAt: savedAt, text: was)
      ..seedVersion('Plan.canvas', number: 2, savedAt: savedAt, text: now);
    await tester.pumpWidget(
      MaterialApp(
        home: VersionsCompareScreen(
          ops: session,
          path: 'Plan.canvas',
          older: version(1),
          newer: version(2),
          now: () => savedAt,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-whiteboard-compare')), findsOne);
  });

  testWidgets('only the cards on screen are built; it pans and zooms', (
    tester,
  ) async {
    final document = WhiteboardDocument.parse(
      _board([
        for (var i = 0; i < 2000; i++)
          _text('n$i', 'Card $i', x: (i % 50) * 400, y: (i ~/ 50) * 200),
      ]),
    );
    await tester.pumpWidget(
      MaterialApp(home: WhiteboardReadOnlyView(document: document)),
    );
    await tester.pumpAndSettle();
    int built() => find.byType(WhiteboardCardView).evaluate().length;
    final first = find.byKey(const Key('whiteboard-card-n0'));
    final from = tester.getTopLeft(first);
    final width = tester.getSize(first);
    expect(width.width, 200);

    // Two fingers going apart from the first card: nearer, fewer cards.
    final all = built();
    final box = tester.getRect(first);
    final one = await tester.startGesture(box.topLeft + const Offset(2, 2));
    final two = await tester.startGesture(box.topLeft + const Offset(30, 2));
    await one.moveBy(const Offset(1, 0));
    await two.moveBy(const Offset(600, 0));
    await tester.pump();
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
    expect(built(), lessThan(all));
    expect(built(), lessThan(60));

    await tester.dragFrom(const Offset(400, 300), const Offset(-80, -40));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(first), isNot(from));
  });
}
