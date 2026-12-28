// What the whiteboard's surface works out without a widget (#1609, #1610,
// #1611): the order of the cards, what a group holds, where an arrow runs,
// where the view is, what the keys ask for and what the pointers are doing.

import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart' show EdgeInsets;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_gestures.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_grid.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_keys.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_selection.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_walk.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart'
    show WhiteboardCorner;

WhiteboardScene _scene(String nodes, [String edges = '']) => WhiteboardScene(
  WhiteboardDocument.parse('{"nodes":[$nodes],"edges":[$edges]}'),
);

String _node(
  String id,
  String type,
  double x,
  double y,
  double width,
  double height,
) =>
    '{"id":"$id","type":"$type","text":"$id","x":$x,"y":$y,'
    '"width":$width,"height":$height}';

void main() {
  group('the scene', () {
    test(
      'the last card of the file is on top, and groups under every card',
      () {
        final scene = _scene(
          [
            _node('inner', 'group', 10, 10, 200, 200),
            _node('low', 'text', 20, 20, 100, 100),
            _node('high', 'text', 60, 60, 100, 100),
            _node('outer', 'group', 0, 0, 600, 600),
          ].join(','),
        );
        expect(scene.cards.map((n) => n.id), ['low', 'high']);
        expect(scene.groups.map((n) => n.id), ['outer', 'inner']);
        expect(scene.nodeAt(const Offset(80, 80))!.id, 'high');
        expect(scene.nodeAt(const Offset(30, 30))!.id, 'low');
        expect(scene.nodeAt(const Offset(12, 12))!.id, 'inner');
        expect(scene.nodeAt(const Offset(500, 500))!.id, 'outer');
        expect(scene.nodeAt(const Offset(900, 900)), isNull);
      },
    );

    test('an arrow to a card that is not there is not drawn', () {
      final scene = _scene(
        _node('a', 'text', 0, 0, 100, 100),
        '{"id":"e","fromNode":"a","toNode":"gone"}',
      );
      expect(scene.arrows, isEmpty);
    });

    test('an arrow is found near its line and not away from it', () {
      final scene = _scene(
        [
          _node('a', 'text', 0, 0, 100, 100),
          _node('b', 'text', 300, 0, 100, 100),
        ].join(','),
        '{"id":"e","fromNode":"a","toNode":"b"}',
      );
      expect(scene.arrowAt(const Offset(200, 54), 8)!.edge.id, 'e');
      expect(scene.arrowAt(const Offset(200, 80), 8), isNull);
      expect(scene.arrow('e')!.to.id, 'b');
    });
  });

  group('an arrow', () {
    const from = Rect.fromLTWH(0, 0, 100, 100);
    const to = Rect.fromLTWH(300, 0, 100, 100);

    test('leaves and enters the sides the file says', () {
      final shape = WhiteboardArrowShape.between(
        const WhiteboardEdge(
          id: 'e',
          fromNode: 'a',
          toNode: 'b',
          fromSide: 'top',
          toSide: 'bottom',
        ),
        from,
        to,
      );
      expect(shape.fromSide, WhiteboardSide.top);
      expect(shape.toSide, WhiteboardSide.bottom);
      expect(shape.distanceTo(const Offset(50, 0)), closeTo(0, 0.01));
      // The point of the head is outside the card, under its bottom side.
      expect(shape.tips.single.at, const Offset(350, 103));
    });

    test('takes the nearest sides when the file does not say', () {
      const edge = WhiteboardEdge(id: 'e', fromNode: 'a', toNode: 'b');
      final beside = WhiteboardArrowShape.between(edge, from, to);
      expect(beside.fromSide, WhiteboardSide.right);
      expect(beside.toSide, WhiteboardSide.left);
      final under = WhiteboardArrowShape.between(
        edge,
        from,
        const Rect.fromLTWH(20, 300, 100, 100),
      );
      expect(under.fromSide, WhiteboardSide.bottom);
      expect(under.toSide, WhiteboardSide.top);
    });

    test('has a head at its end alone unless the file says otherwise', () {
      WhiteboardArrowShape with_(String? fromEnd, String? toEnd) =>
          WhiteboardArrowShape.between(
            WhiteboardEdge(
              id: 'e',
              fromNode: 'a',
              toNode: 'b',
              fromEnd: fromEnd,
              toEnd: toEnd,
            ),
            from,
            to,
          );
      final plain = with_(null, null);
      expect((plain.fromHead, plain.toHead), (false, true));
      final turned = with_('arrow', 'none');
      expect((turned.fromHead, turned.toHead), (true, false));
      expect(with_('none', 'arrow').tips, hasLength(1));
      // Both heads are outside the cards.
      for (final tip in with_('arrow', 'arrow').tips) {
        expect(from.contains(tip.at) || to.contains(tip.at), isFalse);
      }
    });

    test('its box holds the whole line, wherever its cards are', () {
      final shape = WhiteboardArrowShape.between(
        const WhiteboardEdge(id: 'e', fromNode: 'a', toNode: 'b'),
        const Rect.fromLTWH(-5000, 0, 100, 100),
        const Rect.fromLTWH(5000, 0, 100, 100),
      );
      expect(
        shape.bounds.overlaps(const Rect.fromLTWH(0, 0, 200, 200)),
        isTrue,
      );
    });
  });

  group('the grid', () {
    test('cards dragged together keep their distances', () {
      // The one held is off the grid; its step takes it to a dot.
      final by = dragStep(
        const Offset(10, 7),
        const Offset(40, 40),
        free: false,
      );
      expect(const Offset(10, 7) + by, const Offset(64, 32));
      expect(
        dragStep(const Offset(10, 7), const Offset(40, 40), free: true),
        const Offset(40, 40),
      );
    });

    test('a corner takes its two sides and leaves the others', () {
      const box = Rect.fromLTWH(10, 10, 100, 100);
      expect(
        resizeStep(
          box,
          WhiteboardCorner.bottomRight,
          const Offset(50, 50),
          free: false,
        ),
        const Rect.fromLTRB(10, 10, 160, 160),
      );
      expect(
        resizeStep(
          box,
          WhiteboardCorner.topLeft,
          const Offset(500, -20),
          free: true,
        ),
        const Rect.fromLTRB(70, -10, 110, 110),
      );
    });
  });

  group('the view', () {
    test('zooming keeps the point under the pointer', () {
      final view = WhiteboardViewport(place: const Offset(100, 50))
        ..layOut(const Size(800, 600));
      const at = Offset(200, 300);
      final under = view.toWorld(at);
      view.zoomTo(2, at: at);
      expect(view.zoom, 2);
      expect(view.toWorld(at), under);
    });

    test('Fit centres what there is in the room left free', () {
      final view = WhiteboardViewport()
        ..layOut(const Size(800, 600))
        ..fit(
          const Rect.fromLTWH(1000, 1000, 100, 100),
          margin: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        );
      expect(view.zoom, 1);
      expect(
        view.rectToScreen(const Rect.fromLTWH(1000, 1000, 100, 100)).center,
        const Offset(400, 250),
      );
      view.fit(const Rect.fromLTWH(0, 0, 8000, 100));
      expect(
        view.rectToScreen(const Rect.fromLTWH(0, 0, 8000, 100)).width,
        lessThanOrEqualTo(800),
      );
    });

    test('Reveal moves no more than it must', () {
      final view = WhiteboardViewport()
        ..layOut(const Size(800, 600))
        ..reveal(const Rect.fromLTWH(100, 100, 100, 100));
      expect(view.place, Offset.zero);
      view.reveal(
        const Rect.fromLTWH(790, 100, 100, 100),
        margin: EdgeInsets.zero,
      );
      expect(view.place, const Offset(90, 0));
    });
  });

  group('the selection', () {
    test('Space keeps a card while Tab goes on', () {
      final selection = WhiteboardSelection()
        ..select('a')
        ..keepCurrent()
        ..walkTo('b');
      expect(selection.nodes, {'a', 'b'});
      selection.walkTo('c');
      expect(selection.nodes, {'a', 'c'});
      selection.select('d');
      expect(selection.nodes, {'d'});
    });

    test('a toggle adds a card and lets it go', () {
      final selection = WhiteboardSelection()
        ..select('a')
        ..toggle('b');
      expect(selection.nodes, {'a', 'b'});
      selection.toggle('b');
      expect(selection.nodes, {'a'});
      expect(selection.single, 'a');
    });

    test('an arrow is selected alone', () {
      final selection = WhiteboardSelection()
        ..select('a')
        ..selectArrow('e');
      expect(selection.nodes, isEmpty);
      expect(selection.arrow, 'e');
      selection.select('a');
      expect(selection.arrow, isNull);
    });

    test('what the document no longer has is let go, the rest stays', () {
      final selection = WhiteboardSelection()
        ..select('a')
        ..toggle('b')
        ..edit('b');
      expect(selection.editing, 'b');
      selection
        ..select('a')
        ..toggle('b')
        ..retain(_scene(_node('a', 'text', 0, 0, 100, 100)));
      expect(selection.nodes, {'a'});
      expect(selection.editing, isNull);
    });
  });

  group('the walk', () {
    final scene = _scene(
      [
        _node('below', 'text', 40, 300, 100, 100),
        _node('right', 'text', 200, 40, 100, 100),
        _node('left', 'text', 40, 40, 100, 100),
        _node('g', 'group', 0, 0, 400, 200),
      ].join(','),
      '{"id":"e","fromNode":"left","toNode":"below"}',
    );

    test('goes in reading order, a card before the arrows that leave it', () {
      expect(whiteboardStops(scene).map((s) => s.id), [
        'g',
        'left',
        'e',
        'right',
        'below',
      ]);
      expect(whiteboardStops(scene, arrows: false).map((s) => s.id), [
        'g',
        'left',
        'right',
        'below',
      ]);
    });

    test('ends: past the last card the keyboard goes on', () {
      final stops = whiteboardStops(scene);
      expect(stopAfter(stops, null, forward: true)!.id, 'g');
      expect(stopAfter(stops, 'left', forward: true)!.id, 'e');
      expect(stopAfter(stops, 'below', forward: true), isNull);
      expect(stopAfter(stops, 'g', forward: false), isNull);
    });
  });

  group('the keys', () {
    WhiteboardKeyCommand? of(
      LogicalKeyboardKey key, {
      bool control = false,
      bool shift = false,
      bool alt = false,
    }) => whiteboardKeyCommand(
      KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: key,
        timeStamp: Duration.zero,
      ),
      control: control,
      shift: shift,
      alt: alt,
    );

    test('each has one meaning, by the modifiers held', () {
      expect(
        of(LogicalKeyboardKey.keyZ, control: true),
        WhiteboardKeyCommand.undo,
      );
      expect(
        of(LogicalKeyboardKey.keyZ, control: true, shift: true),
        WhiteboardKeyCommand.redo,
      );
      expect(of(LogicalKeyboardKey.keyZ), isNull);
      expect(of(LogicalKeyboardKey.keyC), WhiteboardKeyCommand.connect);
      expect(
        of(LogicalKeyboardKey.keyC, control: true),
        WhiteboardKeyCommand.copy,
      );
      expect(
        of(LogicalKeyboardKey.tab, shift: true),
        WhiteboardKeyCommand.previous,
      );
      expect(of(LogicalKeyboardKey.arrowUp), WhiteboardKeyCommand.move);
      expect(
        of(LogicalKeyboardKey.f10, shift: true),
        WhiteboardKeyCommand.menu,
      );
      expect(of(LogicalKeyboardKey.f10), isNull);
      // The app's own.
      expect(of(LogicalKeyboardKey.keyN, control: true), isNull);
      expect(of(LogicalKeyboardKey.tab, control: true), isNull);
    });
  });

  group('the pointers', () {
    late _Host host;
    late WhiteboardViewport view;
    late WhiteboardPreview preview;
    late WhiteboardGestures gestures;

    setUp(() {
      view = WhiteboardViewport()..layOut(const Size(800, 600));
      preview = WhiteboardPreview();
      host = _Host();
      gestures = WhiteboardGestures(
        viewport: view,
        preview: preview,
        host: host,
      );
    });

    test('a finger that starts on a card not selected moves the surface', () {
      host.press = const PressNode('a');
      gestures.down(1, const Offset(100, 100), PointerDeviceKind.touch);
      expect(gestures.phase, WhiteboardPhase.pressed);
      expect(gestures.move(1, const Offset(105, 100)), isFalse);
      expect(gestures.move(1, const Offset(130, 100)), isTrue);
      expect(gestures.phase, WhiteboardPhase.panning);
      // It does not jump by the slop, and then follows the finger.
      expect(view.place, Offset.zero);
      gestures.move(1, const Offset(150, 110));
      expect(view.place, const Offset(-20, -10));
      gestures.up(1);
      expect(gestures.phase, WhiteboardPhase.idle);
      expect(host.log, isEmpty);
    });

    test('a finger drags the selected card, and lets it go once', () {
      host
        ..press = const PressNode('a')
        ..selected = {'a'};
      gestures
        ..down(1, const Offset(100, 100), PointerDeviceKind.touch)
        ..move(1, const Offset(140, 100));
      expect(gestures.phase, WhiteboardPhase.dragging);
      expect(preview.by, const Offset(32, 0));
      expect(view.place, Offset.zero);
      gestures.up(1);
      expect(host.log, ['moved {a} by 32.0,0.0']);
      expect(preview.busy, isFalse);
    });

    test('a finger held on a card chooses it, and may drag it from there', () {
      host.press = const PressNode('a');
      gestures.down(1, const Offset(100, 100), PointerDeviceKind.touch);
      expect(gestures.hold(), isTrue);
      expect(host.log, ['held a']);
      host.selected = {'a'};
      gestures.move(1, const Offset(140, 100));
      expect(gestures.phase, WhiteboardPhase.dragging);
      // A mouse has a key for it, and the bare surface nothing to choose.
      gestures
        ..up(1)
        ..down(2, const Offset(100, 100), PointerDeviceKind.mouse);
      expect(gestures.hold(), isFalse);
      gestures.up(2);
      host.press = const PressSurface();
      gestures.down(3, const Offset(100, 100), PointerDeviceKind.touch);
      expect(gestures.hold(), isFalse);
    });

    test('a mouse takes the card it drags', () {
      host.press = const PressNode('a');
      gestures
        ..down(1, const Offset(100, 100), PointerDeviceKind.mouse)
        ..move(1, const Offset(110, 100));
      expect(gestures.phase, WhiteboardPhase.dragging);
      expect(host.log, ['grab a']);
    });

    test('a second finger takes back the drag and zooms without a jump', () {
      host
        ..press = const PressNode('a')
        ..selected = {'a'};
      gestures
        ..down(1, const Offset(100, 100), PointerDeviceKind.touch)
        ..move(1, const Offset(200, 100));
      expect(preview.busy, isTrue);
      expect(
        gestures.down(2, const Offset(400, 100), PointerDeviceKind.touch),
        isTrue,
      );
      expect(gestures.phase, WhiteboardPhase.pinching);
      expect(preview.busy, isFalse);
      expect((view.place, view.zoom), (Offset.zero, 1.0));
      // Twice as far apart, about the same middle.
      final under = view.toWorld(const Offset(300, 100));
      gestures
        ..move(1, const Offset(100, 100))
        ..move(2, const Offset(500, 100));
      expect(view.zoom, closeTo(2, 1e-9));
      expect(view.toWorld(const Offset(300, 100)).dx, closeTo(under.dx, 1e-9));
      // One finger lifted: the other goes on from where it is.
      final place = view.place;
      gestures.up(2);
      expect(gestures.phase, WhiteboardPhase.panning);
      expect(view.place, place);
      gestures.move(1, const Offset(120, 100));
      expect(view.place, place - const Offset(10, 0));
      gestures.up(1);
      expect(host.log, isEmpty);
    });

    test('the trackpad leaves the drag of a pointer as it is', () {
      host
        ..press = const PressNode('a')
        ..selected = {'a'};
      gestures
        ..down(1, const Offset(100, 100), PointerDeviceKind.mouse)
        ..move(1, const Offset(140, 100))
        ..panZoomStart(const Offset(140, 100))
        ..panZoomUpdate(const Offset(140, 100), const Offset(0, 50), 2)
        ..panZoomEnd()
        ..move(1, const Offset(164, 100));
      expect(gestures.phase, WhiteboardPhase.dragging);
      expect((view.place, view.zoom), (Offset.zero, 1.0));
      gestures.up(1);
      expect(host.log, ['moved {a} by 64.0,0.0']);
    });

    test('an arrow is let go on the side it is nearest to', () {
      host
        ..press = const PressSide('a', WhiteboardSide.right)
        ..target = (id: 'b', box: const Rect.fromLTWH(300, 0, 100, 100));
      gestures
        ..down(1, const Offset(100, 50), PointerDeviceKind.mouse)
        ..move(1, const Offset(345, 95));
      expect(gestures.phase, WhiteboardPhase.connecting);
      expect(preview.pull!.target, 'b');
      gestures.up(1);
      expect(host.log, ['connected a.right to b.bottom']);
    });

    test('an arrow let go on nothing is nothing', () {
      host.press = const PressSide('a', WhiteboardSide.right);
      gestures
        ..down(1, const Offset(100, 50), PointerDeviceKind.mouse)
        ..move(1, const Offset(345, 95))
        ..up(1);
      expect(host.log, isEmpty);
      expect(preview.busy, isFalse);
    });

    test('a corner resizes the card, the free key off the grid', () {
      const box = Rect.fromLTWH(0, 0, 96, 96);
      host.press = const PressCorner('a', WhiteboardCorner.bottomRight, box);
      gestures
        ..down(1, const Offset(96, 96), PointerDeviceKind.mouse)
        ..move(1, const Offset(116, 126))
        ..up(1);
      expect(host.log, ['resized a to 0.0,0.0 128.0x128.0']);
      host
        ..log.clear()
        ..free = true;
      gestures
        ..down(1, const Offset(96, 96), PointerDeviceKind.mouse)
        ..move(1, const Offset(116, 126))
        ..up(1);
      expect(host.log, ['resized a to 0.0,0.0 116.0x126.0']);
    });

    test('a pointer in the text being written is the editor’s', () {
      host.press = const PressEditor();
      gestures.down(1, const Offset(100, 50), PointerDeviceKind.mouse);
      expect(gestures.move(1, const Offset(300, 95)), isFalse);
      expect(gestures.phase, WhiteboardPhase.idle);
    });

    test('a gesture taken away changes nothing', () {
      host
        ..press = const PressNode('a')
        ..selected = {'a'};
      gestures
        ..down(1, const Offset(100, 100), PointerDeviceKind.touch)
        ..move(1, const Offset(200, 100))
        ..cancel()
        ..up(1);
      expect(host.log, isEmpty);
      expect(preview.busy, isFalse);
    });
  });
}

final class _Host implements WhiteboardGestureHost {
  WhiteboardPress press = const PressSurface();
  Set<String> selected = {};
  ({String id, Rect box})? target;
  final List<String> log = [];

  @override
  bool free = false;

  @override
  WhiteboardPress pressAt(Offset at, PointerDeviceKind kind) => press;

  @override
  bool isSelected(String id) => selected.contains(id);

  @override
  void held(String id) => log.add('held $id');

  @override
  void grab(String id) {
    selected = {id};
    log.add('grab $id');
  }

  @override
  ({Set<String> ids, Offset origin}) grabbed(String id) =>
      (ids: selected, origin: Offset.zero);

  @override
  ({String id, Rect box})? targetAt(Offset world, {required String from}) =>
      target;

  @override
  void moved(Set<String> ids, Offset by) =>
      log.add('moved {${ids.join(', ')}} by ${by.dx},${by.dy}');

  @override
  void resized(String id, Rect box) => log.add(
    'resized $id to ${box.left},${box.top} ${box.width}x${box.height}',
  );

  @override
  void connected(
    String from,
    WhiteboardSide fromSide,
    String to,
    WhiteboardSide toSide,
  ) => log.add('connected $from.${fromSide.name} to $to.${toSide.name}');
}
