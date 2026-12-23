// What a whiteboard of 1,000 cards costs (#1609): reading it, moving one
// card, finding what a viewport shows, and the frames of panning and zooming
// the surface. The target is 60 frames a second, 16 ms a frame; as every
// benchmark (AGENTS.md) the numbers are printed, the backstop gates on any
// host and the ceiling only under NIMAN_PERF=1.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';
import 'package:niman/src/workspace/note_memento.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 5;

const int _cards = 1000;

String _fixture() {
  final nodes = <Map<String, Object?>>[
    for (var i = 0; i < _cards; i++)
      {
        'id': 'n$i',
        'type': 'text',
        'text': 'Card $i\nwith a second line of text',
        'x': (i % 40) * 240,
        'y': (i ~/ 40) * 180,
        'width': 200,
        'height': 120,
        'color': '${1 + i % 6}',
      },
  ];
  return const JsonEncoder.withIndent('  ').convert({
    'nodes': nodes,
    'edges': [
      {'id': 'e1', 'fromNode': 'n0', 'toNode': 'n1', 'label': 'to'},
    ],
  });
}

void _say(String line) => print(line);

void main() {
  test('reading, moving and finding the visible cards of 1,000 cards', () {
    final text = _fixture();
    final clock = Stopwatch()..start();
    final doc = WhiteboardDocument.parse(text);
    final parse = clock.elapsedMilliseconds;
    expect(doc.nodes, hasLength(_cards));
    _say('parse 1000 cards: $parse ms');
    expect(parse, lessThan(_bar(120)));

    clock.reset();
    final moved = moveNode(text, 'n500', x: 123, y: 456);
    final edit = clock.elapsedMilliseconds;
    final after = WhiteboardDocument.parse(moved);
    expect((after.node('n500')!.x, after.node('n500')!.y), (123.0, 456.0));
    expect(after.nodes, hasLength(_cards));
    _say('move one card of 1000: $edit ms');
    expect(edit, lessThan(_bar(120)));

    final index = WhiteboardIndex(doc.nodes);
    clock.reset();
    var seen = 0;
    for (var i = 0; i < 100; i++) {
      final at = i * 80.0;
      seen += index.visible(Rect.fromLTWH(at, at % 3000, 900, 600)).length;
    }
    final lookup = clock.elapsedMilliseconds / 100;
    _say('visible lookup of 1000 cards: ${lookup.toStringAsFixed(2)} ms');
    expect(seen, greaterThan(0));
    expect(lookup, lessThan(_bar(5)));
  });

  testWidgets('panning and zooming the surface builds only what it shows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final doc = WhiteboardDocument.parse(_fixture());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WhiteboardPane(
            path: '/lib/Big.canvas',
            libraryPath: 'Big.canvas',
            root: '/lib',
            initialMemento: const NoteMemento(canvasZoom: 1),
            load: () async => WhiteboardRead.read(doc),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final visibleCards = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('placed-'),
    );
    final built = tester.widgetList(visibleCards).length;
    _say('cards built on screen: $built of $_cards');
    expect(built, lessThan(_cards ~/ 5));

    final clock = Stopwatch()..start();
    for (var i = 0; i < 10; i++) {
      await tester.drag(
        find.byKey(const Key('whiteboard-pane')),
        const Offset(-60, -30),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('whiteboard-zoom-in')));
      await tester.pump();
    }
    final frame = clock.elapsedMilliseconds / 20;
    _say('pan/zoom frame: ${frame.toStringAsFixed(1)} ms');
    expect(frame, lessThan(_bar(40)));
  });
}
