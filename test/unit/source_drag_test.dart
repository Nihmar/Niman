// The pieces behind a mouse drag in the source editor (#1393): the speed an
// edge scroll goes at, the range a word or line drag extends to, and the edit
// a dropped selection makes, each against an obviously correct slow version.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/edit_step.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_drag_drop.dart';
import 'package:niman/src/markdown/render/source_drag_select.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/ui/edge_scroll.dart';

const String _note =
    'alpha beta gamma\n'
    '\n'
    'second line, with: punctuation and more\n'
    'x\n'
    'last line of the note';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('edgeScrollVelocity', () {
    double speed(double y, {double edge = 0}) =>
        edgeScrollVelocity(y: y, height: 400, edge: edge);

    test('is zero away from the edges', () {
      expect(speed(0), 0);
      expect(speed(200), 0);
      expect(speed(400), 0);
      expect(speed(30, edge: 48), -speed(400 - 30, edge: 48));
      expect(speed(100, edge: 48), 0);
    });

    test('goes up above the view and down below it', () {
      expect(speed(-1), lessThan(0));
      expect(speed(401), greaterThan(0));
      expect(speed(-20), -speed(420));
    });

    test('grows with the distance and stops growing', () {
      var last = 0.0;
      for (var past = 1.0; past <= 48; past += 1) {
        final now = speed(400 + past);
        expect(now, greaterThan(last));
        last = now;
      }
      expect(speed(400 + 48), 900);
      expect(speed(400 + 5000), 900);
      expect(speed(-5000), -900);
    });

    test('the zones inside the view are as the tree has always had them', () {
      expect(speed(0, edge: 48), -(120 + (900 - 120) * 1.0));
      expect(speed(24, edge: 48), -(120 + (900 - 120) / 2));
      expect(speed(400 - 48 + 1, edge: 48), greaterThan(0));
    });
  });

  group('a drag by words and lines', () {
    final buffer = SourceBuffer.fromText(_note);
    final drag = SourceDragSelection(() => buffer);

    test('a drag is the hull of the first unit and the one under it', () {
      final random = Random(1393);
      for (var i = 0; i < 400; i++) {
        final from = random.nextInt(buffer.length + 1);
        final to = random.nextInt(buffer.length + 1);
        final unit = random.nextBool() ? DragUnit.word : DragUnit.line;
        final first = drag.begin(from, unit);
        final (anchor, head) = drag.extend(to);
        final under = drag.rangeAt(to, unit);
        final lo = min(first.$1, under.$1);
        final hi = max(first.$2, under.$2);
        expect(
          (min(anchor, head), max(anchor, head)),
          (lo, hi),
          reason: '$unit from $from to $to',
        );
        // The end the drag does not move is the far side of the first unit.
        if (under.$1 < first.$1) {
          expect((anchor, head), (first.$2, under.$1));
        } else if (under.$2 > first.$2) {
          expect((anchor, head), (first.$1, under.$2));
        } else {
          expect((anchor, head), first);
        }
      }
    });

    test('a character drag is from the press to the pointer', () {
      drag.beginAt(7);
      expect(drag.extend(3), (7, 3));
      expect(drag.extend(20), (7, 20));
    });

    test('a double click takes the word under it, a triple the line', () {
      expect(drag.begin(7, DragUnit.word), (6, 10));
      expect(drag.begin(9, DragUnit.word), (6, 10));
      expect(drag.begin(7, DragUnit.line), (0, 16));
    });

    test('a blank line is an empty line, and a drag from it extends', () {
      expect(drag.begin(17, DragUnit.line), (17, 17));
      expect(drag.extend(20), (17, 17 + 1 + 39));
      expect(drag.extend(3), (17, 0));
    });
  });

  group('dropping a selection', () {
    SourceDragDrop over(
      SourceBuffer buffer,
      SelectionModel selection, {
      void Function(int, int, String, SelectionModel, List<EditHunk>?)? replace,
      void Function(int)? placeCaret,
    }) => SourceDragDrop(
      buffer: () => buffer,
      selection: () => selection,
      caretRectAt: (_) => null,
      noteBox: () => null,
      replace: replace ?? (_, _, _, _, _) {},
      placeCaret: placeCaret ?? (_) {},
    );

    test('a move is what taking the text out and putting it back is', () {
      final random = Random(1394);
      var checked = 0;
      for (var i = 0; i < 400; i++) {
        final a = random.nextInt(_note.length);
        final b = a + 1 + random.nextInt(min(30, _note.length - a));
        final to = random.nextInt(_note.length + 1);
        if (to >= a && to <= b) continue;
        checked++;
        var result = _note;
        late SelectionModel caret;
        late List<EditHunk> hunks;
        late int from;
        final drop = over(
          SourceBuffer.fromText(_note),
          SelectionModel(anchor: a, extent: b),
          replace: (start, end, text, selection, kept) {
            from = start;
            caret = selection;
            hunks = kept!;
            result = _note.replaceRange(start, end, text);
          },
        );
        expect(drop.arm(a, Offset.zero), isTrue);
        drop
          ..move(const Offset(500, 0), to)
          ..release(to);

        final moved = _note.substring(a, b);
        final rest = _note.substring(0, a) + _note.substring(b);
        final at = to > b ? to - moved.length : to;
        final expected = rest.substring(0, at) + moved + rest.substring(at);
        expect(result, expected, reason: '$a-$b to $to');
        expect(
          (caret.start, caret.end),
          (at, at + moved.length),
          reason: 'the dropped text is selected',
        );
        // The hunks, read as the step the history keeps, say the same thing.
        final old = _note.substring(from, to > b ? to : b);
        final rebuilt = StringBuffer();
        var position = 0;
        for (final hunk in hunks) {
          rebuilt.write(old.substring(position, position + hunk.gap));
          position += hunk.gap;
          rebuilt.write(hunk.inserted);
          expect(
            old.substring(position, position + hunk.removedLength),
            hunk.removed,
          );
          position += hunk.removedLength;
        }
        rebuilt.write(old.substring(position));
        expect(
          result.substring(from, from + rebuilt.length),
          rebuilt.toString(),
          reason: 'the hunks rebuild the region',
        );
      }
      expect(checked, greaterThan(300));
    });

    test('a drop on the selection, or at its edges, moves nothing', () {
      for (final to in [6, 7, 10]) {
        var replaced = false;
        int? caret;
        final drop = over(
          SourceBuffer.fromText(_note),
          const SelectionModel(anchor: 6, extent: 10),
          replace: (_, _, _, _, _) => replaced = true,
          placeCaret: (offset) => caret = offset,
        );
        expect(drop.arm(7, Offset.zero), isTrue);
        drop
          ..move(const Offset(500, 0), 30)
          ..move(const Offset(500, 0), to);
        expect(drop.at.value, isNull, reason: 'no drop caret on the text');
        drop.release(to);
        expect(replaced, isFalse);
        expect(caret, isNull, reason: 'it left the selection: not a click');
      }
    });

    test('a release that never left the selection is a click', () {
      int? caret;
      final drop = over(
        SourceBuffer.fromText(_note),
        const SelectionModel(anchor: 6, extent: 10),
        placeCaret: (offset) => caret = offset,
      );
      expect(drop.arm(7, Offset.zero), isTrue);
      drop
        ..move(const Offset(500, 0), 8)
        ..release(8);
      expect(caret, 7, reason: 'where the press went down');
    });

    test('a press needs to be inside a selection that is not empty', () {
      final buffer = SourceBuffer.fromText(_note);
      const selected = SelectionModel(anchor: 6, extent: 10);
      expect(over(buffer, selected).arm(6, Offset.zero), isTrue);
      expect(over(buffer, selected).arm(9, Offset.zero), isTrue);
      expect(over(buffer, selected).arm(10, Offset.zero), isFalse);
      expect(over(buffer, selected).arm(5, Offset.zero), isFalse);
      expect(
        over(buffer, const SelectionModel.at(7)).arm(7, Offset.zero),
        isFalse,
      );
    });
  });
}
