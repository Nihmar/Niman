// What a whiteboard of 1,000 cards and 500 arrows costs (#1609): reading it,
// moving one card, finding what a viewport shows, and the frames of a pan at
// each of the distances it is drawn for. The target is 60 frames a second,
// 16 ms a frame; as every benchmark (AGENTS.md) the numbers are printed, the
// backstop gates on any host and the ceiling only under NIMAN_PERF=1.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_pane.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_index.dart';
import 'package:niman/src/workspace/note_memento.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 5;

const int _cards = 1000;
const int _arrows = 500;

/// A frame at 60 a second, in milliseconds.
const double _frame = 16;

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
      for (var i = 0; i < _arrows; i++)
        {
          'id': 'e$i',
          'fromNode': 'n${i * 2}',
          'toNode': 'n${(i * 2 + 41) % _cards}',
          if (i.isEven) 'label': 'to the next',
        },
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

  test('an edit of 100 cards of 1,000 reads the file once', () {
    final fixture = _fixture();
    final ids = [for (var i = 0; i < 100; i++) 'n${i * 9}'];
    // What the surface does on each gesture: the edit, then the document of
    // the text it answers.
    double cost(String Function(String text) edit) {
      WhiteboardDocument.parse(fixture);
      final clock = Stopwatch()..start();
      const rounds = 5;
      for (var i = 0; i < rounds; i++) {
        expect(WhiteboardDocument.parse(edit(fixture)).nodes, isNotEmpty);
      }
      return clock.elapsedMicroseconds / 1000 / rounds;
    }

    // Warm: the first parse of a run is the compiler's.
    cost((text) => moveNode(text, 'n1', x: 1, y: 1));
    final moved = cost(
      (text) => moveWhiteboardNodes(text, {
        for (final id in ids) id: const Offset(7, 9),
      }),
    );
    _say('move 100 of 1000 cards: ${moved.toStringAsFixed(1)} ms');
    final deleted = cost((text) => deleteWhiteboardNodes(text, ids.toSet()));
    _say('delete 100 of 1000 cards: ${deleted.toStringAsFixed(1)} ms');
    final added = cost(
      (text) => addItems(
        text,
        nodes: [
          for (final id in ids)
            WhiteboardNode(
              id: 'new-$id',
              type: 'text',
              x: 0,
              y: 0,
              width: 1,
              height: 1,
              text: id,
            ),
        ],
      ),
    );
    _say('add 100 cards to 1000: ${added.toStringAsFixed(1)} ms');
    final ordered = cost((text) => orderNodes(text, ids));
    _say('bring 100 of 1000 cards on top: ${ordered.toStringAsFixed(1)} ms');
    // Two frames on the reference host.
    expect(moved, lessThan(_bar(32)));
    expect(deleted, lessThan(_bar(32)));
    expect(added, lessThan(_bar(32)));
    expect(ordered, lessThan(_bar(32)));
  });

  testWidgets('the frames of a pan, near, at mid distance and from afar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final doc = WhiteboardDocument.parse(_fixture());
    final cards = find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        ValueKey<String>(:final value) => value.startsWith('whiteboard-card-'),
        _ => false,
      },
    );
    _say(
      'A widget test, in debug and without a screen: these numbers compare one '
      'commit with another on this machine, they are not the app’s.',
    );
    for (final (name, zoom) in [('near', 1.0), ('mid', 0.4), ('far', 0.12)]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WhiteboardPane(
              key: ValueKey(name),
              path: '/lib/Big.canvas',
              libraryPath: 'Big.canvas',
              root: '/lib',
              initialMemento: NoteMemento(
                canvasX: 1200,
                canvasY: 600,
                canvasZoom: zoom,
              ),
              load: () async => WhiteboardRead.read(doc),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final built = cards.evaluate().length;
      expect(built, lessThan(_cards ~/ 2));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('whiteboard-background'))),
        buttons: kMiddleMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(-20, -10));
      await tester.pump();
      final frames = <int>[];
      final clock = Stopwatch();
      for (var i = 0; i < 60; i++) {
        await gesture.moveBy(const Offset(-12, -5));
        clock
          ..reset()
          ..start();
        await tester.pump();
        frames.add((clock..stop()).elapsedMicroseconds);
      }
      await gesture.up();
      await tester.pumpAndSettle();
      frames.sort();
      final median = frames[30] / 1000;
      final slow = frames[56] / 1000;
      _say(
        'pan, $name ($zoom): $built cards built, frame '
        '${median.toStringAsFixed(1)} ms median, '
        '${slow.toStringAsFixed(1)} ms at the 95th percentile '
        '(target $_frame ms)',
      );
      expect(median, lessThan(_bar(_frame)), reason: name);
    }
  });
}
