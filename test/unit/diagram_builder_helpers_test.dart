// The small pure pieces of the diagram builder's UI (#1415): which box a tap
// lands on, how a slice value reads, row identity, where the + handles
// stand and the edit that writes the fence.

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/slice_value.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/ui/diagram_builder/preview_overlay.dart';
import 'package:niman/src/ui/diagram_builder/row_keys.dart';

DiagramReady _drawn(String source) =>
    resolveDiagram(source, const DiagramStyle()) as DiagramReady;

void main() {
  group('draft targets', () {
    test('a flowchart gives a box for each step, and a tap names its id', () {
      final targets = draftTargets(
        _drawn('flowchart TD\n  A["One"] --> B["Two"]').drawing,
      );
      expect(targets.map((t) => t.id), ['A', 'B']);
      for (final target in targets) {
        expect(draftTargetAt(targets, target.rect.center), target.id);
        expect(draftTargetRect(targets, target.id), target.rect);
      }
      // Between the two boxes, and outside the drawing: nothing.
      final between = Offset(
        targets[0].rect.center.dx,
        (targets[0].rect.bottom + targets[1].rect.top) / 2,
      );
      expect(draftTargetAt(targets, between), isNull);
      expect(draftTargetAt(targets, const Offset(-5, -5)), isNull);
    });

    test('a sequence gives the head and the foot of each participant', () {
      final targets = draftTargets(
        _drawn('sequenceDiagram\n  Alice->>Bob: Hi').drawing,
      );
      expect(targets.map((t) => t.id), ['Alice', 'Alice', 'Bob', 'Bob']);
      expect(draftTargetAt(targets, targets[3].rect.center), 'Bob');
      expect(
        draftTargetRect(targets, 'Alice'),
        targets.first.rect,
        reason: 'the top box',
      );
    });

    test('a pie has none, and where boxes overlap the later one wins', () {
      expect(draftTargets(_drawn('pie\n  "A" : 1').drawing), isEmpty);
      const targets = [
        DraftTarget(id: 'under', rect: Rect.fromLTWH(0, 0, 10, 10)),
        DraftTarget(id: 'over', rect: Rect.fromLTWH(5, 5, 10, 10)),
      ];
      expect(draftTargetAt(targets, const Offset(7, 7)), 'over');
      expect(draftTargetAt(targets, const Offset(2, 2)), 'under');
    });
  });

  group('slice values', () {
    test('a whole number is written without .0', () {
      expect(formatSliceValue(6), '6');
      expect(formatSliceValue(2.5), '2.5');
      expect(formatSliceValue(0), '0');
    });

    test('a comma counts as a point, and what is not a number is null', () {
      expect(parseSliceValue('7,5'), 7.5);
      expect(parseSliceValue(' 3 '), 3);
      expect(parseSliceValue(''), isNull);
      expect(parseSliceValue('abc'), isNull);
      expect(parseSliceValue('Infinity'), isNull);
    });

    test('the total counts only what draws, and shows no float drift', () {
      expect(formatSliceTotal([6, 4, 2]), '12');
      expect(formatSliceTotal([0.1, 0.2]), '0.3');
      expect(formatSliceTotal([5, 0, -3]), '5');
    });
  });

  test('row keys follow their rows through a move and a removal', () {
    final keys = RowKeys(3);
    expect([keys[0], keys[1], keys[2]], [0, 1, 2]);
    keys.move(0, 2);
    expect([keys[0], keys[1], keys[2]], [1, 2, 0]);
    keys.removeAt(1);
    expect(keys.length, 2);
    expect(keys.add(), 3);
    expect([keys[0], keys[1], keys[2]], [1, 0, 3]);
  });

  group('handles', () {
    const box = Rect.fromLTWH(100, 100, 80, 40);

    test('one stands on the side the chart runs towards', () {
      expect(
        handleCenters(box, FlowchartDirection.down).after.dy,
        greaterThan(box.bottom),
      );
      expect(
        handleCenters(box, FlowchartDirection.up).after.dy,
        lessThan(box.top),
      );
      expect(
        handleCenters(box, FlowchartDirection.right).after.dx,
        greaterThan(box.right),
      );
      expect(
        handleCenters(box, FlowchartDirection.left).after.dx,
        lessThan(box.left),
      );
    });

    test('the other stands across it', () {
      for (final direction in FlowchartDirection.values) {
        final centers = handleCenters(box, direction);
        final vertical =
            direction == FlowchartDirection.down ||
            direction == FlowchartDirection.up;
        expect(
          vertical
              ? centers.beside.dx > box.right
              : centers.beside.dy > box.bottom,
          isTrue,
          reason: '$direction',
        );
        expect(centers.beside, isNot(centers.after));
      }
    });
  });

  group('insertDiagramFence', () {
    const selection = TextSelection.collapsed(offset: 5);

    test('goes on lines of its own, the caret on the line after it', () {
      final edit = insertDiagramFence(
        text: 'Intro\nOutro',
        selection: selection,
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, 'Intro\n\n```mermaid\npie\n  "A" : 1\n```\n\nOutro');
      expect(edit.selection.isCollapsed, isTrue);
      expect(edit.text.substring(edit.selection.baseOffset), '\nOutro');
    });

    test('at the end of the note it makes the line the caret stands on', () {
      final edit = insertDiagramFence(
        text: 'Intro',
        selection: selection,
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, 'Intro\n\n```mermaid\npie\n  "A" : 1\n```\n');
      expect(edit.selection.baseOffset, edit.text.length);
    });

    test('in an empty note it is the note', () {
      final edit = insertDiagramFence(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
        body: 'pie\n  "A" : 1',
      );
      expect(edit.text, '```mermaid\npie\n  "A" : 1\n```\n');
      expect(edit.selection.baseOffset, edit.text.length);
    });
  });
}
